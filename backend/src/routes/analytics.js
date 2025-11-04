import express from 'express';
import { verifyToken } from '../middleware/auth.js';
import { query } from '../config/database.js';

const router = express.Router();

// Get analytics
router.get('/', verifyToken, async (req, res, next) => {
  try {
    const { appId, version, days = 7 } = req.query;

    const dateThreshold = new Date();
    dateThreshold.setDate(dateThreshold.getDate() - parseInt(days));

    // Get total devices
    const devicesResult = await query(
      `SELECT COUNT(DISTINCT device_id) as total
       FROM update_events
       WHERE app_id = $1 AND created_at >= $2`,
      [appId, dateThreshold]
    );

    // Get version distribution
    const versionsResult = await query(
      `SELECT r.version, COUNT(DISTINCT e.device_id) as count
       FROM update_events e
       JOIN releases r ON e.release_id = r.id
       WHERE e.app_id = $1 AND e.created_at >= $2 AND e.event_type = 'install'
       GROUP BY r.version
       ORDER BY count DESC`,
      [appId, dateThreshold]
    );

    // Get success rate
    const successResult = await query(
      `SELECT
         COUNT(*) FILTER (WHERE success = true) as successful,
         COUNT(*) as total
       FROM update_events
       WHERE app_id = $1 AND created_at >= $2 AND event_type = 'install'`,
      [appId, dateThreshold]
    );

    const successData = successResult.rows[0];
    const successRate = successData.total > 0
      ? (successData.successful / successData.total) * 100
      : 0;

    // Get download count
    const downloadsResult = await query(
      `SELECT COUNT(*) as downloads
       FROM update_events
       WHERE app_id = $1 AND created_at >= $2 AND event_type = 'check'`,
      [appId, dateThreshold]
    );

    const activeVersions = {};
    versionsResult.rows.forEach(row => {
      activeVersions[row.version] = parseInt(row.count);
    });

    res.json({
      totalDevices: parseInt(devicesResult.rows[0].total),
      activeVersions,
      updateSuccessRate: parseFloat(successRate.toFixed(2)),
      downloads: parseInt(downloadsResult.rows[0].downloads),
      period: `${days} days`,
    });
  } catch (error) {
    next(error);
  }
});

export default router;

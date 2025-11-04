import express from 'express';
import { verifyApiKey } from '../middleware/auth.js';
import { query } from '../config/database.js';

const router = express.Router();

// Check for updates
router.get('/check', verifyApiKey, async (req, res, next) => {
  try {
    const {
      currentVersion,
      buildNumber,
      platform,
      osVersion,
      deviceId,
      environment = 'production',
    } = req.query;

    const appId = req.app.id;

    // Find the latest release for this app
    const result = await query(
      `SELECT * FROM releases
       WHERE app_id = $1
         AND (platform = $2 OR platform = 'both')
         AND status = 'active'
         AND environment = $3
         AND build_number > $4
       ORDER BY build_number DESC
       LIMIT 1`,
      [appId, platform, environment, parseInt(buildNumber)]
    );

    if (result.rows.length === 0) {
      // No update available
      return res.json({
        updateAvailable: false,
      });
    }

    const release = result.rows[0];

    // Check rollout percentage
    const rolloutPercentage = release.rollout_percentage || 100;

    if (rolloutPercentage < 100) {
      // Use device ID to deterministically decide if this device gets the update
      const deviceHash = hashCode(deviceId || '');
      const devicePercentile = Math.abs(deviceHash % 100);

      if (devicePercentile >= rolloutPercentage) {
        return res.json({
          updateAvailable: false,
        });
      }
    }

    // Log update check event
    await query(
      `INSERT INTO update_events
       (id, app_id, release_id, device_id, event_type, created_at)
       VALUES (gen_random_uuid(), $1, $2, $3, 'check', NOW())`,
      [appId, release.id, deviceId]
    );

    // Return update info
    res.json({
      updateAvailable: true,
      version: release.version,
      buildNumber: release.build_number,
      mandatory: release.mandatory || false,
      downloadUrl: release.artifact_url,
      checksum: release.checksum,
      size: release.artifact_size,
      releaseNotes: release.release_notes,
    });
  } catch (error) {
    next(error);
  }
});

// Report update installation
router.post('/report', verifyApiKey, async (req, res, next) => {
  try {
    const { version, success, errorMessage, deviceId } = req.body;
    const appId = req.app.id;

    // Find release
    const releaseResult = await query(
      'SELECT id FROM releases WHERE app_id = $1 AND version = $2',
      [appId, version]
    );

    if (releaseResult.rows.length > 0) {
      const releaseId = releaseResult.rows[0].id;

      // Log installation event
      await query(
        `INSERT INTO update_events
         (id, app_id, release_id, device_id, event_type, success, error_message, created_at)
         VALUES (gen_random_uuid(), $1, $2, $3, 'install', $4, $5, NOW())`,
        [appId, releaseId, deviceId, success, errorMessage]
      );
    }

    res.json({ message: 'Report received' });
  } catch (error) {
    next(error);
  }
});

// Simple hash function for device ID
function hashCode(str) {
  let hash = 0;
  for (let i = 0; i < str.length; i++) {
    const char = str.charCodeAt(i);
    hash = ((hash << 5) - hash) + char;
    hash = hash & hash;
  }
  return hash;
}

export default router;

import express from 'express';
import { verifyToken, verifyApiKey } from '../middleware/auth.js';
import { query } from '../config/database.js';
import { ApiError } from '../middleware/errorHandler.js';

const router = express.Router();

// List releases
router.get('/', verifyApiKey, async (req, res, next) => {
  try {
    const { appId, limit = 10, environment } = req.query;

    let queryText = `
      SELECT * FROM releases
      WHERE app_id = $1
    `;

    const params = [appId];

    if (environment && environment !== 'all') {
      queryText += ` AND environment = $${params.length + 1}`;
      params.push(environment);
    }

    queryText += ` ORDER BY created_at DESC LIMIT $${params.length + 1}`;
    params.push(parseInt(limit));

    const result = await query(queryText, params);

    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

// Get release by version
router.get('/:version', verifyApiKey, async (req, res, next) => {
  try {
    const { version } = req.params;
    const { appId } = req.query;

    const result = await query(
      'SELECT * FROM releases WHERE app_id = $1 AND version = $2',
      [appId, version]
    );

    if (result.rows.length === 0) {
      throw new ApiError(404, 'Release not found');
    }

    res.json(result.rows[0]);
  } catch (error) {
    next(error);
  }
});

// Deploy release
router.post('/:id/deploy', verifyToken, async (req, res, next) => {
  try {
    const { id } = req.params;
    const { environment = 'production', rollout = 100 } = req.body;

    // Update release status
    const result = await query(
      `UPDATE releases
       SET status = 'active',
           environment = $1,
           rollout_percentage = $2,
           deployed_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [environment, rollout, id]
    );

    if (result.rows.length === 0) {
      throw new ApiError(404, 'Release not found');
    }

    res.json({
      message: 'Release deployed successfully',
      release: result.rows[0],
    });
  } catch (error) {
    next(error);
  }
});

// Rollback release
router.post('/:id/rollback', verifyToken, async (req, res, next) => {
  try {
    const { id } = req.params;
    const { environment = 'production' } = req.body;

    // Set current active releases to paused
    await query(
      `UPDATE releases
       SET status = 'paused'
       WHERE app_id = (SELECT app_id FROM releases WHERE id = $1)
         AND environment = $2
         AND status = 'active'`,
      [id, environment]
    );

    // Activate the rollback version
    const result = await query(
      `UPDATE releases
       SET status = 'active', deployed_at = NOW()
       WHERE id = $1
       RETURNING *`,
      [id]
    );

    if (result.rows.length === 0) {
      throw new ApiError(404, 'Release not found');
    }

    res.json({
      message: 'Rollback successful',
      release: result.rows[0],
    });
  } catch (error) {
    next(error);
  }
});

export default router;

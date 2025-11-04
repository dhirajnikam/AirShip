import express from 'express';
import { verifyToken } from '../middleware/auth.js';
import { query } from '../config/database.js';
import { generateApiKey } from '../middleware/auth.js';
import { ApiError } from '../middleware/errorHandler.js';

const router = express.Router();

// List apps
router.get('/', verifyToken, async (req, res, next) => {
  try {
    const userId = req.user.id;

    const result = await query(
      `SELECT a.* FROM apps a
       JOIN organizations o ON a.organization_id = o.id
       WHERE o.user_id = $1
       ORDER BY a.created_at DESC`,
      [userId]
    );

    res.json(result.rows);
  } catch (error) {
    next(error);
  }
});

// Create app
router.post('/', verifyToken, async (req, res, next) => {
  try {
    const { name, packageName, platform = 'both' } = req.body;
    const userId = req.user.id;

    // Validate input
    if (!name || !packageName) {
      throw new ApiError(400, 'Name and package name are required');
    }

    // Get user's organization
    const orgResult = await query(
      'SELECT id FROM organizations WHERE user_id = $1 LIMIT 1',
      [userId]
    );

    if (orgResult.rows.length === 0) {
      throw new ApiError(400, 'No organization found');
    }

    const organizationId = orgResult.rows[0].id;

    // Generate API key
    const apiKey = generateApiKey();

    // Create app
    const result = await query(
      `INSERT INTO apps
       (id, organization_id, name, package_name, platform, api_key, created_at)
       VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, NOW())
       RETURNING *`,
      [organizationId, name, packageName, platform, apiKey]
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    next(error);
  }
});

// Get app by ID
router.get('/:id', verifyToken, async (req, res, next) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const result = await query(
      `SELECT a.* FROM apps a
       JOIN organizations o ON a.organization_id = o.id
       WHERE a.id = $1 AND o.user_id = $2`,
      [id, userId]
    );

    if (result.rows.length === 0) {
      throw new ApiError(404, 'App not found');
    }

    res.json(result.rows[0]);
  } catch (error) {
    next(error);
  }
});

export default router;

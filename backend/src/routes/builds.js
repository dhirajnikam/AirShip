import express from 'express';
import multer from 'multer';
import crypto from 'crypto';
import fs from 'fs/promises';
import path from 'path';
import { verifyApiKey } from '../middleware/auth.js';
import { query } from '../config/database.js';
import { ApiError } from '../middleware/errorHandler.js';

const router = express.Router();

// Configure multer for file uploads
const storage = multer.diskStorage({
  destination: async (req, file, cb) => {
    const uploadDir = process.env.LOCAL_STORAGE_PATH || './uploads';
    await fs.mkdir(uploadDir, { recursive: true });
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, `${uniqueSuffix}-${file.originalname}`);
  },
});

const upload = multer({
  storage,
  limits: {
    fileSize: 100 * 1024 * 1024, // 100MB max
  },
  fileFilter: (req, file, cb) => {
    // Accept zip files and common mobile app formats
    const allowedTypes = [
      'application/zip',
      'application/x-zip-compressed',
      'application/octet-stream',
    ];

    if (allowedTypes.includes(file.mimetype) ||
        file.originalname.match(/\.(zip|apk|ipa|aab)$/)) {
      cb(null, true);
    } else {
      cb(new Error('Invalid file type'));
    }
  },
});

// Upload build
router.post('/upload', verifyApiKey, upload.single('file'), async (req, res, next) => {
  try {
    const {
      appId,
      version,
      buildNumber,
      platform,
      releaseNotes = '',
      environment = 'staging',
    } = req.body;

    const file = req.file;

    if (!file) {
      throw new ApiError(400, 'No file uploaded');
    }

    // Calculate checksum
    const fileBuffer = await fs.readFile(file.path);
    const checksum = crypto.createHash('sha256').update(fileBuffer).digest('hex');

    // Get file size
    const stats = await fs.stat(file.path);
    const fileSize = stats.size;

    // In production, upload to S3/CDN
    // For now, use local path
    const artifactUrl = process.env.USE_LOCAL_STORAGE === 'true'
      ? `${process.env.API_URL}/uploads/${file.filename}`
      : `${process.env.CDN_URL}/artifacts/${file.filename}`;

    // Create release
    const result = await query(
      `INSERT INTO releases
       (id, app_id, version, build_number, platform, artifact_url,
        artifact_size, checksum, release_notes, status, environment,
        created_at, created_by)
       VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, $7, $8, 'draft', $9, NOW(), $10)
       RETURNING *`,
      [
        appId,
        version,
        parseInt(buildNumber),
        platform,
        artifactUrl,
        fileSize,
        checksum,
        releaseNotes,
        environment,
        req.user?.id || null,
      ]
    );

    const release = result.rows[0];

    res.status(201).json({
      releaseId: release.id,
      version: release.version,
      buildNumber: release.build_number,
      uploadUrl: artifactUrl,
      checksum,
      status: release.status,
      message: 'Build uploaded successfully',
    });
  } catch (error) {
    // Clean up uploaded file on error
    if (req.file) {
      await fs.unlink(req.file.path).catch(() => {});
    }
    next(error);
  }
});

export default router;

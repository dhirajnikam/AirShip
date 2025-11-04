import jwt from 'jsonwebtoken';
import { query } from '../config/database.js';

const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key';

// Verify JWT token
export const verifyToken = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        error: 'Unauthorized',
        message: 'No token provided',
      });
    }

    const token = authHeader.substring(7);

    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      req.user = decoded;
      next();
    } catch (error) {
      return res.status(401).json({
        error: 'Unauthorized',
        message: 'Invalid token',
      });
    }
  } catch (error) {
    next(error);
  }
};

// Verify API key (for app authentication)
export const verifyApiKey = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    const appId = req.headers['x-airship-app-id'];

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        error: 'Unauthorized',
        message: 'No API key provided',
      });
    }

    const apiKey = authHeader.substring(7);

    // Verify API key and get app
    const result = await query(
      'SELECT * FROM apps WHERE api_key = $1 AND id = $2',
      [apiKey, appId]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({
        error: 'Unauthorized',
        message: 'Invalid API key or app ID',
      });
    }

    req.app = result.rows[0];
    next();
  } catch (error) {
    next(error);
  }
};

// Generate JWT token
export const generateToken = (payload) => {
  return jwt.sign(payload, JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
};

// Generate API key
export const generateApiKey = () => {
  const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  let apiKey = 'as_';

  for (let i = 0; i < 32; i++) {
    apiKey += characters.charAt(Math.floor(Math.random() * characters.length));
  }

  return apiKey;
};

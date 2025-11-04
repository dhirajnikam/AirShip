export const errorHandler = (err, req, res, next) => {
  console.error('Error:', err);

  // Default error
  let status = err.status || 500;
  let message = err.message || 'Internal Server Error';

  // Database errors
  if (err.code === '23505') {
    status = 409;
    message = 'Resource already exists';
  } else if (err.code === '23503') {
    status = 400;
    message = 'Invalid reference';
  }

  // Validation errors
  if (err.name === 'ValidationError') {
    status = 400;
  }

  res.status(status).json({
    error: err.name || 'Error',
    message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
};

export class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
    this.name = 'ApiError';
  }
}

/// Error codes for AirShip exceptions
enum AirShipErrorCode {
  /// Network error occurred
  networkError,

  /// Update download failed
  downloadFailed,

  /// Update installation failed
  installationFailed,

  /// Update verification failed (checksum mismatch)
  verificationFailed,

  /// Invalid configuration
  configurationError,

  /// Not initialized
  notInitialized,

  /// Unknown error
  unknown,
}

/// Exception thrown by AirShip SDK
class AirShipException implements Exception {
  /// Error code
  final AirShipErrorCode code;

  /// Error message
  final String message;

  /// Optional stack trace
  final StackTrace? stackTrace;

  const AirShipException({
    required this.code,
    required this.message,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'AirShipException(code: $code, message: $message)';
  }
}

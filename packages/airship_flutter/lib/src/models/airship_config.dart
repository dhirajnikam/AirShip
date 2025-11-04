/// Configuration options for AirShip SDK
class AirShipConfig {
  /// How often to check for updates (default: 6 hours)
  final Duration checkFrequency;

  /// Whether to automatically download updates (default: true)
  final bool autoDownload;

  /// Only download updates on WiFi (default: false)
  final bool wifiOnly;

  /// Show progress indicator during download (default: false)
  final bool showProgressIndicator;

  /// Environment name (e.g., 'production', 'staging')
  final String environment;

  /// Custom API endpoint (optional)
  final String? apiEndpoint;

  /// Enable debug logging (default: false)
  final bool debug;

  /// Timeout for network requests (default: 30 seconds)
  final Duration timeout;

  const AirShipConfig({
    this.checkFrequency = const Duration(hours: 6),
    this.autoDownload = true,
    this.wifiOnly = false,
    this.showProgressIndicator = false,
    this.environment = 'production',
    this.apiEndpoint,
    this.debug = false,
    this.timeout = const Duration(seconds: 30),
  });

  /// Create a copy with updated values
  AirShipConfig copyWith({
    Duration? checkFrequency,
    bool? autoDownload,
    bool? wifiOnly,
    bool? showProgressIndicator,
    String? environment,
    String? apiEndpoint,
    bool? debug,
    Duration? timeout,
  }) {
    return AirShipConfig(
      checkFrequency: checkFrequency ?? this.checkFrequency,
      autoDownload: autoDownload ?? this.autoDownload,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      showProgressIndicator: showProgressIndicator ?? this.showProgressIndicator,
      environment: environment ?? this.environment,
      apiEndpoint: apiEndpoint ?? this.apiEndpoint,
      debug: debug ?? this.debug,
      timeout: timeout ?? this.timeout,
    );
  }
}

/// Information about an available update
class UpdateInfo {
  /// Whether an update is available
  final bool isAvailable;

  /// Version string of the update (e.g., "1.0.1")
  final String? version;

  /// Build number of the update
  final int? buildNumber;

  /// Size of the update in bytes
  final int? size;

  /// Release notes for the update
  final String? releaseNotes;

  /// Whether this update is mandatory
  final bool mandatory;

  /// Download URL for the update artifact
  final String? downloadUrl;

  /// SHA-256 checksum for integrity verification
  final String? checksum;

  const UpdateInfo({
    required this.isAvailable,
    this.version,
    this.buildNumber,
    this.size,
    this.releaseNotes,
    this.mandatory = false,
    this.downloadUrl,
    this.checksum,
  });

  /// Create UpdateInfo from JSON response
  factory UpdateInfo.fromJson(Map<String, dynamic> json) {
    return UpdateInfo(
      isAvailable: json['updateAvailable'] ?? false,
      version: json['version'],
      buildNumber: json['buildNumber'],
      size: json['size'],
      releaseNotes: json['releaseNotes'],
      mandatory: json['mandatory'] ?? false,
      downloadUrl: json['downloadUrl'],
      checksum: json['checksum'],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'updateAvailable': isAvailable,
      'version': version,
      'buildNumber': buildNumber,
      'size': size,
      'releaseNotes': releaseNotes,
      'mandatory': mandatory,
      'downloadUrl': downloadUrl,
      'checksum': checksum,
    };
  }

  /// Create an UpdateInfo indicating no update is available
  factory UpdateInfo.noUpdate() {
    return const UpdateInfo(isAvailable: false);
  }

  @override
  String toString() {
    return 'UpdateInfo(isAvailable: $isAvailable, version: $version, '
        'buildNumber: $buildNumber, size: $size, mandatory: $mandatory)';
  }
}

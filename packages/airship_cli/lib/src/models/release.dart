/// Release model
class Release {
  final String id;
  final String appId;
  final String version;
  final int buildNumber;
  final String platform;
  final String? artifactUrl;
  final int? artifactSize;
  final String? checksum;
  final String? releaseNotes;
  final String status;
  final DateTime createdAt;
  final DateTime? deployedAt;
  final String? createdBy;

  Release({
    required this.id,
    required this.appId,
    required this.version,
    required this.buildNumber,
    required this.platform,
    this.artifactUrl,
    this.artifactSize,
    this.checksum,
    this.releaseNotes,
    required this.status,
    required this.createdAt,
    this.deployedAt,
    this.createdBy,
  });

  factory Release.fromJson(Map<String, dynamic> json) {
    return Release(
      id: json['id'],
      appId: json['appId'],
      version: json['version'],
      buildNumber: json['buildNumber'],
      platform: json['platform'],
      artifactUrl: json['artifactUrl'],
      artifactSize: json['artifactSize'],
      checksum: json['checksum'],
      releaseNotes: json['releaseNotes'],
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      deployedAt: json['deployedAt'] != null
          ? DateTime.parse(json['deployedAt'])
          : null,
      createdBy: json['createdBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appId': appId,
      'version': version,
      'buildNumber': buildNumber,
      'platform': platform,
      'artifactUrl': artifactUrl,
      'artifactSize': artifactSize,
      'checksum': checksum,
      'releaseNotes': releaseNotes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'deployedAt': deployedAt?.toIso8601String(),
      'createdBy': createdBy,
    };
  }
}

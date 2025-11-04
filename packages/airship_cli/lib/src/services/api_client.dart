import 'dart:io';
import 'package:dio/dio.dart';
import '../models/release.dart';

/// API client for AirShip backend
class ApiClient {
  final String apiKey;
  final String apiEndpoint;
  late final Dio _dio;

  ApiClient({
    required this.apiKey,
    this.apiEndpoint = 'https://api.airship.dev',
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: apiEndpoint,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  /// Upload a build artifact
  Future<Map<String, dynamic>> uploadBuild({
    required String appId,
    required String version,
    required int buildNumber,
    required String platform,
    required String filePath,
    String? releaseNotes,
    String environment = 'staging',
    void Function(double progress)? onProgress,
  }) async {
    final file = File(filePath);

    if (!file.existsSync()) {
      throw Exception('File not found: $filePath');
    }

    final formData = FormData.fromMap({
      'appId': appId,
      'version': version,
      'buildNumber': buildNumber,
      'platform': platform,
      'releaseNotes': releaseNotes ?? '',
      'environment': environment,
      'file': await MultipartFile.fromFile(
        filePath,
        filename: file.path.split('/').last,
      ),
    });

    final response = await _dio.post(
      '/api/v1/builds/upload',
      data: formData,
      onSendProgress: (sent, total) {
        if (onProgress != null && total != -1) {
          onProgress((sent / total) * 100);
        }
      },
    );

    return response.data as Map<String, dynamic>;
  }

  /// List releases
  Future<List<Release>> listReleases({
    required String appId,
    int limit = 10,
    String? environment,
  }) async {
    final response = await _dio.get(
      '/api/v1/releases',
      queryParameters: {
        'appId': appId,
        'limit': limit,
        if (environment != null && environment != 'all') 'environment': environment,
      },
    );

    final releases = (response.data as List)
        .map((json) => Release.fromJson(json))
        .toList();

    return releases;
  }

  /// Get release info
  Future<Release> getReleaseInfo({
    required String appId,
    required String version,
  }) async {
    final response = await _dio.get(
      '/api/v1/releases/$version',
      queryParameters: {'appId': appId},
    );

    return Release.fromJson(response.data);
  }

  /// Deploy a release
  Future<void> deployRelease({
    required String releaseId,
    required String environment,
    int rollout = 100,
  }) async {
    await _dio.post(
      '/api/v1/releases/$releaseId/deploy',
      data: {
        'environment': environment,
        'rollout': rollout,
      },
    );
  }

  /// Rollback to a version
  Future<void> rollbackRelease({
    required String releaseId,
    required String environment,
  }) async {
    await _dio.post(
      '/api/v1/releases/$releaseId/rollback',
      data: {
        'environment': environment,
      },
    );
  }

  /// List apps
  Future<List<Map<String, dynamic>>> listApps() async {
    final response = await _dio.get('/api/v1/apps');
    return List<Map<String, dynamic>>.from(response.data);
  }

  /// Create app
  Future<Map<String, dynamic>> createApp({
    required String name,
    required String packageName,
    required String platform,
  }) async {
    final response = await _dio.post(
      '/api/v1/apps',
      data: {
        'name': name,
        'packageName': packageName,
        'platform': platform,
      },
    );

    return response.data as Map<String, dynamic>;
  }

  /// Get analytics
  Future<Map<String, dynamic>> getAnalytics({
    required String appId,
    String? version,
    int days = 7,
  }) async {
    final response = await _dio.get(
      '/api/v1/analytics',
      queryParameters: {
        'appId': appId,
        if (version != null) 'version': version,
        'days': days,
      },
    );

    return response.data as Map<String, dynamic>;
  }
}

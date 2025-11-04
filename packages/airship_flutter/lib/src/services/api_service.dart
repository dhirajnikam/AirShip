import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/update_info.dart';
import '../models/airship_exception.dart';
import '../models/airship_config.dart';

/// Service for communicating with AirShip API
class ApiService {
  final String apiKey;
  final String appId;
  final AirShipConfig config;
  late final Dio _dio;

  ApiService({
    required this.apiKey,
    required this.appId,
    required this.config,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: config.apiEndpoint ?? 'https://api.airship.dev',
        connectTimeout: config.timeout,
        receiveTimeout: config.timeout,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'X-AirShip-App-Id': appId,
          'Content-Type': 'application/json',
        },
      ),
    );

    if (config.debug) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }
  }

  /// Check if an update is available
  Future<UpdateInfo> checkForUpdate({
    required String currentVersion,
    required int buildNumber,
    required String platform,
    String? deviceId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/updates/check',
        queryParameters: {
          'currentVersion': currentVersion,
          'buildNumber': buildNumber,
          'platform': platform,
          'osVersion': _getOSVersion(),
          'deviceId': deviceId,
          'environment': config.environment,
        },
      );

      if (response.statusCode == 200) {
        return UpdateInfo.fromJson(response.data);
      } else {
        return UpdateInfo.noUpdate();
      }
    } on DioException catch (e) {
      if (config.debug) {
        debugPrint('AirShip: Network error checking for update: $e');
      }

      // Return no update on network errors to fail gracefully
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return UpdateInfo.noUpdate();
      }

      throw AirShipException(
        code: AirShipErrorCode.networkError,
        message: 'Failed to check for updates: ${e.message}',
      );
    } catch (e) {
      if (config.debug) {
        debugPrint('AirShip: Error checking for update: $e');
      }
      throw AirShipException(
        code: AirShipErrorCode.unknown,
        message: 'Unexpected error checking for updates: $e',
      );
    }
  }

  /// Download update artifact
  Future<String> downloadUpdate({
    required String downloadUrl,
    required String savePath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      await _dio.download(
        downloadUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            final progress = (received / total * 100);
            onProgress(progress);
          }
        },
      );

      return savePath;
    } on DioException catch (e) {
      if (config.debug) {
        debugPrint('AirShip: Download failed: $e');
      }
      throw AirShipException(
        code: AirShipErrorCode.downloadFailed,
        message: 'Failed to download update: ${e.message}',
      );
    } catch (e) {
      if (config.debug) {
        debugPrint('AirShip: Download error: $e');
      }
      throw AirShipException(
        code: AirShipErrorCode.downloadFailed,
        message: 'Unexpected error during download: $e',
      );
    }
  }

  /// Get OS version
  String _getOSVersion() {
    try {
      if (Platform.isAndroid) {
        return 'Android ${Platform.operatingSystemVersion}';
      } else if (Platform.isIOS) {
        return 'iOS ${Platform.operatingSystemVersion}';
      } else {
        return Platform.operatingSystemVersion;
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Report update installation status
  Future<void> reportInstallation({
    required String version,
    required bool success,
    String? errorMessage,
  }) async {
    try {
      await _dio.post(
        '/api/v1/updates/report',
        data: {
          'version': version,
          'success': success,
          'errorMessage': errorMessage,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      // Don't throw error for reporting failures
      if (config.debug) {
        debugPrint('AirShip: Failed to report installation: $e');
      }
    }
  }
}

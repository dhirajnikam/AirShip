import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'models/update_strategy.dart';
import 'models/update_info.dart';
import 'models/airship_config.dart';
import 'models/airship_exception.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'services/update_service.dart';

/// Main AirShip SDK class
class AirShip {
  static AirShip? _instance;
  static bool _initialized = false;

  late final String _apiKey;
  late final String _appId;
  late final UpdateStrategy _updateStrategy;
  late final AirShipConfig _config;

  late final ApiService _apiService;
  late final StorageService _storageService;
  late final UpdateService _updateService;

  late String _currentVersion;
  late int _currentBuildNumber;

  AirShip._();

  /// Initialize AirShip SDK
  ///
  /// Must be called before using any other AirShip methods.
  /// Typically called in main() before runApp().
  ///
  /// ```dart
  /// await AirShip.initialize(
  ///   apiKey: 'your_api_key',
  ///   appId: 'your_app_id',
  ///   updateStrategy: UpdateStrategy.onNextLaunch,
  /// );
  /// ```
  static Future<void> initialize({
    required String apiKey,
    required String appId,
    UpdateStrategy updateStrategy = UpdateStrategy.onNextLaunch,
    AirShipConfig? config,
  }) async {
    if (_initialized) {
      if (config?.debug ?? false) {
        debugPrint('AirShip: Already initialized');
      }
      return;
    }

    _instance = AirShip._();
    _instance!._apiKey = apiKey;
    _instance!._appId = appId;
    _instance!._updateStrategy = updateStrategy;
    _instance!._config = config ?? const AirShipConfig();

    // Initialize services
    _instance!._apiService = ApiService(
      apiKey: apiKey,
      appId: appId,
      config: _instance!._config,
    );

    _instance!._storageService = StorageService(
      debug: _instance!._config.debug,
    );

    _instance!._updateService = UpdateService(
      storageService: _instance!._storageService,
      debug: _instance!._config.debug,
    );

    // Get current version info
    await _instance!._initializeVersion();

    _initialized = true;

    if (_instance!._config.debug) {
      debugPrint('AirShip: Initialized successfully');
      debugPrint('AirShip: Version ${_instance!._currentVersion} '
          '(${_instance!._currentBuildNumber})');
    }

    // Check for pending update from previous launch
    await _instance!._checkPendingUpdate();

    // Auto-check for updates based on strategy
    if (updateStrategy == UpdateStrategy.onNextLaunch ||
        updateStrategy == UpdateStrategy.immediate) {
      await _instance!._autoCheckForUpdates();
    }
  }

  /// Initialize version information
  Future<void> _initializeVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      _currentVersion = packageInfo.version;
      _currentBuildNumber = int.parse(packageInfo.buildNumber);

      // Check if we have a stored version (from previous update)
      final storedVersion = await _storageService.getCurrentVersion();
      final storedBuildNumber = await _storageService.getCurrentBuildNumber();

      if (storedVersion != null && storedBuildNumber != null) {
        // Use stored version if available (might be from an update)
        _currentVersion = storedVersion;
        _currentBuildNumber = storedBuildNumber;
      } else {
        // Save initial version
        await _storageService.saveCurrentVersion(_currentVersion, _currentBuildNumber);
      }
    } catch (e) {
      if (_config.debug) {
        debugPrint('AirShip: Error initializing version: $e');
      }
      // Fallback to default values
      _currentVersion = '1.0.0';
      _currentBuildNumber = 1;
    }
  }

  /// Check for pending update from previous launch
  Future<void> _checkPendingUpdate() async {
    try {
      final pendingUpdate = await _storageService.getPendingUpdate();

      if (pendingUpdate != null) {
        if (_config.debug) {
          debugPrint('AirShip: Found pending update: ${pendingUpdate['version']}');
        }

        // Install pending update
        // In a real implementation, this would apply the update
        await _storageService.clearPendingUpdate();
      }
    } catch (e) {
      if (_config.debug) {
        debugPrint('AirShip: Error checking pending update: $e');
      }
    }
  }

  /// Auto-check for updates based on strategy
  Future<void> _autoCheckForUpdates() async {
    try {
      // Check if enough time has passed since last check
      final lastCheck = await _storageService.getLastCheckTime();
      if (lastCheck != null) {
        final timeSinceCheck = DateTime.now().difference(lastCheck);
        if (timeSinceCheck < _config.checkFrequency) {
          if (_config.debug) {
            debugPrint('AirShip: Skipping check, too soon since last check');
          }
          return;
        }
      }

      final updateInfo = await checkForUpdate();

      if (updateInfo.isAvailable) {
        if (_config.debug) {
          debugPrint('AirShip: Update available: ${updateInfo.version}');
        }

        if (_updateStrategy == UpdateStrategy.immediate) {
          await downloadAndInstallUpdate();
        } else if (_updateStrategy == UpdateStrategy.onNextLaunch) {
          if (_config.autoDownload) {
            await downloadAndInstallUpdate();
          }
        }
      }
    } catch (e) {
      if (_config.debug) {
        debugPrint('AirShip: Auto-check error: $e');
      }
    }
  }

  /// Check if an update is available
  ///
  /// Returns [UpdateInfo] with details about the available update.
  ///
  /// ```dart
  /// final updateInfo = await AirShip.checkForUpdate();
  /// if (updateInfo.isAvailable) {
  ///   print('New version: ${updateInfo.version}');
  /// }
  /// ```
  static Future<UpdateInfo> checkForUpdate() async {
    _ensureInitialized();

    try {
      final deviceId = await _instance!._storageService.getDeviceId();
      final platform = Platform.isAndroid ? 'android' : 'ios';

      final updateInfo = await _instance!._apiService.checkForUpdate(
        currentVersion: _instance!._currentVersion,
        buildNumber: _instance!._currentBuildNumber,
        platform: platform,
        deviceId: deviceId,
      );

      await _instance!._storageService.saveLastCheckTime();

      return updateInfo;
    } catch (e) {
      if (_instance!._config.debug) {
        debugPrint('AirShip: Check for update error: $e');
      }
      rethrow;
    }
  }

  /// Download and install an available update
  ///
  /// Optionally provide [onProgress] callback to track download progress.
  ///
  /// ```dart
  /// await AirShip.downloadAndInstallUpdate(
  ///   onProgress: (progress) => print('Progress: $progress%'),
  /// );
  /// ```
  static Future<void> downloadAndInstallUpdate({
    void Function(double progress)? onProgress,
  }) async {
    _ensureInitialized();

    try {
      // Check for update
      final updateInfo = await checkForUpdate();

      if (!updateInfo.isAvailable) {
        if (_instance!._config.debug) {
          debugPrint('AirShip: No update available');
        }
        return;
      }

      // Download update
      final updatesDir = await _instance!._storageService.getUpdatesDirectory();
      final downloadPath = '${updatesDir.path}/update_${updateInfo.version}.zip';

      if (_instance!._config.debug) {
        debugPrint('AirShip: Downloading update to $downloadPath');
      }

      await _instance!._apiService.downloadUpdate(
        downloadUrl: updateInfo.downloadUrl!,
        savePath: downloadPath,
        onProgress: onProgress,
      );

      // Verify update
      if (_instance!._config.debug) {
        debugPrint('AirShip: Verifying update');
      }

      await _instance!._updateService.verifyUpdate(
        downloadPath,
        updateInfo.checksum!,
      );

      // Save previous version for rollback
      await _instance!._storageService.savePreviousVersion(
        _instance!._currentVersion,
        _instance!._currentBuildNumber,
      );

      // Install or save for next launch
      if (_instance!._updateStrategy == UpdateStrategy.immediate) {
        await _instance!._updateService.installUpdate(updateInfo, downloadPath);

        // Report success
        await _instance!._apiService.reportInstallation(
          version: updateInfo.version!,
          success: true,
        );

        if (_instance!._config.debug) {
          debugPrint('AirShip: Update installed, restart required');
        }
      } else {
        // Save for installation on next launch
        await _instance!._storageService.savePendingUpdate(
          updateInfo.version!,
          downloadPath,
        );

        if (_instance!._config.debug) {
          debugPrint('AirShip: Update ready for next launch');
        }
      }
    } catch (e) {
      if (_instance!._config.debug) {
        debugPrint('AirShip: Download and install error: $e');
      }

      // Report failure
      try {
        await _instance!._apiService.reportInstallation(
          version: 'unknown',
          success: false,
          errorMessage: e.toString(),
        );
      } catch (_) {}

      rethrow;
    }
  }

  /// Restart the app to apply updates
  ///
  /// Note: This will terminate the current app instance.
  ///
  /// ```dart
  /// await AirShip.restartApp();
  /// ```
  static Future<void> restartApp() async {
    _ensureInitialized();

    if (_instance!._config.debug) {
      debugPrint('AirShip: Restarting app');
    }

    // Platform-specific restart implementation would go here
    // For now, we'll use SystemNavigator to exit
    await SystemNavigator.pop();
  }

  /// Get current app version
  ///
  /// ```dart
  /// String version = await AirShip.getCurrentVersion();
  /// print('Current version: $version');
  /// ```
  static Future<String> getCurrentVersion() async {
    _ensureInitialized();
    return _instance!._currentVersion;
  }

  /// Get current build number
  ///
  /// ```dart
  /// int buildNumber = await AirShip.getCurrentBuildNumber();
  /// ```
  static Future<int> getCurrentBuildNumber() async {
    _ensureInitialized();
    return _instance!._currentBuildNumber;
  }

  /// Rollback to previous version
  ///
  /// ```dart
  /// await AirShip.rollback();
  /// ```
  static Future<void> rollback() async {
    _ensureInitialized();

    try {
      await _instance!._updateService.rollback();

      if (_instance!._config.debug) {
        debugPrint('AirShip: Rollback successful, restart required');
      }
    } catch (e) {
      if (_instance!._config.debug) {
        debugPrint('AirShip: Rollback error: $e');
      }
      rethrow;
    }
  }

  /// Check if AirShip is initialized
  static bool get isInitialized => _initialized;

  /// Ensure AirShip is initialized before use
  static void _ensureInitialized() {
    if (!_initialized || _instance == null) {
      throw AirShipException(
        code: AirShipErrorCode.notInitialized,
        message: 'AirShip not initialized. Call AirShip.initialize() first.',
      );
    }
  }
}

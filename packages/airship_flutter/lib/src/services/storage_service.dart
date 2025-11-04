import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Service for local storage operations
class StorageService {
  static const String _keyCurrentVersion = 'airship_current_version';
  static const String _keyCurrentBuildNumber = 'airship_current_build_number';
  static const String _keyPendingUpdate = 'airship_pending_update';
  static const String _keyLastCheckTime = 'airship_last_check_time';
  static const String _keyPreviousVersion = 'airship_previous_version';
  static const String _keyDeviceId = 'airship_device_id';

  final bool debug;

  StorageService({this.debug = false});

  /// Get application documents directory
  Future<Directory> getAppDirectory() async {
    return await getApplicationDocumentsDirectory();
  }

  /// Get AirShip storage directory
  Future<Directory> getAirShipDirectory() async {
    final appDir = await getAppDirectory();
    final airshipDir = Directory('${appDir.path}/airship');

    if (!await airshipDir.exists()) {
      await airshipDir.create(recursive: true);
    }

    return airshipDir;
  }

  /// Get updates directory
  Future<Directory> getUpdatesDirectory() async {
    final airshipDir = await getAirShipDirectory();
    final updatesDir = Directory('${airshipDir.path}/updates');

    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    }

    return updatesDir;
  }

  /// Get backup directory
  Future<Directory> getBackupDirectory() async {
    final airshipDir = await getAirShipDirectory();
    final backupDir = Directory('${airshipDir.path}/backup');

    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    return backupDir;
  }

  /// Save current version
  Future<void> saveCurrentVersion(String version, int buildNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentVersion, version);
    await prefs.setInt(_keyCurrentBuildNumber, buildNumber);

    if (debug) {
      debugPrint('AirShip: Saved current version: $version ($buildNumber)');
    }
  }

  /// Get current version
  Future<String?> getCurrentVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentVersion);
  }

  /// Get current build number
  Future<int?> getCurrentBuildNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCurrentBuildNumber);
  }

  /// Save pending update info
  Future<void> savePendingUpdate(String version, String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPendingUpdate, '$version|$filePath');

    if (debug) {
      debugPrint('AirShip: Saved pending update: $version');
    }
  }

  /// Get pending update info
  Future<Map<String, String>?> getPendingUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getString(_keyPendingUpdate);

    if (pending == null) return null;

    final parts = pending.split('|');
    if (parts.length != 2) return null;

    return {
      'version': parts[0],
      'filePath': parts[1],
    };
  }

  /// Clear pending update
  Future<void> clearPendingUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPendingUpdate);

    if (debug) {
      debugPrint('AirShip: Cleared pending update');
    }
  }

  /// Save last check time
  Future<void> saveLastCheckTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastCheckTime, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get last check time
  Future<DateTime?> getLastCheckTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_keyLastCheckTime);

    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Save previous version (for rollback)
  Future<void> savePreviousVersion(String version, int buildNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPreviousVersion, '$version|$buildNumber');

    if (debug) {
      debugPrint('AirShip: Saved previous version: $version ($buildNumber)');
    }
  }

  /// Get previous version
  Future<Map<String, dynamic>?> getPreviousVersion() async {
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getString(_keyPreviousVersion);

    if (previous == null) return null;

    final parts = previous.split('|');
    if (parts.length != 2) return null;

    return {
      'version': parts[0],
      'buildNumber': int.parse(parts[1]),
    };
  }

  /// Get or create device ID
  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(_keyDeviceId);

    if (deviceId == null) {
      deviceId = _generateDeviceId();
      await prefs.setString(_keyDeviceId, deviceId);
    }

    return deviceId;
  }

  /// Generate a unique device ID
  String _generateDeviceId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = timestamp.hashCode;
    return 'device_$timestamp$random';
  }

  /// Clean old update files
  Future<void> cleanOldUpdates() async {
    try {
      final updatesDir = await getUpdatesDirectory();
      final files = updatesDir.listSync();

      for (var file in files) {
        if (file is File) {
          await file.delete();
          if (debug) {
            debugPrint('AirShip: Deleted old update file: ${file.path}');
          }
        }
      }
    } catch (e) {
      if (debug) {
        debugPrint('AirShip: Error cleaning old updates: $e');
      }
    }
  }
}

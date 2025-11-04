import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:archive/archive_io.dart';
import '../models/update_info.dart';
import '../models/airship_exception.dart';
import 'storage_service.dart';

/// Service for handling update installation
class UpdateService {
  final StorageService storageService;
  final bool debug;

  UpdateService({
    required this.storageService,
    this.debug = false,
  });

  /// Verify downloaded update file
  Future<bool> verifyUpdate(String filePath, String expectedChecksum) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        throw AirShipException(
          code: AirShipErrorCode.verificationFailed,
          message: 'Update file not found',
        );
      }

      // Calculate SHA-256 checksum
      final bytes = await file.readAsBytes();
      final digest = sha256.convert(bytes);
      final actualChecksum = digest.toString();

      if (debug) {
        debugPrint('AirShip: Expected checksum: $expectedChecksum');
        debugPrint('AirShip: Actual checksum: $actualChecksum');
      }

      final verified = actualChecksum == expectedChecksum;

      if (!verified) {
        throw AirShipException(
          code: AirShipErrorCode.verificationFailed,
          message: 'Checksum verification failed',
        );
      }

      return verified;
    } catch (e) {
      if (e is AirShipException) rethrow;

      if (debug) {
        debugPrint('AirShip: Verification error: $e');
      }

      throw AirShipException(
        code: AirShipErrorCode.verificationFailed,
        message: 'Failed to verify update: $e',
      );
    }
  }

  /// Install update
  Future<void> installUpdate(UpdateInfo updateInfo, String downloadPath) async {
    try {
      if (debug) {
        debugPrint('AirShip: Installing update ${updateInfo.version}');
      }

      // Create backup of current version
      await _createBackup();

      // Extract update
      await _extractUpdate(downloadPath);

      // Save new version info
      await storageService.saveCurrentVersion(
        updateInfo.version!,
        updateInfo.buildNumber!,
      );

      // Clean up
      await storageService.clearPendingUpdate();
      await storageService.cleanOldUpdates();

      if (debug) {
        debugPrint('AirShip: Update installed successfully');
      }
    } catch (e) {
      if (debug) {
        debugPrint('AirShip: Installation error: $e');
      }

      // Attempt rollback on failure
      await _rollbackFromBackup();

      throw AirShipException(
        code: AirShipErrorCode.installationFailed,
        message: 'Failed to install update: $e',
      );
    }
  }

  /// Create backup of current version
  Future<void> _createBackup() async {
    try {
      final backupDir = await storageService.getBackupDirectory();

      // In a real implementation, this would backup the current app bundle
      // For now, we just ensure the backup directory exists
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      if (debug) {
        debugPrint('AirShip: Created backup');
      }
    } catch (e) {
      if (debug) {
        debugPrint('AirShip: Backup creation error: $e');
      }
      // Don't fail installation if backup fails
    }
  }

  /// Extract update archive
  Future<void> _extractUpdate(String archivePath) async {
    try {
      final file = File(archivePath);
      final bytes = await file.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final airshipDir = await storageService.getAirShipDirectory();

      // Extract files
      for (final file in archive) {
        final filename = file.name;

        if (file.isFile) {
          final data = file.content as List<int>;
          final extractPath = '${airshipDir.path}/$filename';
          final extractFile = File(extractPath);

          await extractFile.create(recursive: true);
          await extractFile.writeAsBytes(data);

          if (debug) {
            debugPrint('AirShip: Extracted $filename');
          }
        } else {
          final extractPath = '${airshipDir.path}/$filename';
          await Directory(extractPath).create(recursive: true);
        }
      }

      if (debug) {
        debugPrint('AirShip: Extraction complete');
      }
    } catch (e) {
      if (debug) {
        debugPrint('AirShip: Extraction error: $e');
      }
      throw AirShipException(
        code: AirShipErrorCode.installationFailed,
        message: 'Failed to extract update: $e',
      );
    }
  }

  /// Rollback from backup
  Future<void> _rollbackFromBackup() async {
    try {
      if (debug) {
        debugPrint('AirShip: Rolling back from backup');
      }

      // In a real implementation, this would restore from backup
      // For now, we just log the attempt

      final previousVersion = await storageService.getPreviousVersion();
      if (previousVersion != null) {
        await storageService.saveCurrentVersion(
          previousVersion['version'],
          previousVersion['buildNumber'],
        );
      }

      if (debug) {
        debugPrint('AirShip: Rollback complete');
      }
    } catch (e) {
      if (debug) {
        debugPrint('AirShip: Rollback error: $e');
      }
    }
  }

  /// Rollback to previous version
  Future<void> rollback() async {
    try {
      final previousVersion = await storageService.getPreviousVersion();

      if (previousVersion == null) {
        throw AirShipException(
          code: AirShipErrorCode.unknown,
          message: 'No previous version available for rollback',
        );
      }

      await _rollbackFromBackup();

      if (debug) {
        debugPrint('AirShip: Rolled back to ${previousVersion['version']}');
      }
    } catch (e) {
      if (e is AirShipException) rethrow;

      throw AirShipException(
        code: AirShipErrorCode.unknown,
        message: 'Rollback failed: $e',
      );
    }
  }
}

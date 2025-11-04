import 'dart:io';
import 'package:path/path.dart' as path;

/// Service for managing authentication
class AuthService {
  static const String _configDir = '.airship';
  static const String _credentialsFile = 'credentials';

  /// Get config directory path
  String _getConfigDirPath() {
    final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    if (home == null) {
      throw Exception('Could not determine home directory');
    }
    return path.join(home, _configDir);
  }

  /// Get credentials file path
  String _getCredentialsPath() {
    return path.join(_getConfigDirPath(), _credentialsFile);
  }

  /// Save API key
  Future<void> saveApiKey(String apiKey) async {
    final configDir = Directory(_getConfigDirPath());

    if (!await configDir.exists()) {
      await configDir.create(recursive: true);
    }

    final credentialsFile = File(_getCredentialsPath());
    await credentialsFile.writeAsString(apiKey);

    // Set file permissions to be readable only by owner (Unix-like systems)
    if (!Platform.isWindows) {
      await Process.run('chmod', ['600', credentialsFile.path]);
    }
  }

  /// Load API key
  Future<String?> loadApiKey() async {
    try {
      final credentialsFile = File(_getCredentialsPath());

      if (!await credentialsFile.exists()) {
        return null;
      }

      return await credentialsFile.readAsString();
    } catch (e) {
      return null;
    }
  }

  /// Delete stored credentials
  Future<void> deleteCredentials() async {
    try {
      final credentialsFile = File(_getCredentialsPath());

      if (await credentialsFile.exists()) {
        await credentialsFile.delete();
      }
    } catch (e) {
      // Ignore errors
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final apiKey = await loadApiKey();
    return apiKey != null && apiKey.isNotEmpty;
  }

  /// Get API key from environment or stored credentials
  Future<String?> getApiKey() async {
    // Check environment variable first
    final envApiKey = Platform.environment['AIRSHIP_API_KEY'];
    if (envApiKey != null && envApiKey.isNotEmpty) {
      return envApiKey;
    }

    // Fall back to stored credentials
    return await loadApiKey();
  }
}

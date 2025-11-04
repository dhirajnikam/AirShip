import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import '../models/airship_config.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';

/// Command to manage builds
class BuildCommand extends Command<int> {
  final Logger logger;
  final AuthService authService;

  BuildCommand({
    required this.logger,
    required this.authService,
  }) {
    addSubcommand(BuildUploadCommand(
      logger: logger,
      authService: authService,
    ));
  }

  @override
  String get name => 'build';

  @override
  String get description => 'Manage builds';
}

/// Subcommand to upload a build
class BuildUploadCommand extends Command<int> {
  final Logger logger;
  final AuthService authService;

  BuildUploadCommand({
    required this.logger,
    required this.authService,
  }) {
    argParser
      ..addOption(
        'version',
        abbr: 'v',
        help: 'Version number',
        mandatory: true,
      )
      ..addOption(
        'build-number',
        abbr: 'b',
        help: 'Build number (auto-incremented if not provided)',
      )
      ..addOption(
        'platform',
        abbr: 'p',
        help: 'Platform (android, ios, both)',
        defaultsTo: 'both',
      )
      ..addOption(
        'release-notes',
        abbr: 'n',
        help: 'Release notes',
      )
      ..addOption(
        'env',
        abbr: 'e',
        help: 'Environment (staging, production)',
        defaultsTo: 'staging',
      )
      ..addOption(
        'file',
        abbr: 'f',
        help: 'Path to build artifact',
      );
  }

  @override
  String get name => 'upload';

  @override
  String get description => 'Upload a build to AirShip';

  @override
  Future<int> run() async {
    try {
      // Load configuration
      final config = AirShipProjectConfig.loadFromFile();
      if (config == null) {
        logger.err('No .airship.yaml found. Run ${cyan.wrap('airship init')} first.');
        return ExitCode.usage.code;
      }

      // Check authentication
      final apiKey = await authService.getApiKey();
      if (apiKey == null) {
        logger.err('Not logged in. Run ${cyan.wrap('airship login')} first.');
        return ExitCode.usage.code;
      }

      final apiClient = ApiClient(apiKey: apiKey);

      // Get arguments
      final version = argResults!['version'] as String;
      final buildNumber = argResults!['build-number'] as String?;
      final platform = argResults!['platform'] as String;
      final releaseNotes = argResults!['release-notes'] as String?;
      final environment = argResults!['env'] as String;
      String? filePath = argResults!['file'] as String?;

      // Determine build number
      int buildNum;
      if (buildNumber != null) {
        buildNum = int.parse(buildNumber);
      } else {
        // Auto-increment based on version
        buildNum = version.split('.').map(int.parse).reduce((a, b) => a * 100 + b);
      }

      // Find artifact file if not specified
      if (filePath == null) {
        logger.info('Searching for build artifacts...');

        // Look for common Flutter build outputs
        final possiblePaths = [
          'build/app/outputs/flutter-apk/app-release.apk',
          'build/app/outputs/bundle/release/app-release.aab',
          'build/ios/iphoneos/Runner.app',
        ];

        for (final path in possiblePaths) {
          if (File(path).existsSync()) {
            filePath = path;
            logger.info('Found artifact: ${cyan.wrap(path)}');
            break;
          }
        }

        if (filePath == null) {
          logger.err('No build artifact found. Please build your app first or specify --file');
          return ExitCode.usage.code;
        }
      }

      // Validate file exists
      if (!File(filePath).existsSync()) {
        logger.err('File not found: $filePath');
        return ExitCode.usage.code;
      }

      // Get file size
      final fileSize = await File(filePath).length();
      final fileSizeMB = (fileSize / 1024 / 1024).toStringAsFixed(2);

      logger
        ..info('\nUpload Summary:')
        ..info('  App: ${lightCyan.wrap(config.appName)}')
        ..info('  Version: ${lightCyan.wrap(version)}')
        ..info('  Build: ${lightCyan.wrap('$buildNum')}')
        ..info('  Platform: ${lightCyan.wrap(platform)}')
        ..info('  Environment: ${lightCyan.wrap(environment)}')
        ..info('  File: ${lightCyan.wrap(filePath)}')
        ..info('  Size: ${lightCyan.wrap('$fileSizeMB MB')}\n');

      final confirm = logger.confirm('Proceed with upload?');

      if (!confirm) {
        logger.info('Upload cancelled');
        return ExitCode.success.code;
      }

      // Upload with progress
      final progress = logger.progress('Uploading build');

      try {
        await apiClient.uploadBuild(
          appId: config.appId,
          version: version,
          buildNumber: buildNum,
          platform: platform,
          filePath: filePath,
          releaseNotes: releaseNotes,
          environment: environment,
          onProgress: (percent) {
            progress.update('Uploading build (${percent.toStringAsFixed(0)}%)');
          },
        );

        progress.complete('Build uploaded successfully');

        logger
          ..success('\n✓ Build uploaded successfully!')
          ..info('\nNext steps:')
          ..info('  Deploy: ${cyan.wrap('airship deploy --version $version --env production')}\n');

        return ExitCode.success.code;
      } catch (e) {
        progress.fail('Upload failed');
        logger.err('Error: $e');
        return ExitCode.software.code;
      }
    } catch (e) {
      logger.err('Build upload failed: $e');
      return ExitCode.software.code;
    }
  }
}

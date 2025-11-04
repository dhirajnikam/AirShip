import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import '../models/airship_config.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';

/// Command to initialize AirShip in a project
class InitCommand extends Command<int> {
  final Logger logger;
  final AuthService authService;

  InitCommand({
    required this.logger,
    required this.authService,
  });

  @override
  String get name => 'init';

  @override
  String get description => 'Initialize AirShip configuration in the current project';

  @override
  Future<int> run() async {
    try {
      // Check if already initialized
      if (File('.airship.yaml').existsSync()) {
        final overwrite = logger.confirm(
          '.airship.yaml already exists. Overwrite?',
        );

        if (!overwrite) {
          logger.info('Initialization cancelled');
          return ExitCode.success.code;
        }
      }

      // Check authentication
      final apiKey = await authService.getApiKey();
      if (apiKey == null) {
        logger.err('Not logged in. Run ${cyan.wrap('airship login')} first.');
        return ExitCode.usage.code;
      }

      final apiClient = ApiClient(apiKey: apiKey);

      logger.info('Initializing AirShip configuration...\n');

      // Get app details
      final appName = logger.prompt('App name:');
      final packageName = logger.prompt('Package name (e.g., com.example.app):');

      final platformChoice = logger.chooseOne(
        'Select platform:',
        choices: ['both', 'android', 'ios'],
        defaultValue: 'both',
      );

      // Create app on backend
      final progress = logger.progress('Creating app on AirShip');

      try {
        final appData = await apiClient.createApp(
          name: appName,
          packageName: packageName,
          platform: platformChoice,
        );

        progress.complete('App created successfully');

        // Create configuration file
        final config = AirShipProjectConfig(
          appId: appData['id'],
          appName: appName,
          packageName: packageName,
          platform: platformChoice,
        );

        await config.saveToFile();

        logger
          ..success('\n✓ AirShip initialized successfully!')
          ..info('\nApp ID: ${lightCyan.wrap(config.appId)}')
          ..info('Configuration saved to ${cyan.wrap('.airship.yaml')}\n')
          ..info('Next steps:')
          ..info('  1. Build your app: ${cyan.wrap('flutter build')}')
          ..info('  2. Upload release: ${cyan.wrap('airship build upload --version 1.0.0')}')
          ..info('  3. Deploy: ${cyan.wrap('airship deploy --version 1.0.0')}\n');

        return ExitCode.success.code;
      } catch (e) {
        progress.fail('Failed to create app');
        logger.err('Error: $e');
        return ExitCode.software.code;
      }
    } catch (e) {
      logger.err('Initialization failed: $e');
      return ExitCode.software.code;
    }
  }
}

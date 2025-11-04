import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import '../services/auth_service.dart';

/// Command to login to AirShip
class LoginCommand extends Command<int> {
  final Logger logger;
  final AuthService authService;

  LoginCommand({
    required this.logger,
    required this.authService,
  }) {
    argParser.addOption(
      'api-key',
      help: 'Your AirShip API key',
    );
  }

  @override
  String get name => 'login';

  @override
  String get description => 'Authenticate with AirShip using your API key';

  @override
  Future<int> run() async {
    try {
      // Check if already logged in
      if (await authService.isLoggedIn()) {
        final overwrite = logger.confirm('You are already logged in. Overwrite credentials?');

        if (!overwrite) {
          logger.info('Login cancelled');
          return ExitCode.success.code;
        }
      }

      // Get API key from argument or prompt
      String? apiKey = argResults?['api-key'] as String?;

      if (apiKey == null || apiKey.isEmpty) {
        logger.info('Get your API key from: ${lightCyan.wrap('https://dashboard.airship.dev/settings/api-keys')}');
        apiKey = logger.prompt('Enter your API key:');
      }

      if (apiKey.isEmpty) {
        logger.err('API key is required');
        return ExitCode.usage.code;
      }

      // Save API key
      await authService.saveApiKey(apiKey);

      logger.success('Successfully logged in to AirShip!');
      logger.info('You can now use ${cyan.wrap('airship init')} to set up your project.');

      return ExitCode.success.code;
    } catch (e) {
      logger.err('Login failed: $e');
      return ExitCode.software.code;
    }
  }
}

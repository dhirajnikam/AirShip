import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import '../services/auth_service.dart';

/// Command to logout from AirShip
class LogoutCommand extends Command<int> {
  final Logger logger;
  final AuthService authService;

  LogoutCommand({
    required this.logger,
    required this.authService,
  });

  @override
  String get name => 'logout';

  @override
  String get description => 'Remove stored AirShip credentials';

  @override
  Future<int> run() async {
    try {
      if (!await authService.isLoggedIn()) {
        logger.info('You are not logged in');
        return ExitCode.success.code;
      }

      final confirm = logger.confirm('Are you sure you want to logout?');

      if (!confirm) {
        logger.info('Logout cancelled');
        return ExitCode.success.code;
      }

      await authService.deleteCredentials();
      logger.success('Successfully logged out');

      return ExitCode.success.code;
    } catch (e) {
      logger.err('Logout failed: $e');
      return ExitCode.software.code;
    }
  }
}

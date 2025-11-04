import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:airship_cli/src/commands/login_command.dart';
import 'package:airship_cli/src/commands/logout_command.dart';
import 'package:airship_cli/src/commands/init_command.dart';
import 'package:airship_cli/src/commands/build_command.dart';
import 'package:airship_cli/src/services/auth_service.dart';

Future<void> main(List<String> arguments) async {
  final logger = Logger();
  final authService = AuthService();

  final runner = CommandRunner<int>(
    'airship',
    'AirShip CLI - Ship updates through the air 🚀',
  )
    ..addCommand(LoginCommand(logger: logger, authService: authService))
    ..addCommand(LogoutCommand(logger: logger, authService: authService))
    ..addCommand(InitCommand(logger: logger, authService: authService))
    ..addCommand(BuildCommand(logger: logger, authService: authService));

  try {
    final exitCode = await runner.run(arguments) ?? ExitCode.success.code;
    exit(exitCode);
  } on UsageException catch (e) {
    logger
      ..err(e.message)
      ..info('')
      ..info(e.usage);
    exit(ExitCode.usage.code);
  } catch (e) {
    logger.err('$e');
    exit(ExitCode.software.code);
  }
}

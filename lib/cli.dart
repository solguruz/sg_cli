import 'package:sg_cli/constants/constants.dart';
import 'package:sg_cli/data/global_vars.dart';
import 'package:sg_cli/models/sg_config.dart';
import 'package:sg_cli/utils/config_helper.dart';
import 'package:sg_cli/utils/console_logger.dart';
import 'package:sg_cli/versions/amber/amber.dart';
import 'package:sg_cli/versions/bronze/bronze.dart';
import 'package:sg_cli/versions/max/max.dart';

/// Entry point for the `sg` command. Reads `sg_cli.yaml` to work out which
/// architecture version the project uses (Max, Bronze, or Amber) and hands
/// the raw command-line [args] over to that version's command runner.
void runCLI(List<String> args) {
  arguments = args;
  SgConfig? config = getConfig();
  if (config == null) {
    final isInitCmd = args.length == 1 && args.first == 'init';
    final isHelpCmd = args.length == 1 && (args.first == 'help' || args.first == '--help' || args.first == '-help' || args.first == '-h' || args.first == 'h');

    if (isInitCmd || isHelpCmd || args.isEmpty) {
      config = SgConfig(version: kMax, routePaths: []);
    } else {
      ConsoleLogger.error('Invalid config file sg_cli.yaml');
      return;
    }
  } else if (args.isEmpty) {
    Max.runCommand();
    return;
  }
  sgConfig = config;

  final cliVersions = {
    kAmber: Amber.runCommand,
    kBronze: Bronze.runCommand,
    kMax: Max.runCommand,
  };

  final command = cliVersions[config.version];

  command?.call();
  if (command == null) ConsoleLogger.error('Invalid config file sg_cli.yaml');
}

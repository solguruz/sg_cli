import 'package:sg_cli/models/sg_config.dart';

/// The raw command-line arguments passed to `sg`, set once at startup and read by every command.
late List<String> arguments;

/// The parsed contents of the project's `sg_cli.yaml`, available to every command after startup.
late SgConfig sgConfig;

/// Custom boilerplate path passed via `--boilerplate-path`, used instead of the bundled boilerplate when set.
String? overrideBoilerplatePath;

/// When true, skips interactive confirmation prompts (set via `--yes`).
bool autoConfirm = false;

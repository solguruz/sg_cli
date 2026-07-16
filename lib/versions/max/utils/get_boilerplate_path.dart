part of '../max.dart';

/// Get the path to boilerplate templates.
/// Uses package_config.json for reliable, cross-platform resolution.
/// Works for direct execution, local activation, and global activation
/// (both pub.dev hosted and git) on macOS, Linux, and Windows.
String _getBoilerplatePath() {
  if (overrideBoilerplatePath != null) {
    final dir = Directory(overrideBoilerplatePath!);
    if (dir.existsSync()) return overrideBoilerplatePath!;
    throw Exception('Boilerplate path not found: $overrideBoilerplatePath');
  }

  // Resolve via package_config.json (works for all activation modes)
  final packageRoot = _resolvePackageRoot();
  if (packageRoot != null) {
    final normalized = packageRoot.endsWith(Platform.pathSeparator)
        ? packageRoot.substring(0, packageRoot.length - 1)
        : packageRoot;
    final templatePath = '$normalized${Platform.pathSeparator}boilerplate';
    if (Directory(templatePath).existsSync()) {
      return templatePath;
    }
  }

  // Fallback: direct execution (dart bin/sg.dart)
  final scriptPath = Platform.script.toFilePath();
  final projectRoot = Directory(scriptPath).parent.parent.path;
  final fallbackPath = '$projectRoot${Platform.pathSeparator}boilerplate';
  if (Directory(fallbackPath).existsSync()) {
    return fallbackPath;
  }

  throw Exception(
    'Cannot find boilerplate templates.\n'
    'Please ensure sg_cli is installed correctly via:\n'
    '  dart pub global activate sg_cli',
  );
}

/// Walks up from Platform.script to find .dart_tool/package_config.json,
/// then reads the rootUri for the sg_cli package entry.
/// This is the canonical way Dart resolves package source locations,
/// and works identically on macOS, Linux, and Windows.
String? _resolvePackageRoot() {
  try {
    final scriptPath = Platform.script.toFilePath();
    var current = Directory(scriptPath).parent;
    final sep = Platform.pathSeparator;

    for (var i = 0; i < 10; i++) {
      final configFile = File('${current.path}$sep.dart_tool${sep}package_config.json');
      if (configFile.existsSync()) {
        final config = jsonDecode(configFile.readAsStringSync());
        final packages = config['packages'] as List<dynamic>;

        for (final pkg in packages) {
          if (pkg['name'] == 'sg_cli') {
            final rootUri = pkg['rootUri'] as String;

            if (rootUri.startsWith('file://')) {
              return Uri.parse(rootUri).toFilePath();
            } else {
              final configDir = configFile.parent;
              final resolved = Uri.directory(configDir.path).resolve(rootUri);
              return resolved.toFilePath();
            }
          }
        }
      }

      final parent = current.parent;
      if (parent.path == current.path) break;
      current = parent;
    }
  } catch (_) {}
  return null;
}

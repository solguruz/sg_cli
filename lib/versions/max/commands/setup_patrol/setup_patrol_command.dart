part of '../../max.dart';

void _setupPatrol() {
  ConsoleLogger.blank();
  ConsoleLogger.raw('🧪 Setting up Patrol integration testing...');
  ConsoleLogger.blank();

  if (!_validateMaxConfig()) return;

  try {
    _moduleName = getModuleName();

    // Step 1: Copy patrol_test/
    _copyPatrolTests();

    // Step 2: Add patrol to pubspec.yaml
    _addPatrolToPubspec();

    // Step 3: Run flutter pub get
    _runPubGet();

    // Step 4: Android and iOS native setup
    _setupPatrolNative();

    ConsoleLogger.blank();
    ConsoleLogger.divider(title: '                Patrol Setup Complete!                                    ');
    ConsoleLogger.blank();
    ConsoleLogger.info('Next steps:');
    ConsoleLogger.list([
      'Install the Patrol CLI: flutter pub global activate patrol_cli',
      'Check your environment: patrol doctor',
      'Run tests: patrol test',
      'Docs: docs/testing.md',
    ]);
    ConsoleLogger.blank();
  } catch (e) {
    ConsoleLogger.error('Patrol setup failed: $e');
  }
}

void _copyPatrolTests() {
  final source = Directory('${Directory(_getBoilerplatePath()).parent.path}/boilerplate_addons/patrol/patrol_test');
  if (!source.existsSync()) throw Exception('Patrol templates not found at: ${source.path}');

  _copyDirectory(source, Directory('patrol_test'));
  for (final file in Directory('patrol_test').listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    file.writeAsStringSync(file.readAsStringSync().replaceAll('package:max_arch', 'package:$_moduleName'));
  }
  ConsoleLogger.success('Copied patrol_test/');
}

void _addPatrolToPubspec() {
  final pubspecFile = File('pubspec.yaml');
  var content = pubspecFile.readAsStringSync();

  if (!content.contains('\n  patrol:')) {
    content = content.replaceFirst('dev_dependencies:\n', 'dev_dependencies:\n  patrol: ^4.12.0\n');
  }
  if (!content.contains('\npatrol:')) {
    content =
        '${content.trimRight()}\n\npatrol:\n  app_name: ${_getAppLabel()}\n  test_directory: patrol_test\n  android:\n    package_name: ${_getBasePackageId()}\n  ios:\n    bundle_id: ${_getIosBundleId()}\n';
  }

  pubspecFile.writeAsStringSync(content);
  ConsoleLogger.success('Added patrol to pubspec.yaml');
}

part of '../max.dart';

void _setupPatrolNative() {
  ConsoleLogger.info('Setting up Patrol native configuration...');
  print('');

  final android = _setupPatrolAndroid();
  print('');

  final ios = _setupPatrolIOS();

  print('');
  ConsoleLogger.success('Patrol native configuration completed');
  ConsoleLogger.info('Android: ${android ? 'MainActivityTest.java + build.gradle configured' : 'skipped'}');
  ConsoleLogger.info(
    'iOS: ${switch (ios) {
      _IosPatrolResult.configured => 'RunnerUITests target, schemes and Podfile configured',
      _IosPatrolResult.manual => 'RunnerUITests.m created — finish the Xcode steps printed above',
      _IosPatrolResult.skipped => 'skipped',
    }}',
  );
}

enum _IosPatrolResult { configured, manual, skipped }

bool _setupPatrolAndroid() {
  try {
    // Check if Android directory exists
    final androidDir = Directory('android');
    if (!androidDir.existsSync()) {
      print('${ConsoleSymbols.warning}  Android directory not found, skipping Android Patrol setup');
      print('${ConsoleSymbols.info}  Run this command after adding Android support to your project');
      return false;
    }

    print('${ConsoleSymbols.loading}  Setting up Android Patrol configuration...');

    final packageId = _getBasePackageId();
    print('${ConsoleSymbols.info}  Package ID: $packageId');

    final packagePath = packageId.replaceAll('.', '/');

    // Create androidTest directory structure
    final testDir = Directory('android/app/src/androidTest/java/$packagePath');
    if (!testDir.existsSync()) {
      print('${ConsoleSymbols.info}  Creating directory: android/app/src/androidTest/java/$packagePath');
      testDir.createSync(recursive: true);
    }

    // Create MainActivityTest.java
    final testFile = File('android/app/src/androidTest/java/$packagePath/MainActivityTest.java');
    testFile.writeAsStringSync(_patrolAndroidTestTemplate(packageId));

    print('${ConsoleSymbols.success}  Created: android/app/src/androidTest/java/$packagePath/MainActivityTest.java');

    // Update build.gradle for Patrol
    _updateAndroidBuildGradleForPatrol();
    return true;
  } catch (e) {
    print('${ConsoleSymbols.error}  Failed to setup Android Patrol config: $e');
    print('${ConsoleSymbols.info}  You can manually create MainActivityTest.java later');
    if (e.toString().contains('build.gradle')) {
      print('${ConsoleSymbols.info}  Make sure your android/app/build.gradle file exists and has applicationId configured');
    }
    return false;
  }
}

_IosPatrolResult _setupPatrolIOS() {
  try {
    if (!Directory('ios').existsSync()) {
      print('${ConsoleSymbols.warning}  iOS directory not found, skipping iOS Patrol setup');
      print('${ConsoleSymbols.info}  Run this command again after adding iOS support to your project');
      return _IosPatrolResult.skipped;
    }

    print('${ConsoleSymbols.loading}  Setting up iOS Patrol configuration...');

    // 1. RunnerUITests.m
    Directory('ios/RunnerUITests').createSync(recursive: true);
    File('ios/RunnerUITests/RunnerUITests.m').writeAsStringSync(_patrolIOSTestTemplate());
    print('${ConsoleSymbols.success}  Created: ios/RunnerUITests/RunnerUITests.m');

    // 2. Podfile + Generated.xcconfig
    if (!File('ios/Podfile').existsSync() || !File('ios/Flutter/Generated.xcconfig').existsSync()) {
      _runFlutterIosConfigOnly();
    }

    // 3. RunnerUITests target, build phases, schemes
    final targetReady = _runPatrolXcodeprojScript();

    // 4. Podfile + pod install
    if (File('ios/Podfile').existsSync()) {
      _updateIOSPodfileForPatrol();
      final podsOk = _runPodInstall();
      if (targetReady && podsOk) _runPatrolXcodeprojScript(quiet: true);
    } else {
      print('${ConsoleSymbols.info}  No Podfile (Swift Package Manager project) — skipping CocoaPods step');
    }

    if (!targetReady) {
      _printIOSManualSteps();
      return _IosPatrolResult.manual;
    }
    print('${ConsoleSymbols.info}  Physical iOS devices also need signing for RunnerUITests: https://patrol.leancode.co/documentation/physical-ios-devices-setup');
    return _IosPatrolResult.configured;
  } catch (e) {
    print('${ConsoleSymbols.error}  Failed to setup iOS Patrol config: $e');
    _printIOSManualSteps();
    return _IosPatrolResult.manual;
  }
}

void _runFlutterIosConfigOnly() {
  print('${ConsoleSymbols.loading}  Running flutter build ios --config-only...');
  try {
    final result = Process.runSync('flutter', ['build', 'ios', '--config-only', '--no-codesign'], runInShell: Platform.isWindows);
    if (result.exitCode == 0) {
      print('${ConsoleSymbols.success}  iOS build configuration generated');
    } else {
      print('${ConsoleSymbols.warning}  flutter build ios --config-only failed (exit ${result.exitCode})');
    }
  } catch (e) {
    print('${ConsoleSymbols.warning}  Could not run flutter build ios --config-only: $e');
  }
}

bool _runPatrolXcodeprojScript({bool quiet = false}) {
  try {
    final probe = Process.runSync('ruby', ['-e', 'require "xcodeproj"']);
    if (probe.exitCode != 0) {
      print('${ConsoleSymbols.warning}  Ruby gem "xcodeproj" not found (it ships with CocoaPods: sudo gem install cocoapods)');
      return false;
    }
  } catch (_) {
    print('${ConsoleSymbols.warning}  Ruby not found — cannot create the RunnerUITests target automatically');
    return false;
  }

  final tempDir = Directory.systemTemp.createTempSync('sg_patrol_');
  try {
    final script = File('${tempDir.path}/setup_runner_ui_tests.rb')..writeAsStringSync(_patrolXcodeprojScriptTemplate());
    final result = Process.runSync('ruby', [script.path, 'ios', _getIosBundleId()]);
    if (result.exitCode != 0) {
      print('${ConsoleSymbols.error}  Failed to configure RunnerUITests target:');
      print('     ${result.stderr.toString().trim().split('\n').where((l) => !l.startsWith('Ignoring ')).join('\n     ')}');
      return false;
    }
    if (!quiet) {
      for (final line in result.stdout.toString().trim().split('\n')) {
        if (line.trim().isNotEmpty) print('${ConsoleSymbols.success}  $line');
      }
    }
    return true;
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

bool _runPodInstall() {
  final env = {'LANG': 'en_US.UTF-8', 'LC_ALL': 'en_US.UTF-8'};
  for (final args in [
    ['install'],
    ['install', '--repo-update'],
  ]) {
    try {
      print('${ConsoleSymbols.loading}  Running pod ${args.join(' ')}...');
      final result = Process.runSync('pod', args, workingDirectory: 'ios', environment: env);
      if (result.exitCode == 0) {
        print('${ConsoleSymbols.success}  Pod install completed');
        return true;
      }
      print('${ConsoleSymbols.warning}  pod ${args.join(' ')} failed (exit code: ${result.exitCode})');
    } catch (e) {
      print('${ConsoleSymbols.warning}  Could not run pod install: $e');
      break;
    }
  }
  print('${ConsoleSymbols.info}  Run "cd ios && pod install --repo-update" manually');
  return false;
}

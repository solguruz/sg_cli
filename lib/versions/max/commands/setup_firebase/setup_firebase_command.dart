part of '../../max.dart';

/// Automated Firebase setup using FlutterFire CLI
/// This command guides users through Firebase setup with real configs
Future<void> setupFirebaseAuto() async {
  try {
    print('');
    print('╔════════════════════════════════════════════════════════════════════════════════╗');
    print('║            🔥 Automated Firebase Setup with FlutterFire CLI 🔥                 ║');
    print('╚════════════════════════════════════════════════════════════════════════════════╝');
    print('');

    // Get package name and project name
    final androidPackageName = _getBasePackageId();
    final iosBundleId = _getIosBundleId();
    final projectName = getModuleName();
    print('${ConsoleSymbols.id}Android Package: $androidPackageName');
    if (iosBundleId != androidPackageName) {
      print('${ConsoleSymbols.id}iOS Bundle ID:   $iosBundleId');
    }
    print('');
    print('');

    // Step 1: Pre-flight checks
    if (!_checkPrerequisites()) {
      return;
    }

    // Step 2: Check if flavors exist
    final hasFlavors = _checkFlavorsExist();

    if (hasFlavors) {
      print('${ConsoleSymbols.checkmark}Detected flavor-based project');
      print('  Setting up Firebase for flavors: dev, stage, prod');
      print('');
      await _setupFirebaseAutoFlavored(androidPackageName, iosBundleId, projectName);
    } else {
      print('${ConsoleSymbols.info}No flavors detected - setting up single Firebase configuration');
      print('');
      await _setupFirebaseAutoSingle(androidPackageName, iosBundleId, projectName);
    }
  } catch (e) {
    print('${ConsoleSymbols.error}Error during Firebase setup: $e');
  }
}

/// Check if FlutterFire CLI is installed and user is logged in
bool _checkPrerequisites() {
  print('${ConsoleSymbols.search}Checking prerequisites...');
  print('');

  // Check if FlutterFire CLI is installed
  if (!_isFlutterFireInstalled()) {
    print('${ConsoleSymbols.error}FlutterFire CLI is not installed!');
    print('');
    print('${ConsoleSymbols.package}Install it by running:');
    print('   dart pub global activate flutterfire_cli');
    print('');
    print('After installation, run this command again.');
    return false;
  }

  // Check if Firebase CLI is installed (optional but recommended)
  if (!_isFirebaseCliInstalled()) {
    print('${ConsoleSymbols.warning}Firebase CLI not found (optional)');
  }

  print('');
  return true;
}

/// Check if FlutterFire CLI is installed
bool _isFlutterFireInstalled() {
  try {
    final result = Process.runSync('flutterfire', ['--version'], runInShell: true);
    return result.exitCode == 0;
  } catch (e) {
    return false;
  }
}

/// Check if Firebase CLI is installed
bool _isFirebaseCliInstalled() {
  try {
    final result = Process.runSync('firebase', ['--version'], runInShell: true);
    return result.exitCode == 0;
  } catch (e) {
    return false;
  }
}

/// Setup Firebase for flavored projects using FlutterFire CLI
Future<void> _setupFirebaseAutoFlavored(String androidPackageName, String iosBundleId, String projectName) async {
  print('${ConsoleSymbols.clipboard}Setting up Firebase for flavored project...');
  print('');

  // Step 1: List Firebase projects and let user select ONE
  print('${ConsoleSymbols.search}Fetching your Firebase projects...');
  final selectedProject = await _selectFirebaseProject();

  if (selectedProject == null) {
    print('${ConsoleSymbols.error}Could not select Firebase project');
    return;
  }

  print('${ConsoleSymbols.success}Selected project: ${selectedProject['displayName']}');
  print('');

  // Step 2: Get list of apps in the selected project
  print('${ConsoleSymbols.search}Checking apps in project...');
  final apps = await _getFirebaseApps(selectedProject['projectId']);

  if (apps == null) {
    print('${ConsoleSymbols.error}Could not fetch apps from project');
    return;
  }

  print('${ConsoleSymbols.success}Found ${apps.length} app(s) in project');
  print('');

  // Step 3: Check which flavor apps exist (Android and iOS may have different package names)
  final flavors = [
    {'name': 'dev', 'androidPackage': '$androidPackageName.dev', 'iosBundleId': '$iosBundleId.dev'},
    {'name': 'stage', 'androidPackage': '$androidPackageName.stage', 'iosBundleId': '$iosBundleId.stage'},
    {'name': 'prod', 'androidPackage': androidPackageName, 'iosBundleId': iosBundleId},
  ];

  final missingApps = <String>[];
  final existingApps = <Map<String, String>>[];

  for (final flavor in flavors) {
    final flavorName = flavor['name']!;
    final flavorAndroidPackage = flavor['androidPackage']!;
    final flavorIosBundleId = flavor['iosBundleId']!;

    // Check if Android app exists
    final androidExists = apps.any((app) {
      final appPackage = app['namespace'] ?? app['packageName'] ?? '';
      final platform = app['platform'] ?? '';
      return platform == 'ANDROID' && appPackage == flavorAndroidPackage;
    });

    // Check if iOS app exists
    final iosExists = apps.any((app) {
      final appPackage = app['namespace'] ?? app['bundleId'] ?? '';
      final platform = app['platform'] ?? '';
      return platform == 'IOS' && appPackage == flavorIosBundleId;
    });

    final missing = <String>[];
    if (!androidExists) missing.add('Android ($flavorAndroidPackage)');
    if (!iosExists) missing.add('iOS ($flavorIosBundleId)');

    if (missing.isEmpty) {
      existingApps.add(flavor);
      print('${ConsoleSymbols.checkmark}$flavorName: Found Android ($flavorAndroidPackage) & iOS ($flavorIosBundleId)');
    } else if (androidExists || iosExists) {
      // At least one platform exists, can still proceed
      existingApps.add(flavor);
      print('${ConsoleSymbols.warning}$flavorName: Missing ${missing.join(' & ')}');
    } else {
      missingApps.addAll(missing.map((m) => '$flavorName: $m'));
      print('${ConsoleSymbols.cross}$flavorName: Missing Android ($flavorAndroidPackage) & iOS ($flavorIosBundleId)');
    }
  }

  print('');

  // If apps are missing, inform user
  if (missingApps.isNotEmpty) {
    print('${ConsoleSymbols.warning}Missing apps in Firebase project:');
    for (final missing in missingApps) {
      print('   • $missing');
    }
    print('');
    print('${ConsoleSymbols.note}Please add these apps in Firebase Console:');
    print('   https://console.firebase.google.com/project/${selectedProject['projectId']}/settings/general');
    print('');

    if (existingApps.isEmpty) {
      print('${ConsoleSymbols.error}No matching apps found. Setup cannot continue.');
      return;
    }

    print('${ConsoleSymbols.bulb}Continuing with available apps only...');
    print('');
  }

  // Step 4: Add firebase_core dependency
  print('${ConsoleSymbols.package}Adding firebase_core dependency...');
  _addDependencyToPubspec('firebase_core', '^4.1.1');
  _runPubGet();
  print('');

  // Step 5: Generate configs for existing apps
  for (final flavor in existingApps) {
    final flavorName = flavor['name']!;
    final flavorAndroidPackage = flavor['androidPackage']!;
    final flavorIosBundleId = flavor['iosBundleId']!;

    print('═══════════════════════════════════════════════════════════════');
    print('${ConsoleSymbols.wrench}Configuring Firebase for ${flavorName.toUpperCase()} flavor');
    print('═══════════════════════════════════════════════════════════════');
    print('');

    if (!await _runFlutterFireConfigureWithProject(
      selectedProject['projectId'],
      flavorName,
      flavorAndroidPackage,
      flavorIosBundleId,
    )) {
      print('${ConsoleSymbols.warning}Failed to configure Firebase for $flavorName');
    }

    print('');
  }

  // Step 6: Inject Firebase initialization code
  print('${ConsoleSymbols.note}Modifying _app_initializer.dart...');
  _injectFirebaseInitialization(projectName, true);

  // Show success message
  _showSuccessMessage(true, androidPackageName);
}

/// Select Firebase project from list
Future<Map<String, dynamic>?> _selectFirebaseProject() async {
  try {
    // Get list of projects
    final result = Process.runSync(
      'firebase',
      ['projects:list', '--json'],
      runInShell: true,
    );

    if (result.exitCode != 0) {
      print('${ConsoleSymbols.error}Failed to list Firebase projects');
      print('');

      // Check stderr for error details
      final stderr = result.stderr.toString();
      if (stderr.contains('not logged in') || stderr.contains('login') || stderr.contains('authenticate')) {
        print('${ConsoleSymbols.bulb}You need to login to Firebase first:');
        print('   firebase login');
      } else if (stderr.isNotEmpty) {
        print('Error: $stderr');
      }

      return null;
    }

    // Parse JSON response
    final rawOutput = result.stdout.toString();
    final decoded = jsonDecode(rawOutput) as Map<String, dynamic>;

    // Firebase CLI wraps response in {status: "success", result: [...]}
    if (decoded['status'] != 'success') {
      print('${ConsoleSymbols.error}Firebase CLI returned error status');
      final error = decoded['error'] ?? decoded['message'] ?? 'Unknown error';
      print('Error: $error');
      print('');

      // Check for common error types
      final errorStr = error.toString().toLowerCase();
      if (errorStr.contains('not logged in') || errorStr.contains('login') || errorStr.contains('authenticate')) {
        print('${ConsoleSymbols.bulb}You need to login to Firebase first:');
        print('   firebase login');
      }

      return null;
    }

    // Extract projects from result
    final projects = decoded['result'] as List?;

    if (projects == null || projects.isEmpty) {
      print('${ConsoleSymbols.error}No Firebase projects found');
      print('');
      print('${ConsoleSymbols.bulb}Create a project at:');
      print('   https://console.firebase.google.com');
      return null;
    }

    // Show projects to user
    print('');
    print('Available Firebase projects:');
    for (int i = 0; i < projects.length; i++) {
      final project = projects[i];
      print('  ${i + 1}. ${project['displayName']} (${project['projectId']})');
    }
    print('');
    print('${ConsoleSymbols.question}Select a project (1-${projects.length}):');

    final input = stdin.readLineSync();
    final selection = int.tryParse(input ?? '');

    if (selection == null || selection < 1 || selection > projects.length) {
      print('${ConsoleSymbols.error}Invalid selection');
      return null;
    }

    return projects[selection - 1] as Map<String, dynamic>;
  } catch (e) {
    print('${ConsoleSymbols.error}Error listing projects: $e');
    print('');
    print('${ConsoleSymbols.bulb}Make sure Firebase CLI is installed and you are logged in:');
    print('   npm install -g firebase-tools');
    print('   firebase login');
    return null;
  }
}

/// Get list of apps in a Firebase project
Future<List<Map<String, dynamic>>?> _getFirebaseApps(String projectId) async {
  try {
    final result = Process.runSync(
      'firebase',
      ['apps:list', '--project=$projectId', '--json'],
      runInShell: true,
    );

    if (result.exitCode != 0) {
      print('${ConsoleSymbols.warning}Failed to list apps in project');
      return null;
    }

    final data = jsonDecode(result.stdout.toString());

    // Firebase CLI wraps response in {status: "success", result: [...]}
    // Each app has: platform (ANDROID/IOS), namespace (package/bundle id)
    final apps = <Map<String, dynamic>>[];

    if (data['result'] != null && data['result'] is List) {
      apps.addAll((data['result'] as List).cast<Map<String, dynamic>>());
    }

    return apps;
  } catch (e) {
    print('${ConsoleSymbols.warning}Error getting apps: $e');
    return null;
  }
}

/// Check if iOS has flavor-specific build configurations (e.g., "Debug dev")
bool _hasIosFlavorBuildConfig(String flavor) {
  final pbxprojFile = File('ios/Runner.xcodeproj/project.pbxproj');
  if (!pbxprojFile.existsSync()) return false;
  final content = pbxprojFile.readAsStringSync();
  return content.contains('Debug $flavor') || content.contains('Debug-$flavor');
}

/// Run FlutterFire configure for all build configurations of a flavor.
/// Runs 3 times per flavor (Debug/Release/Profile) to register all
/// iOS build configurations in firebase.json.
Future<bool> _runFlutterFireConfigureWithProject(
  String projectId,
  String flavor,
  String androidPackageName,
  String iosBundleId,
) async {
  final hasFlavorBuildConfig = _hasIosFlavorBuildConfig(flavor);

  // iOS build config types to register
  final iosBuildConfigTypes = hasFlavorBuildConfig ? ['Debug', 'Release', 'Profile'] : ['Debug'];

  var allSucceeded = true;

  for (final buildConfigType in iosBuildConfigTypes) {
    final iosBuildConfig = hasFlavorBuildConfig ? '$buildConfigType $flavor' : buildConfigType;

    final args = [
      'configure',
      '--project=$projectId',
      '--out=lib/firebase_options_$flavor.dart',
      '--ios-bundle-id=$iosBundleId',
      '--ios-build-config=$iosBuildConfig',
      '--ios-out=ios/config/$flavor/GoogleService-Info.plist',
      '--android-package-name=$androidPackageName',
      '--android-out=android/app/src/$flavor/google-services.json',
      '--yes', // Auto-confirm
    ];

    print('${ConsoleSymbols.loading}Running: flutterfire ${args.join(' ')}');
    print('');

    try {
      final process = await Process.start(
        'flutterfire',
        args,
        mode: ProcessStartMode.inheritStdio,
      );

      final exitCode = await process.exitCode;

      if (exitCode == 0) {
        print('${ConsoleSymbols.success}Firebase configured for $iosBuildConfig');
      } else {
        print('${ConsoleSymbols.error}Configuration failed for $iosBuildConfig');
        allSucceeded = false;
      }
    } catch (e) {
      print('${ConsoleSymbols.error}Error: $e');
      allSucceeded = false;
    }

    print('');
  }

  if (allSucceeded) {
    print('${ConsoleSymbols.success}Firebase configured successfully for $flavor (all build configurations)');
  }

  return allSucceeded;
}

/// Setup Firebase for non-flavored projects using FlutterFire CLI
Future<void> _setupFirebaseAutoSingle(String androidPackageName, String iosBundleId, String projectName) async {
  print('${ConsoleSymbols.clipboard}Prerequisites:');
  print('   You need to have created a Firebase project in Firebase Console with:');
  print('${ConsoleSymbols.checkmark}Android app with package name: $androidPackageName');
  print('${ConsoleSymbols.checkmark}iOS app with bundle ID: $iosBundleId');
  print('');

  // Ask user if they've completed the prerequisites
  print('${ConsoleSymbols.question}Have you created this Firebase project? (y/n)');
  final answer = stdin.readLineSync();

  if (answer?.toLowerCase() != 'y') {
    print('');
    print('${ConsoleSymbols.note}Please complete these steps:');
    print('   1. Go to: https://console.firebase.google.com');
    print('   2. Create a Firebase project (or use existing one)');
    print('   3. Add Android and iOS apps with the package name above');
    print('   4. Run this command again: sg setup_firebase');
    print('');
    return;
  }

  print('');
  print('${ConsoleSymbols.rocket}Great! Let\'s configure Firebase...');
  print('');

  // Add firebase_core dependency
  print('${ConsoleSymbols.package}Adding firebase_core dependency...');
  _addDependencyToPubspec('firebase_core', '^4.1.1');
  _runPubGet();
  print('');

  // Run FlutterFire configure
  print('${ConsoleSymbols.wrench}Running FlutterFire CLI...');
  print('');

  if (!await _runFlutterFireConfigure('', androidPackageName)) {
    print('${ConsoleSymbols.warning}Failed to configure Firebase');
    print('   Please configure manually using:');
    print('   flutterfire configure');
    return;
  }

  // Inject Firebase initialization code
  print('');
  print('${ConsoleSymbols.note}Modifying _app_initializer.dart...');
  _injectFirebaseInitialization(projectName, false);

  // Show success message
  _showSuccessMessage(false, androidPackageName);
}

/// Run FlutterFire configure command
Future<bool> _runFlutterFireConfigure(String flavor, String packageName) async {
  try {
    final args = <String>['configure'];

    // Add output file parameter for flavored projects
    if (flavor.isNotEmpty) {
      args.addAll([
        '--out=lib/firebase_options_$flavor.dart',
        '--ios-bundle-id=$packageName',
        '--android-package-name=$packageName',
      ]);
    }

    print('${ConsoleSymbols.loading}Running: flutterfire ${args.join(' ')}');
    print('');

    // Run FlutterFire configure interactively
    // Use inheritStdio mode to allow full user interaction
    final process = await Process.start(
      'flutterfire',
      args,
      mode: ProcessStartMode.inheritStdio,
    );

    final exitCode = await process.exitCode;

    print('');

    if (exitCode == 0) {
      print('${ConsoleSymbols.success}Firebase configured successfully${flavor.isNotEmpty ? ' for $flavor' : ''}');
      return true;
    } else {
      print('${ConsoleSymbols.error}FlutterFire configure failed (Exit code: $exitCode)');
      print('');
      print('${ConsoleSymbols.bulb}Common issues:');
      print('   • Not logged in: Run "firebase login"');
      print('   • No projects: Create one at https://console.firebase.google.com');
      print('   • No apps in project: Add Android/iOS apps with correct package names');
      return false;
    }
  } catch (e) {
    print('');
    print('${ConsoleSymbols.error}Error running FlutterFire CLI: $e');
    print('');
    print('${ConsoleSymbols.bulb}Make sure FlutterFire CLI is installed:');
    print('   dart pub global activate flutterfire_cli');
    return false;
  }
}

/// Show success message
void _showSuccessMessage(bool hasFlavors, String packageName) {
  print('');
  print('╔════════════════════════════════════════════════════════════════════════════════╗');
  print('║           ${ConsoleSymbols.success}Automated Firebase Setup Complete!                            ║');
  print('╚════════════════════════════════════════════════════════════════════════════════╝');
  print('');
  print('${ConsoleSymbols.success}What we did for you:');
  print('   • Added firebase_core: ^4.1.1 to pubspec.yaml');
  print('   • Installed dependencies automatically');

  if (hasFlavors) {
    print('   • Generated firebase_options_dev.dart with REAL config');
    print('   • Generated firebase_options_stage.dart with REAL config');
    print('   • Generated firebase_options_prod.dart with REAL config');
  } else {
    print('   • Generated firebase_options.dart with REAL config');
  }

  print('   • Added Firebase initialization code to _app_initializer.dart');
  print('   • Added all necessary imports automatically');
  print('');
  print('${ConsoleSymbols.rocket}Your app is ready to use Firebase!');
  print('');

  if (hasFlavors) {
    print('${ConsoleSymbols.bulb}Test your setup with different flavors:');
    print('   • flutter run --flavor dev');
    print('   • flutter run --flavor stage');
    print('   • flutter run --flavor prod');
  } else {
    print('${ConsoleSymbols.bulb}Test your setup:');
    print('   • flutter run');
  }

  print('');
  print('${ConsoleSymbols.books}Learn more:');
  print('   • Firebase Docs: https://firebase.google.com/docs/flutter/setup');
  print('   • FlutterFire CLI: https://firebase.flutter.dev/docs/cli');
  print('');
}

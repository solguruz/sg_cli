part of '../max.dart';

/// Prints step-by-step Xcode instructions for setting up iOS build configurations
/// for flavors (dev, stage, prod). This is safer than modifying project.pbxproj
/// programmatically since the pbxproj format is fragile and may change across Xcode versions.
void _setupIosBuildConfigurations(String iosBundleId, String appLabel) {
  final pbxprojFile = File('ios/Runner.xcodeproj/project.pbxproj');
  if (!pbxprojFile.existsSync()) {
    ConsoleLogger.warning('iOS project not found, skipping iOS build configuration instructions');
    return;
  }

  final content = pbxprojFile.readAsStringSync();

  // Check if flavor build configs already exist
  if (content.contains('Debug dev') || content.contains('Debug-dev')) {
    ConsoleLogger.warning('iOS flavor build configurations already exist, skipping');
    return;
  }

  final devBundleId = '$iosBundleId.dev';
  final stageBundleId = '$iosBundleId.stage';
  final prodBundleId = iosBundleId;

  final devDisplayName = 'Dev $appLabel';
  final stageDisplayName = 'Stage $appLabel';
  final prodDisplayName = appLabel;

  ConsoleLogger.blank();
  print('╔════════════════════════════════════════════════════════════════════════════════╗');
  print('║          📱 iOS Build Configuration Setup (Manual Steps Required)              ║');
  print('╚════════════════════════════════════════════════════════════════════════════════╝');
  ConsoleLogger.blank();
  print('${ConsoleSymbols.warning}The iOS project.pbxproj file has a fragile format that can break if');
  print('   modified programmatically. Please follow these steps in Xcode to set up');
  print('   flavor build configurations safely.');
  ConsoleLogger.blank();

  // Step 1: Open Xcode
  print('${ConsoleSymbols.wrench}STEP 1: Open your iOS project in Xcode');
  print('   Run: open ios/Runner.xcworkspace');
  print('   (or open ios/Runner.xcodeproj if no Pods)');
  ConsoleLogger.blank();

  // Step 2: Create build configurations
  print('${ConsoleSymbols.wrench}STEP 2: Create 9 build configurations');
  print('   1. Click on "Runner" in the project navigator (left sidebar)');
  print('   2. Select the "Runner" PROJECT (not target) in the center panel');
  print('   3. Go to the "Info" tab');
  print('   4. Under "Configurations", click the "+" button');
  print('   5. Create these 9 configurations by duplicating:');
  ConsoleLogger.blank();
  print('   ┌──────────────────┬──────────────────────┬────────────────────┐');
  print('   │ New Name         │ Duplicate From        │ Type               │');
  print('   ├──────────────────┼──────────────────────┼────────────────────┤');
  print('   │ Debug dev        │ Duplicate "Debug"     │ Debug              │');
  print('   │ Debug stage      │ Duplicate "Debug"     │ Debug              │');
  print('   │ Debug prod       │ Duplicate "Debug"     │ Debug              │');
  print('   │ Release dev      │ Duplicate "Release"   │ Release            │');
  print('   │ Release stage    │ Duplicate "Release"   │ Release            │');
  print('   │ Release prod     │ Duplicate "Release"   │ Release            │');
  print('   │ Profile dev      │ Duplicate "Profile"   │ Profile            │');
  print('   │ Profile stage    │ Duplicate "Profile"   │ Profile            │');
  print('   │ Profile prod     │ Duplicate "Profile"   │ Profile            │');
  print('   └──────────────────┴──────────────────────┴────────────────────┘');
  ConsoleLogger.blank();

  // Step 3: Set Bundle IDs
  print('${ConsoleSymbols.wrench}STEP 3: Set Bundle Identifier per flavor');
  print('   1. Select the "Runner" TARGET (not project)');
  print('   2. Go to "Build Settings" tab');
  print('   3. Search for "Product Bundle Identifier"');
  print('   4. Expand it and set per configuration:');
  ConsoleLogger.blank();
  print('   ┌──────────────────┬──────────────────────────────────────────┐');
  print('   │ Configuration    │ Bundle Identifier                        │');
  print('   ├──────────────────┼──────────────────────────────────────────┤');
  print('   │ Debug dev        │ $devBundleId');
  print('   │ Release dev      │ $devBundleId');
  print('   │ Profile dev      │ $devBundleId');
  print('   │ Debug stage      │ $stageBundleId');
  print('   │ Release stage    │ $stageBundleId');
  print('   │ Profile stage    │ $stageBundleId');
  print('   │ Debug prod       │ $prodBundleId');
  print('   │ Release prod     │ $prodBundleId');
  print('   │ Profile prod     │ $prodBundleId');
  print('   └──────────────────┴──────────────────────────────────────────┘');
  ConsoleLogger.blank();

  // Step 4: Set Display Names
  print('${ConsoleSymbols.wrench}STEP 4: Set Product Name & App Display Name per flavor');
  print('   1. In "Build Settings", search for "Product Name"');
  print('   2. Expand and set per configuration:');
  ConsoleLogger.blank();
  print('   ┌──────────────────┬──────────────────────────────────────────┐');
  print('   │ Configuration    │ Product Name / App Display Name          │');
  print('   ├──────────────────┼──────────────────────────────────────────┤');
  print('   │ *dev configs     │ $devDisplayName');
  print('   │ *stage configs   │ $stageDisplayName');
  print('   │ *prod configs    │ $prodDisplayName');
  print('   └──────────────────┴──────────────────────────────────────────┘');
  ConsoleLogger.blank();
  print('   ${ConsoleSymbols.bulb}Tip: To add APP_DISPLAY_NAME as a custom build setting:');
  print('      Click "+" → "Add User-Defined Setting" → name it APP_DISPLAY_NAME');
  print('      Then set the values per configuration as shown above.');
  ConsoleLogger.blank();

  // Step 5: Create Xcode schemes
  print('${ConsoleSymbols.wrench}STEP 5: Create Xcode schemes');
  _createXcodeSchemes(['dev', 'stage', 'prod']);
  ConsoleLogger.blank();

  // Step 6: Verify
  print('${ConsoleSymbols.wrench}STEP 6: Verify your setup');
  print('   Run these commands to test each flavor:');
  print('   • flutter run --flavor dev');
  print('   • flutter run --flavor stage');
  print('   • flutter run --flavor prod');
  ConsoleLogger.blank();
  print('${ConsoleSymbols.bulb}After completing these steps, run: sg setup_firebase');
  ConsoleLogger.blank();
}

/// Create Xcode schemes for each flavor
void _createXcodeSchemes(List<String> flavors) {
  ConsoleLogger.info('Creating Xcode schemes for flavors...');

  final schemesDir = Directory('ios/Runner.xcodeproj/xcshareddata/xcschemes');
  if (!schemesDir.existsSync()) {
    schemesDir.createSync(recursive: true);
  }

  for (final flavor in flavors) {
    final schemeFile = File('${schemesDir.path}/$flavor.xcscheme');

    if (schemeFile.existsSync()) {
      ConsoleLogger.warning('$flavor.xcscheme already exists, skipping');
      continue;
    }

    schemeFile.writeAsStringSync(_xcodeSchemeTemplate(flavor));
    ConsoleLogger.success('Created Xcode scheme: $flavor.xcscheme');
  }
}

/// Generate Xcode scheme XML for a flavor
String _xcodeSchemeTemplate(String flavor) {
  return '''<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1510"
   version = "1.3">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "97C146ED1CF9000F007C117D"
               BuildableName = "Runner.app"
               BlueprintName = "Runner"
               ReferencedContainer = "container:Runner.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug $flavor"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      customLLDBInitFile = "\$(SRCROOT)/Flutter/ephemeral/flutter_lldbinit"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <MacroExpansion>
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "97C146ED1CF9000F007C117D"
            BuildableName = "Runner.app"
            BlueprintName = "Runner"
            ReferencedContainer = "container:Runner.xcodeproj">
         </BuildableReference>
      </MacroExpansion>
      <Testables>
         <TestableReference
            skipped = "NO"
            parallelizable = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "331C8080294A63A400263BE5"
               BuildableName = "RunnerTests.xctest"
               BlueprintName = "RunnerTests"
               ReferencedContainer = "container:Runner.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug $flavor"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      customLLDBInitFile = "\$(SRCROOT)/Flutter/ephemeral/flutter_lldbinit"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      enableGPUValidationMode = "1"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "97C146ED1CF9000F007C117D"
            BuildableName = "Runner.app"
            BlueprintName = "Runner"
            ReferencedContainer = "container:Runner.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Profile $flavor"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "97C146ED1CF9000F007C117D"
            BuildableName = "Runner.app"
            BlueprintName = "Runner"
            ReferencedContainer = "container:Runner.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug $flavor">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release $flavor"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
''';
}

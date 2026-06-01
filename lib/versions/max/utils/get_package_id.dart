part of '../max.dart';

String _getBasePackageId() {
  // Try Kotlin DSL first
  final buildGradleKts = File('android/app/build.gradle.kts');
  if (buildGradleKts.existsSync()) {
    final content = buildGradleKts.readAsStringSync();
    
    // Try namespace first (newer Android)
    var match = RegExp(r'namespace\s*=\s*"([^"]+)"').firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
    
    // Fallback to applicationId
    match = RegExp(r'applicationId\s*=\s*"([^"]+)"').firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
  }
  
  // Try Groovy DSL
  final buildGradle = File('android/app/build.gradle');
  if (buildGradle.existsSync()) {
    final content = buildGradle.readAsStringSync();
    
    // Try namespace with double quotes
    var match = RegExp(r'namespace\s+"([^"]+)"').firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
    
    // Try namespace with single quotes
    match = RegExp(r"namespace\s+'([^']+)'").firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
    
    // Try applicationId with double quotes
    match = RegExp(r'applicationId\s+"([^"]+)"').firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
    
    // Try applicationId with single quotes
    match = RegExp(r"applicationId\s+'([^']+)'").firstMatch(content);
    if (match != null) {
      return match.group(1)!;
    }
  }
  
  print('${ConsoleSymbols.warning}  Could not find package ID in build.gradle files, using default');
  return 'com.example.app';
}

/// Get iOS bundle identifier from project.pbxproj
/// Falls back to Android package ID if not found
String _getIosBundleId() {
  final pbxprojFile = File('ios/Runner.xcodeproj/project.pbxproj');
  if (pbxprojFile.existsSync()) {
    final content = pbxprojFile.readAsStringSync();

    // Match PRODUCT_BUNDLE_IDENTIFIER excluding test targets (RunnerTests)
    final matches = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER\s*=\s*([^;]+);').allMatches(content);
    for (final match in matches) {
      final bundleId = match.group(1)!.trim();
      // Skip test targets and variable references
      if (!bundleId.contains('RunnerTests') && !bundleId.contains('\$(')) {
        return bundleId;
      }
    }
  }

  // Fallback to Android package name
  return _getBasePackageId();
}

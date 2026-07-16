# Testing

> Integration testing with Patrol in Max Architecture.

## 🏗️ File Structure

```
integration_test/
├── app_test.dart               # Test entry point
└── examples/
    └── auth/
        ├── login_test.dart     # Login test
        └── login_test_helpers.dart  # Test helpers

core/utils/test_utils/
├── base/
│   ├── base_patrol_test.dart   # Base test class
│   ├── test_constants.dart     # Test configuration
│   ├── test_logger.dart        # Test logging
│   └── test_result.dart        # Test result tracking
└── shared/
    └── ui_test_helpers.dart    # UI interaction helpers
```

## 🚀 Quick Start

### Running tests:

```bash
# Run all integration tests
patrol test

# Run specific test file
patrol test integration_test/examples/auth/login_test.dart

# Run on specific device
patrol test --device <device-id>
```

## 📝 Writing a Test

### Step 1: Create test file

```dart
// integration_test/my_feature/my_feature_test.dart
import 'package:patrol/patrol.dart';

void main() {
  patrolTest('User can view profile', ($) async {
    // Setup
    await $.pumpWidgetAndSettle(const MyApp());

    // Navigate
    await $.tap(find.text('Profile'));

    // Verify
    expect(find.text('John Doe'), findsOneWidget);
  });
}
```

### Step 2: Using BasePatrolTest

For more structured tests:

```dart
class ProfileTest extends BasePatrolTest {
  @override
  Future<void> setup(PatrolTester $) async {
    await loginAsTestUser($);
  }

  @override
  Future<void> test(PatrolTester $) async {
    await $.tap(find.text('Profile'));
    expect(find.text('John Doe'), findsOneWidget);
  }
}
```

## 🔧 Test Helpers

### UITestHelpers

```dart
// Tap and wait
await UITestHelpers.tapAndWait($, find.text('Submit'));

// Enter text
await UITestHelpers.enterText($, find.byKey(WidgetKeys.emailField), 'test@email.com');

// Scroll to find
await UITestHelpers.scrollUntilVisible($, find.text('Load More'));

// Wait for loading to complete
await UITestHelpers.waitForLoadingComplete($);
```

### TestConstants

```dart
TestConstants.testEmail;      // Test user email
TestConstants.testPassword;   // Test user password
TestConstants.apiTimeout;     // API wait timeout
```

### TestLogger

```dart
TestLogger.log('Starting profile test');
TestLogger.success('Profile loaded correctly');
TestLogger.error('Profile image not found');
```

### TestResult

```dart
final result = TestResult();
result.addStep('Login', passed: true);
result.addStep('Navigate to Profile', passed: true);
result.addStep('Verify Name', passed: false, error: 'Name mismatch');
result.printSummary();
```

## 📝 Login Test Example

```dart
patrolTest('User can login', ($) async {
  await $.pumpWidgetAndSettle(const MyApp());

  // Find login form
  await $.enterText(
    find.byKey(WidgetKeys.emailField),
    TestConstants.testEmail,
  );
  await $.enterText(
    find.byKey(WidgetKeys.passwordField),
    TestConstants.testPassword,
  );

  // Tap login button
  await $.tap(find.byKey(WidgetKeys.loginButton));

  // Wait for navigation
  await $.pumpAndSettle();

  // Verify home screen
  expect(find.text('Welcome'), findsOneWidget);
});
```

## 🤖 Android Setup

See [PATROL_ANDROID_SETUP.md](../PATROL_ANDROID_SETUP.md) for detailed Android configuration.

## 📚 Related Docs

- [PATROL_TEST_BOILERPLATE_README.md](../PATROL_TEST_BOILERPLATE_README.md) — Full Patrol test boilerplate guide
- [Architecture Overview](architecture-overview.md) — Project structure

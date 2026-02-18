# Local Storage

> How to persist data locally using SharedPreferences.

## 🏗️ Architecture

```
core/local_storage/
├── local_storage.dart   # Abstract interface
├── pref_keys.dart       # Storage key constants
└── pref_manager.dart    # SharedPreferences implementation
```

## 🔑 PrefKeys

All storage keys in one place:

```dart
class PrefKeys {
  static const String token = 'token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String isLoggedIn = 'is_logged_in';
  static const String isDarkMode = 'is_dark_mode';
  static const String language = 'language';
}
```

## 📦 LocalStorage Interface

The abstract contract:

```dart
abstract class LocalStorage {
  Future<void> setString(String key, String value);
  String? getString(String key);
  Future<void> setBool(String key, bool value);
  bool? getBool(String key);
  Future<void> remove(String key);
  Future<void> clear();
}
```

## 🔧 PrefManager

The SharedPreferences implementation:

```dart
// Read values
final token = PrefManager.instance.getString(PrefKeys.token);
final isDark = PrefManager.instance.getBool(PrefKeys.isDarkMode);

// Write values
await PrefManager.instance.setString(PrefKeys.token, 'abc123');
await PrefManager.instance.setBool(PrefKeys.isDarkMode, true);

// Remove a value
await PrefManager.instance.remove(PrefKeys.token);

// Clear everything (logout)
await PrefManager.instance.clear();
```

## 📝 Adding a New Storage Key

### Step 1: Add the key constant

```dart
// In pref_keys.dart
static const String onboardingComplete = 'onboarding_complete';
```

### Step 2: Use it

```dart
// Save
await PrefManager.instance.setBool(PrefKeys.onboardingComplete, true);

// Read
final complete = PrefManager.instance.getBool(PrefKeys.onboardingComplete) ?? false;
```

## ⚠️ When to Use Local Storage

| Use Case | Storage |
|----------|---------|
| Auth token | ✅ PrefManager |
| User preferences (theme, language) | ✅ PrefManager |
| Large data sets | ❌ Use SQLite/Hive |
| Sensitive data (passwords) | ❌ Use flutter_secure_storage |
| Temporary cache | ❌ Use in-memory |

## 📚 Related Docs

- [Networking](networking.md) — Token storage for API auth
- [Architecture Overview](architecture-overview.md) — Where local storage fits

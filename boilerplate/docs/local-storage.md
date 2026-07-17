# Local Storage

> How to save and read data locally using the `LocalStorage` class.

## Architecture

```
core/local_storage/
├── local_storage.dart   # Public API — this is what you use
├── pref_keys.dart       # Storage key constants
└── pref_manager.dart    # Internal SharedPreferences wrapper (don't use directly)
```

**Important:** You always use `LocalStorage` — never `_PrefManager`. `_PrefManager` is a private internal class that handles the raw SharedPreferences operations. `LocalStorage` wraps it with typed, domain-specific methods.

**File location:** `lib/core/local_storage/local_storage.dart`

## How It Works

`LocalStorage` provides static methods for every piece of data you need to save. Each method is typed — you get `UserModel?` back, not raw `String?`.

```dart
// Save the current user
await LocalStorage.setCurrentUser(userModel);

// Read the current user — returns UserModel?, not raw JSON
final user = LocalStorage.getCurrentUser();

// Save auth token
await LocalStorage.setAuthToken('bearer', token);

// Read auth token
final token = LocalStorage.getAuthToken();

// Save theme preference
await LocalStorage.setThemeMode(ThemeMode.dark);

// Read theme — returns ThemeMode, not String
final theme = LocalStorage.getThemeMode();  // defaults to ThemeMode.system

// Clear all storage (on logout)
await LocalStorage.clear();
```

## Available Methods (built-in)

| Method | Type | Description |
|--------|------|-------------|
| `LocalStorage.initialize()` | `Future<void>` | Called at app startup in `_app_initializer.dart` |
| `LocalStorage.clear()` | `Future<void>` | Clears all stored data (use on logout) |
| `LocalStorage.setCurrentUser(user)` | `Future` | Saves user as JSON |
| `LocalStorage.getCurrentUser()` | `UserModel?` | Reads and parses user from JSON |
| `LocalStorage.setAuthToken(s, token)` | `Future<void>` | Saves the auth token |
| `LocalStorage.getAuthToken()` | `String?` | Reads the auth token |
| `LocalStorage.setDeviceId(id)` | `Future` | Saves device ID |
| `LocalStorage.getDeviceId()` | `String?` | Reads device ID |
| `LocalStorage.setDeviceCountry(country)` | `Future` | Saves country code |
| `LocalStorage.getDeviceCountry()` | `CountryCode?` | Reads and parses country |
| `LocalStorage.setThemeMode(mode)` | `Future` | Saves theme mode |
| `LocalStorage.getThemeMode()` | `ThemeMode` | Reads theme (defaults to `ThemeMode.system`) |
| `LocalStorage.setLocale(code)` | `Future` | Saves locale string |
| `LocalStorage.getLocale()` | `String?` | Reads locale |
| `LocalStorage.setFcmToken(token)` | `void` | Saves FCM push token |
| `LocalStorage.getFcmToken()` | `String?` | Reads FCM token |

## Adding a New Storage Field

When you need to save something new, you add it in two places:

### Step 1: Add the key to `pref_keys.dart`

```dart
// In lib/core/local_storage/pref_keys.dart
class PrefKeys {
  // ... existing keys ...
  static const String onboardingComplete = 'onboarding_complete';
}
```

### Step 2: Add getter and setter to `LocalStorage`

```dart
// In lib/core/local_storage/local_storage.dart
class LocalStorage {
  // ... existing methods ...

  static Future setOnboardingComplete(bool value) async =>
      await _prefManager.setBool(PrefKeys.onboardingComplete, value);

  static bool getOnboardingComplete() =>
      _prefManager.getBool(PrefKeys.onboardingComplete, dataParser: (value) => value) ?? false;
}
```

### Step 3: Use it

```dart
// Save
await LocalStorage.setOnboardingComplete(true);

// Read
final isComplete = LocalStorage.getOnboardingComplete();
```

**That's it.** You never touch `_PrefManager` directly. You always go through `LocalStorage`.

## Saving Complex Objects (JSON)

For models, serialize to JSON string and parse back:

```dart
// In LocalStorage class
static Future setCurrentUser(UserModel? user) async =>
    await _prefManager.setString(PrefKeys.user, jsonEncode(user?.toJson()));

static UserModel? getCurrentUser() =>
    _prefManager.getString(PrefKeys.user, dataParser: (value) => UserModel.fromJson(jsonDecode(value)));
```

The `_PrefManager.getString` takes a `dataParser` callback that converts the raw `String` into your typed object. This keeps the parsing logic centralized in `LocalStorage`.

## When to Use Local Storage

| Use Case | Use LocalStorage? |
|----------|-------------------|
| Auth token | Yes |
| User preferences (theme, language) | Yes |
| Current user data | Yes |
| Small flags (onboarding, first launch) | Yes |
| Large data sets (hundreds of records) | No — use SQLite or Hive |
| Sensitive data (passwords, PINs) | No — use flutter_secure_storage |
| Temporary cache (API responses) | No — use in-memory cache |

## Common Mistakes

**"I'm using `_PrefManager` directly"**
Don't. `_PrefManager` is private (starts with `_`). Always use `LocalStorage` — it gives you typed methods and centralizes all storage access.

**"I'm storing raw strings instead of typed methods"**
Don't save `'true'` as a string and parse it manually. Add a proper getter/setter to `LocalStorage` with the right type (`setBool` / `getBool`).

**"I forgot to add the key to `PrefKeys`"**
Always add your key as a constant in `PrefKeys`. Don't hardcode key strings in `LocalStorage` methods — it makes them impossible to find later.

## Related Docs

- [App Settings](app-settings.md) — How theme and locale use LocalStorage
- [Architecture Overview](architecture-overview.md) — Where local storage fits in the layers

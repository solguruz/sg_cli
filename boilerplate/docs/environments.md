# Environments

> How to configure different environments (local, dev, stage, production).

## File Location

```
lib/environments/
└── environments.dart
```

## How It Works

The app uses Dart `--dart-define` to inject the active environment at build time via `APP_FLAVOR`. The environment name is captured in a top-level constant, and all environment-specific values are stored in top-level const Maps keyed by environment name.

```dart
const currentEnvironment = String.fromEnvironment('APP_FLAVOR');

class Environments {
  Environments._();
  static const String local = 'local';
  static const String dev = 'dev';
  static const String stage = 'stage';
  static const String prod = 'prod';
}

const apiBaseUrls = {
  Environments.local: 'http://ip:port/api',
  Environments.dev: 'https://domain/api',
  Environments.stage: 'https://domain/api',
  Environments.prod: 'https://domain/api',
};

const staticTokens = {
  Environments.local: "static_token",
  Environments.dev: "static_token",
  Environments.stage: "static_token",
  Environments.prod: "static_token",
};

const deeplinkBaseUrls = {
  Environments.local: 'deep_link_without_https_or_www',
  Environments.dev: 'deep_link_without_https_or_www',
  Environments.stage: 'deep_link_without_https_or_www',
  Environments.prod: 'deep_link_without_https_or_www',
};
```

To read a value at runtime, index the map with `currentEnvironment`:

```dart
final baseUrl = apiBaseUrls[currentEnvironment];
final token  = staticTokens[currentEnvironment];
```

## Running with Environment

```bash
# Local
flutter run --dart-define=APP_FLAVOR=local

# Dev
flutter run --dart-define=APP_FLAVOR=dev

# Stage
flutter run --dart-define=APP_FLAVOR=stage

# Production
flutter run --dart-define=APP_FLAVOR=prod

# Build for production
flutter build apk --dart-define=APP_FLAVOR=prod
```

## Adding a New Environment Variable

### Step 1: Add a new top-level const Map in `environments.dart`

```dart
const analyticsKeys = {
  Environments.local: 'local-analytics-key',
  Environments.dev: 'dev-analytics-key',
  Environments.stage: 'stage-analytics-key',
  Environments.prod: 'prod-analytics-key',
};
```

### Step 2: Use it

```dart
Analytics.init(key: analyticsKeys[currentEnvironment]);
```

## With Flavors

If you've set up flavors using `sg setup_flavors`, the `APP_FLAVOR` dart-define is passed automatically via each flavor's run configuration so there is no need to supply it manually on the command line:

```bash
# Run dev flavor
flutter run --flavor dev -t lib/main_dev.dart

# Run stage flavor
flutter run --flavor stage -t lib/main_stage.dart

# Run production flavor
flutter run --flavor prod -t lib/main_prod.dart
```

## Related Docs

- [Networking](networking.md) — Base URL from environment
- [CLI Commands](cli-commands.md) — `sg setup_flavors` command

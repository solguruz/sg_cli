# Environments

> How to configure different environments (dev, staging, production).

## 🏗️ File Location

```
lib/environments/
└── environments.dart
```

## 📝 How It Works

The app uses Dart `--dart-define` to set the environment at build time:

```dart
class Environment {
  static const String dev = 'dev';
  static const String staging = 'staging';
  static const String production = 'production';

  static const String current = String.fromEnvironment(
    'ENV',
    defaultValue: dev,
  );

  static String get baseUrl {
    switch (current) {
      case dev:
        return 'https://dev-api.example.com';
      case staging:
        return 'https://staging-api.example.com';
      case production:
        return 'https://api.example.com';
      default:
        return 'https://dev-api.example.com';
    }
  }
}
```

## 🚀 Running with Environment

```bash
# Development (default)
flutter run

# Staging
flutter run --dart-define=ENV=staging

# Production
flutter run --dart-define=ENV=production

# Build for production
flutter build apk --dart-define=ENV=production
```

## 📝 Adding a New Environment Variable

### Step 1: Add to Environment class

```dart
static String get analyticsKey {
  switch (current) {
    case dev:
      return 'dev-analytics-key';
    case staging:
      return 'staging-analytics-key';
    case production:
      return 'prod-analytics-key';
    default:
      return '';
  }
}
```

### Step 2: Use it

```dart
Analytics.init(key: Environment.analyticsKey);
```

## 🔧 With Flavors

If you've set up flavors using `sg setup_flavors`, the environment is tied to the flavor:

```bash
# Run dev flavor
flutter run --flavor dev -t lib/main_dev.dart

# Run staging flavor
flutter run --flavor staging -t lib/main_staging.dart

# Run production flavor
flutter run --flavor prod -t lib/main_prod.dart
```

## 📚 Related Docs

- [Networking](networking.md) — Base URL from environment
- [CLI Commands](cli-commands.md) — `sg setup_flavors` command

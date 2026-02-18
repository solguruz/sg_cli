# max_arch

A Flutter project scaffolded with **Max Architecture** by [SolGuruz](https://solguruz.com).

---

## 📋 Prerequisites

| Tool | Minimum Version |
|------|----------------|
| Flutter SDK | `^3.41.1` |
| Dart SDK | `^3.11.0` |
| Android Studio / VS Code | Latest stable |
| Xcode (macOS only) | Latest stable |
| CocoaPods (macOS only) | Latest stable |

> Run `flutter doctor` to verify your environment is ready.

---

## 🚀 Getting Started

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Run the app

```bash
# Debug mode
flutter run

# Release mode
flutter run --release
```

### 3. Build for production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## 🌍 Environments

This project supports multiple environments. Configure them in [`lib/environments/environments.dart`](lib/environments/environments.dart).

| Environment | Description |
|-------------|-------------|
| Development | Local/dev API endpoints |
| Staging | QA/testing servers |
| Production | Live production servers |

> 📖 See [Environments Guide](docs/environments.md) for setup details.

---

## 🧪 Testing

```bash
# Run unit/widget tests
flutter test

# Run Patrol integration tests
patrol test
```

> 📖 See [Testing Guide](docs/testing.md) and [Patrol Android Setup](PATROL_ANDROID_SETUP.md) for integration test configuration.

---

## 🏗️ Project Architecture

This project uses **Max Architecture** — a production-ready, scalable architecture pattern.

### Folder Structure

```
lib/
├── app/                    # App-level setup (routes, navigation, settings)
│   ├── app.dart            # MaterialApp widget
│   ├── app_settings.dart   # Global app configuration
│   ├── app_state.dart      # App lifecycle management
│   ├── app_routes/         # Route definitions (screens, dialogs, bottom sheets)
│   └── navigation/         # Navigator utilities (Go class, nested nav)
│
├── core/                   # Shared business logic & utilities
│   ├── constants/          # App-wide constants, strings, regex, widget keys
│   ├── data/               # Static data (countries, current user, etc.)
│   ├── enums/              # App enums (ProcessState, FolderType, etc.)
│   ├── local_storage/      # SharedPreferences wrapper (PrefManager)
│   ├── localization/       # Multi-language support (Translations)
│   ├── models/             # Data models, ViewStates, response models
│   ├── network/            # API client (Dio), interceptors, URLs
│   ├── repositories/       # Repository pattern for API calls
│   ├── services/           # External services (social auth, etc.)
│   ├── theme/              # Colors, text styles, input decorations
│   └── utils/              # Extensions, validators, state handlers, BLoC utils
│
├── environments/           # Environment configs (dev, staging, production)
├── gen/                    # Generated code (assets, fonts)
│
└── presentation/           # UI layer
    ├── screens/            # Full-page screens (each with logic/ and view/)
    ├── bottom_sheets/      # Bottom sheet components
    └── widgets/            # Reusable widgets (buttons, inputs, state widgets)
```

### Screen Structure

Every screen follows this pattern:

```
screens/
└── user_profile/
    ├── logic/
    │   ├── user_profile_bloc.dart      # BLoC with events and handlers
    │   └── user_profile_event.dart     # Event definitions
    └── view/
        ├── user_profile_view.dart      # Main screen widget
        └── widgets/
            └── profile_header.dart     # Screen-specific widgets
```

### The Core Pipeline: ViewState → Handler → Widget

This is the heart of Max Architecture. Instead of writing repetitive BLoC logic for loading/error/success states, you use:

1. **ViewState** — A state model that tracks `ProcessState` (loading, success, error) + your data
2. **StateHandler** — A helper that manages API calls and state transitions inside your BLoC
3. **StateWidget** — A UI widget that automatically shows loader/error/empty/content based on the state

> ⭐ Read the [State Handlers Guide](docs/state-handlers.md) — it's the most important doc in this project.

---

## 📖 Documentation

Detailed architecture guides are available in the [`docs/`](docs/) folder:

| Doc | What You'll Learn |
|-----|-------------------|
| [Architecture Overview](docs/architecture-overview.md) | Folder structure, layers, data flow, naming rules |
| [State Management](docs/state-management.md) | BLoC + ViewState pattern, ProcessState lifecycle |
| [State Handlers](docs/state-handlers.md) | ⭐ The core pipeline — ViewState → Handler → Widget |
| [State Widgets](docs/state-widgets.md) | Auto-switching UI widgets (loading/error/empty/success) |
| [Reactor](docs/reactor.md) | Cross-BLoC state sync with Reactive + Reactor |
| [Networking](docs/networking.md) | ApiClient, interceptors, response models |
| [Navigation](docs/navigation.md) | Go class, routes, bottom sheets, dialogs |
| [Theming](docs/theming.md) | Colors, text styles, dark mode |
| [Widgets](docs/widgets.md) | Reusable widget catalog |
| [Local Storage](docs/local-storage.md) | SharedPreferences wrapper |
| [Repositories](docs/repositories.md) | Repository pattern for API calls |
| [Models](docs/models.md) | Data models, WrappedModel, InitializableMixin |
| [Environments](docs/environments.md) | Dev/staging/prod configuration |
| [Localization](docs/localization.md) | Multi-language support |
| [Utilities](docs/utilities.md) | Extensions, validators, helpers |
| [Testing](docs/testing.md) | Patrol integration testing |
| [CLI Commands](docs/cli-commands.md) | Full SG CLI reference |

---

## ⚡ SG CLI Commands

This project was scaffolded using **SG CLI** with Max Architecture.

```bash
# Initialize the architecture (already done)
sg init

# Create a new screen
sg create screen <name>

# Create a sub-screen (nested under a parent)
sg create sub_screen <name> in <parent>

# Create a bottom sheet
sg create bs <name>

# Create a dialog
sg create dialog <name>

# Create a BLoC event
sg create event <event_name> in <bloc_name>
```

> 📖 See [CLI Commands Guide](docs/cli-commands.md) for the full reference.

---

## 🔑 Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management (BLoC pattern) |
| `equatable` | Value equality for BLoC states/events |
| `rxdart` | Reactive extensions for streams |
| `dio` | HTTP client for networking |
| `shared_preferences` | Local key-value storage |
| `firebase_core` | Firebase integration |
| `google_sign_in` | Google authentication |
| `sign_in_with_apple` | Apple authentication |
| `sizer` | Responsive sizing |
| `flutter_svg` | SVG image rendering |
| `patrol` | Integration testing |

---

*Built with ❤️ by [SolGuruz](https://solguruz.com)*

# max_arch

A Flutter project scaffolded with **Max Architecture** by [SolGuruz](https://solguruz.com).

---

## New to This Project? Start Here

If you just joined the team and this is your first time seeing this codebase, follow this path:

| # | Guide | What You'll Learn | Time |
|---|-------|-------------------|------|
| 1 | [Welcome to Max Architecture](docs/00-welcome.md) | The big picture — what this is and how it's organized | 10 min |
| 2 | [Getting Started](docs/01-getting-started.md) | Run the project, explore the folders, find where things live | 15 min |
| 3 | [Your First Screen](docs/02-your-first-screen.md) | Create a screen, navigate to it, pass arguments | 30 min |
| 4 | [Your First API Call](docs/03-your-first-api-call.md) | Fetch data from an API, show it on screen with auto loading/error states | 45 min |
| 5 | [Your First List](docs/04-your-first-list.md) | Build a paginated list with search | 45 min |
| 6 | [Forms & Validation](docs/05-forms-and-validation.md) | Build a login form with validation and submit handling | 30 min |

After completing these 6 guides, you'll be ready to build features independently. Use the [How-To Recipes](docs/how-to/) for quick copy-paste solutions to everyday tasks.

---

## 📋 Prerequisites

| Tool | Minimum Version |
|------|----------------|
| Flutter SDK | `^3.50.0` |
| Dart SDK | `^3.14.0` |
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

# Optional: add Patrol integration tests
sg setup_patrol
patrol test
```

> 📖 See [Testing Guide](docs/testing.md) for widget, unit and Patrol tests.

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

All documentation lives in the [`docs/`](docs/) folder, organized by purpose:

### Tutorials (start here if you're new)

| Guide | What You'll Learn |
|-------|-------------------|
| [Welcome](docs/00-welcome.md) | Big picture, learning path, doc index |
| [Getting Started](docs/01-getting-started.md) | Run the project, explore folders |
| [Your First Screen](docs/02-your-first-screen.md) | Create and navigate to a screen |
| [Your First API Call](docs/03-your-first-api-call.md) | Fetch data with auto loading/error states |
| [Your First List](docs/04-your-first-list.md) | Paginated list with search |
| [Forms & Validation](docs/05-forms-and-validation.md) | Login form with validation |

### How-To Recipes (quick, copy-paste solutions)

See [`docs/how-to/`](docs/how-to/) for task-based guides on screens, bottom sheets, dialogs, API calls, navigation, widgets, storage, testing, and more.

### Deep Dive Reference

| Doc | Topic |
|-----|-------|
| [Architecture Overview](docs/architecture-overview.md) | Folder structure, layers, data flow, naming rules |
| [State Management](docs/state-management.md) | BLoC + ViewState pattern, ProcessState lifecycle |
| [State Handlers](docs/state-handlers.md) | The core pipeline — ViewState → Handler → Widget |
| [State Widgets](docs/state-widgets.md) | Auto-switching UI widgets (loading/error/empty/success) |
| [Reactor](docs/reactor.md) | Lightweight reactive state without BLoC |
| [Networking](docs/networking.md) | ApiClient, interceptors, response models |
| [Navigation](docs/navigation.md) | Go class, routes, bottom sheets, dialogs |
| [Repositories](docs/repositories.md) | Repository pattern for API calls |
| [Models](docs/models.md) | Data models, WrappedModel, ViewStates |
| [Widgets](docs/widgets.md) | Full widget catalog (44 components) |
| [Theming](docs/theming.md) | Colors, text styles, dark mode |
| [Utilities](docs/utilities.md) | Extensions, validators, helpers |
| [Local Storage](docs/local-storage.md) | SharedPreferences wrapper |
| [Localization](docs/localization.md) | Multi-language support |
| [App Settings](docs/app-settings.md) | App initialization and configuration |
| [Environments](docs/environments.md) | Dev/staging/prod configuration |
| [Testing](docs/testing.md) | Widget, unit and Patrol testing |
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
| `material_ui` / `cupertino_ui` | Material & Cupertino widgets (decoupled from the Flutter SDK since 3.47) |

---

*Built with ❤️ by [SolGuruz](https://solguruz.com)*

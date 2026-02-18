# SG CLI - A SolGuruz Flutter Architecture Generator

A powerful CLI tool for generating scalable Flutter applications with BLoC pattern, clean
architecture, and production-ready features.

[![Version](https://img.shields.io/badge/version-1.0.5-blue)](https://github.com/vikaspsolguruz/sg_cli)
[![Flutter](https://img.shields.io/badge/Flutter-3.41.1+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11.0+-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Commands](#commands)
- [Architecture](#architecture)
- [Examples](#examples)
- [Troubleshooting](#troubleshooting)
- [About Us](#about-us)

---

## Features

### Complete Architecture Setup

- **Max Architecture** - Production-ready folder structure
- **BLoC Pattern** - State management with BaseBloc, BaseEvent, and BaseState
- **Clean Architecture** - Separation of concerns (presentation, core, environments)
- **Route Management** - Automatic route generation and management

### Code Generation

- **Screens** - Full-featured screens with BLoC
- **Sub-Screens** - Sub-screens with parent-child routing (flat folder structure, nested route paths)
- **Bottom Sheets** - Reusable bottom sheet components
- **Dialogs** - Custom dialog components
- **Events** - BLoC events with proper structure

### Production Features

- **Product Flavors** - Dev, Stage, Prod configurations (Android + iOS)
- **Deep Linking** - Per-flavor deep link configuration
- **Firebase Integration** - Automated Firebase setup with FlutterFire CLI
- **Multi-platform** - Android, iOS, Web ready

### Developer Experience

- **Automated Dependency Management** - Auto-runs `flutter pub get`
- **Smart Path Resolution** - Works with local and git activation
- **Consistent Naming** - Enforces snake_case conventions
- **Auto-imports** - Manages route imports automatically

---

## Installation

### Git Activation

```bash
dart pub global activate --source git https://github.com/vikaspsolguruz/sg_cli.git
```

### Local Activation (recommended for `sg init`)

```bash
git clone https://github.com/vikaspsolguruz/sg_cli.git
cd sg_cli
dart pub global activate --source path .
```

### Verify Installation

```bash
sg help
# or
sg --help
# or
sg -h
```

---

## Quick Start

### 1. Initialize Max Architecture

Navigate to your Flutter project root directory and run:

```bash
sg init
```

This will:

- Generate complete folder structure
- Create core utilities and theme files
- Set up routing system
- Install dependencies
- Create `sg_cli.yaml` configuration file

### 2. Setup Product Flavors

```bash
sg setup_flavors
```

Creates dev, stage, and prod flavors for Android and iOS.

### 3. Create Your First Screen

```bash
sg create screen login
```

Generates:

```
lib/presentation/screens/login/
├── logic/
│   ├── login_bloc.dart
│   ├── login_event.dart
│   └── login_state.dart
└── view/
    ├── login_screen.dart
    └── widgets/
```

---

## Commands

### Project Setup Commands

#### `sg init`

Initialize Max architecture in your Flutter project.

```bash
sg init
```

**What it does:**

- Generates complete folder structure (presentation, core, environments)
- Creates app foundation (routing, state management, theme)
- Sets up BLoC pattern infrastructure with BaseBloc
- Installs required dependencies
- Creates `sg_cli.yaml` configuration file

---

#### `sg setup_flavors`

Setup product flavors (dev, stage, prod) for Android and iOS.

```bash
sg setup_flavors
```

**What it does:**

- Creates flavor-specific configurations
- Generates Android build types
- Configures iOS schemes
- Sets up Android Studio run configurations

---

#### `sg setup_deeplink`

Configure deep-linking per flavor with native + Flutter integration.

```bash
sg setup_deeplink
```

**Interactive prompts:**

- Dev domain (e.g., `dev-app.com`)
- Stage domain (e.g., `stage.app.com`)
- Prod domain (e.g., `app.com`)

**What it does:**

- Creates Android manifests per flavor
- Generates iOS entitlements per flavor
- Creates `deep_link_manager.dart` for Flutter
- Injects deep link initialization into `app.dart`
- Adds `app_links` dependency

---

#### `sg setup_firebase_manual`

Generate Firebase placeholder configs per flavor.

```bash
sg setup_firebase_manual
```

**What it does:**

- Creates placeholder `google-services.json` (Android)
- Creates placeholder `GoogleService-Info.plist` (iOS)
- Generates `firebase_options.dart` template
- Adds Firebase initialization code

---

#### `sg setup_firebase`

Automated Firebase setup using FlutterFire CLI (real configs).

```bash
sg setup_firebase
```

**Prerequisites:**

- Firebase CLI installed
- FlutterFire CLI installed
- Firebase project created

**What it does:**

- Downloads real Firebase configs per flavor
- Runs FlutterFire configure automatically
- Adds `firebase_core` dependency
- Injects Firebase initialization into `app.dart`

---

### Code Generation Commands

#### `sg create screen <name>`

Create a new screen with BLoC pattern.

```bash
sg create screen profile
```

**Generates:**

```
lib/presentation/screens/profile/
├── logic/
│   ├── profile_bloc.dart       # BaseBloc with eventListeners
│   ├── profile_event.dart      # Events extending BaseEvent
│   └── profile_state.dart      # State extending BaseState
└── view/
    ├── profile_screen.dart     # Main UI (StatefulWidget)
    └── widgets/                # Screen-specific widgets
```

**Auto-updates:**

- `app/app_routes/screen_routes.dart` - Adds route
- `app/app_routes/_route_names.dart` - Adds route name

---

#### `sg create sub_screen <name> in <parent>`

Create a sub-screen with a parent-child route relationship.

```bash
sg create sub_screen edit_profile in profile
```

**Generates:**

```
lib/presentation/screens/edit_profile/
├── logic/
│   ├── edit_profile_bloc.dart
│   ├── edit_profile_event.dart
│   └── edit_profile_state.dart
└── view/
    ├── edit_profile_screen.dart
    └── widgets/
```

> **Note:** Sub-screens use a flat folder structure under `screens/`. The parent-child
> relationship is maintained through route paths only (e.g., `/profile/edit_profile`).

---

#### `sg create bs <name>`

Create a bottom sheet component.

```bash
sg create bs select_country
```

**Generates:**

```
lib/presentation/bottom_sheets/select_country/
├── logic/
│   ├── select_country_bloc.dart
│   ├── select_country_event.dart
│   └── select_country_state.dart
└── view/
    ├── select_country_bs.dart
    └── widgets/
```

**Auto-updates:**

- `app/app_routes/bottom_sheet_routes.dart`
- `app/app_routes/_route_names.dart`

---

#### `sg create dialog <name>`

Create a dialog component.

```bash
sg create dialog confirm_logout
```

**Generates:**

```
lib/presentation/dialogs/confirm_logout/
├── logic/
│   ├── confirm_logout_bloc.dart
│   ├── confirm_logout_event.dart
│   └── confirm_logout_state.dart
└── view/
    ├── confirm_logout_dialog.dart
    └── widgets/
```

**Auto-updates:**

- `app/app_routes/dialog_routes.dart`
- `app/app_routes/_route_names.dart`

---

#### `sg create event <name> in <page>`

Create a new BLoC event in an existing screen/bottom sheet/dialog.

```bash
sg create event submit_form in login
```

**Adds to:** `lib/presentation/screens/login/logic/login_event.dart`

```dart
class SubmitForm extends LoginEvent {
  const SubmitForm();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};

  @override
  List<Object?> get props => [];
}
```

**Also updates:** `lib/presentation/screens/login/logic/login_bloc.dart`

- Registers event listener in `eventListeners()`
- Adds handler method `_onSubmitForm(SubmitForm event, Emitter<LoginState> emit)`

---

#### `sg help`

Show all available commands with examples.

```bash
sg help
# or
sg --help
# or
sg -h
```

---

## Architecture

### Versions

SG CLI supports three architecture versions, configured via `sg_cli.yaml`:

| Version | Commands | Description |
|---------|----------|-------------|
| **Max** | `init`, `setup_flavors`, `setup_deeplink`, `setup_firebase`, `setup_firebase_manual`, `create screen`, `create sub_screen`, `create bs`, `create dialog`, `create event`, `help` | Full-featured production architecture |
| **Bronze** | `create screen`, `create sub_screen`, `create bs`, `create dialog`, `create event` | Advanced routing and BLoC |
| **Amber** | `create page`, `create bs`, `create event` | Basic role-based structure |

### Folder Structure (Max Architecture)

```
lib/
├── main.dart                       # App entry point
├── _app_initializer.dart           # App initialization logic
│
├── app/
│   ├── app.dart                    # Main app widget
│   ├── app_settings.dart           # App-level settings
│   ├── app_state.dart              # Global app state
│   ├── app_routes/                 # Route definitions
│   │   ├── _route_names.dart       # Route name constants
│   │   ├── app_route_config.dart   # Route configuration
│   │   ├── screen_routes.dart      # Screen route mappings
│   │   ├── bottom_sheet_routes.dart # Bottom sheet route mappings
│   │   ├── dialog_routes.dart      # Dialog route mappings
│   │   ├── route_arguments.dart    # Route argument models
│   │   └── route_arguments_provider.dart # Route arguments provider
│   └── navigation/                 # Navigation utilities
│       ├── app_route.dart          # Route model
│       ├── navigator.dart          # Navigator helper (Go class)
│       ├── nested_navigator.dart   # Nested navigation support
│       └── route_config.dart       # Route config model
│
├── core/
│   ├── constants/                  # App-wide constants
│   │   ├── app_strings.dart        # String constants
│   │   ├── constants.dart          # General constants
│   │   ├── regex.dart              # Regex patterns
│   │   └── widget_keys.dart        # Widget key constants
│   ├── data/                       # Static data (countries, validations)
│   ├── enums/                      # Enumerations
│   ├── fake_models/                # Fake models for testing
│   ├── local_storage/              # Local storage wrapper
│   │   ├── local_storage.dart      # Storage abstraction
│   │   ├── pref_keys.dart          # Preference key constants
│   │   └── pref_manager.dart       # Preference manager
│   ├── localization/               # Localization support
│   │   ├── translations.dart       # Translation setup
│   │   └── locales/                # Language-specific translations
│   │       └── english.dart
│   ├── models/                     # Data models & DTOs
│   │   ├── user_model.dart
│   │   ├── view_states/            # View state models
│   │   └── response/               # API response models
│   ├── network/                    # API client, interceptors
│   │   └── api/                    # API endpoint definitions
│   │       ├── api_client.dart
│   │       ├── api_exception.dart
│   │       ├── api_interceptor.dart
│   │       └── api_urls.dart
│   ├── repositories/               # Data repositories
│   ├── services/                   # App services
│   │   └── social_auth_service/    # Social auth (Google, Apple)
│   └── theme/                      # Theme data, colors, text styles
│   │   ├── styling/                # Custom styling utilities
│   │   │   ├── app_colors.dart
│   │   │   ├── app_theme_data.dart
│   │   │   └── input_decorations.dart
│   │   └── text_style/             # Text style definitions
│   │       └── app_text_styles.dart
│   └── utils/                      # Utilities
│       ├── analytics/              # Analytics helpers
│       ├── bloc/                   # BaseBloc and BLoC helpers
│       ├── extensions/             # Dart/Flutter extensions
│       ├── state_handlers/         # Loading, error, empty states
│       ├── test_utils/             # Patrol test utilities
│       └── toast/                  # Toast notification helpers
│
├── environments/
│   └── environments.dart           # Environment configs (dev, stage, prod)
│
├── gen/
│   ├── assets.gen.dart             # Auto-generated asset references
│   └── fonts.gen.dart              # Auto-generated font references
│
└── presentation/
    ├── screens/                    # All screens (created via sg create screen)
    │   └── home/                   # Default home screen
    │       ├── logic/              # BLoC, Events, States
    │       └── view/               # UI and widgets
    ├── bottom_sheets/              # Bottom sheets (created via sg create bs)
    │   └── select_country/         # Default: country selector
    ├── dialogs/                    # Dialogs (created via sg create dialog)
    └── widgets/                    # Reusable widgets
        ├── animated_tab_buttons/
        ├── app_button/
        ├── app_icons/
        ├── image_picker/
        ├── otp/                    # OTP input widgets
        ├── reactor/                # Reactive state widgets
        ├── state_widgets/          # Loading, error, empty widgets
        └── text_field/

assets/
├── fonts/
│   └── inter/                      # Inter font files
└── images/
    └── svg/                        # SVG image assets
        └── empty/                  # Empty state illustrations

docs/                               # Architecture documentation
├── architecture-overview.md
├── navigation.md
├── state-management.md
├── networking.md
└── ...
```

### BLoC Pattern

All screens, bottom sheets, and dialogs follow the BLoC pattern using `BaseBloc`, `BaseEvent`, and `BaseState`:

```dart
// Event
part of 'login_bloc.dart';

abstract class LoginEvent extends BaseEvent {
  const LoginEvent();
}

// State
part of 'login_bloc.dart';

class LoginState extends BaseState {
  const LoginState();

  factory LoginState.initial() => const LoginState();

  LoginState copyWith() => const LoginState();

  @override
  List<Object?> get props => [];
}

// BLoC
class LoginBloc extends BaseBloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginState.initial());

  @override
  void eventListeners() {
    // Register event handlers here
    // on<SubmitLoginEvent>(_onSubmitLogin);
  }
}

// BLoC Extension (for easy access)
extension LoginExtension on BuildContext {
  LoginBloc get loginBloc => BlocProvider.of<LoginBloc>(this);
}
```

### Configuration File

After running `sg init`, a `sg_cli.yaml` file is created in your project root:

```yaml
version: max
route_paths: lib/presentation/screens
  lib/presentation/bottom_sheets
  lib/presentation/dialogs
```

This configuration tells the CLI:
- **version** - Which architecture version to use (`max`, `bronze`, or `amber`)
- **route_paths** - Directories where the CLI searches for existing pages (used by `create event`)

---

## Examples

### Complete Workflow Example

```bash
# 1. Initialize project
cd my_flutter_app
sg init

# 2. Setup flavors
sg setup_flavors

# 3. Setup deep linking
sg setup_deeplink
# Enter domains:
#   Dev: dev-myapp.com
#   Stage: stage-myapp.com
#   Prod: myapp.com

# 4. Setup Firebase (choose one)
sg setup_firebase              # Automated with FlutterFire CLI
sg setup_firebase_manual       # Manual placeholder configs

# 5. Create authentication flow
sg create screen login
sg create screen register
sg create screen forgot_password

# 6. Create profile with sub-screens
sg create screen profile
sg create sub_screen edit_profile in profile
sg create sub_screen settings in profile

# 7. Create reusable components
sg create bs select_language
sg create bs select_theme
sg create dialog confirm_action

# 8. Add events to screens
sg create event submit_login in login
sg create event validate_email in register
sg create event update_profile in edit_profile
```

### Using Generated Code

> **Note:** Named navigation methods like `Go.toNamed()` are **deprecated**. Always use the
> type-safe `AppRouteConfig`-based API shown below.

#### Route Config Classes

Each screen, bottom sheet, and dialog gets its own `AppRouteConfig` subclass that pairs the route name with a typed arguments class:

```dart
// Defined in app/app_routes/app_route_config.dart
class ProfileRoute extends AppRouteConfig<ProfileArguments> {
  const ProfileRoute({super.arguments});

  @override
  String get routeName => Routes.profile;
}
```

#### Typed Route Arguments

Each route's arguments are a subclass of `RouteArguments` with a static `get()` method for type-safe access via `RouteArgumentsProvider`:

```dart
// Defined in app/app_routes/route_arguments.dart
class ProfileArguments extends RouteArguments {
  final String userId;
  final String? userName;

  const ProfileArguments({required this.userId, this.userName});

  static ProfileArguments? get() => RouteArgumentsProvider.get<ProfileArguments>();
}
```

#### Navigate to a screen

```dart
// Without arguments
Go.to(const ProfileRoute());

// With typed arguments
Go.to(ProfileRoute(
  arguments: ProfileArguments(userId: '123', userName: 'John'),
));
```

#### Show a bottom sheet

```dart
// Without arguments
Go.openBottomSheet(const SelectCountryRoute());

// With arguments and custom options
Go.openBottomSheet(
  SelectCountryRoute(
    arguments: SelectCountryArguments(selectedCountry: currentCountry),
  ),
  enableDrag: true,
  showDragHandle: true,
  isDismissible: true,
);
```

#### Show a dialog

```dart
// Without arguments
Go.openDialog(const ConfirmActionRoute());

// With arguments and custom alignment
Go.openDialog(
  ConfirmActionRoute(
    arguments: ConfirmActionArguments(title: 'Confirm', message: 'Are you sure?'),
  ),
  alignment: Alignment.center,
  isDismissible: true,
);
```

#### Navigate back

```dart
Go.back();

// Back with a typed result
Go.back<bool>(result: true);
```

#### Replace current screen

```dart
Go.replaceTo(const DashboardRoute());
```

#### Pop current and push new

```dart
Go.popAndTo(const DashboardRoute());
```

#### Clear stack and navigate

```dart
Go.replaceAllTo(const LoginRoute());
```

#### Navigate back to a specific route

```dart
Go.backTo(const HomeRoute());
```

#### Navigate to a widget directly (without route config)

```dart
Go.toWidget(const SomeWidget());
```

#### Access route arguments in your screen

```dart
// Use the static get() method on the arguments class
// This retrieves arguments from RouteArgumentsProvider
final args = ProfileArguments.get();
final userId = args?.userId;
final userName = args?.userName;

// Or use AppState for generic typed access
final args = AppState.currentTypedArguments<ProfileArguments>();
```

---

## Troubleshooting

### Command not found

If `sg` command is not recognized:

```bash
# Add Dart pub global bin to PATH
export PATH="$PATH":"$HOME/.pub-cache/bin"

# For permanent setup, add to ~/.zshrc or ~/.bashrc
echo 'export PATH="$PATH":"$HOME/.pub-cache/bin"' >> ~/.zshrc
source ~/.zshrc
```

### Git activation lib/ directory issue

If you encounter template errors with git activation:

**Solution:** Use local activation for `sg init`:

```bash
# Clone and activate locally
git clone https://github.com/vikaspsolguruz/sg_cli.git
cd sg_cli
dart pub global activate --source path .

# Run init
cd your-flutter-project
sg init
```

### Firebase setup fails

**Prerequisites for `setup_firebase`:**

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login
```

---

## Requirements

- **Dart SDK:** ^3.11.0
- **Flutter SDK:** ^3.41.1
- **Firebase CLI** (for `setup_firebase`)
- **FlutterFire CLI** (for `setup_firebase`)

---

## About Us

Engineering Quality Solutions by employing technologies with Passion and Love | Web and Mobile App
Development Company in India and Canada.

## Links

<div align="left">

<a href="https://solguruz.com/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/solguruz.svg" alt="Solguruz" style="margin-bottom: 5px;" />
</a>

<a href="https://www.facebook.com/SolGuruzHQ" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/facebook.svg" alt="Solguruz on Facebook" style="margin-bottom: 5px;" />
</a>

<a href="https://www.linkedin.com/company/solguruz/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/linkedin.svg" alt="Solguruz on Linkedin" style="margin-bottom: 5px;" />
</a>

<a href="https://www.instagram.com/solguruz/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/instagram.svg" alt="Solguruz on Instagram" style="margin-bottom: 5px;" />
</a>

<a href="https://twitter.com/SolGuruz" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/twitter.svg" alt="Solguruz on Twitter" style="margin-bottom: 5px;" />
</a>

<a href="https://www.behance.net/solguruz" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/behance.svg" alt="Solguruz on Behance" style="margin-bottom: 5px;" />
</a>

<a href="https://dribbble.com/SolGuruz" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/dribbble.svg" alt="Solguruz on Dribble" style="margin-bottom: 5px;" />
</a>

<a href="https://solguruz.com/hire-flutter-developers/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/hire_flutter_developer.svg" alt="Hire Flutter Developers" style="margin-bottom: 5px;" />
</a>

<a href="https://solguruz.com/services/flutter-app-development" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/explore_our_flutter_service.svg" alt="Flutter App Development" style="margin-bottom: 5px;" />
</a>

</div>

---

## License

```text
MIT License

Copyright (c) 2025 SolGuruz LLP

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Star Us!

If you find this CLI tool helpful, please give us a star on GitHub!

**Repository:** [github.com/vikaspsolguruz/sg_cli](https://github.com/vikaspsolguruz/sg_cli)

---

**Made with ❤️ by [SolGuruz](https://solguruz.com/)**

# CLI Commands

> SG CLI command reference for the Max Architecture.

## 📦 Installation

```bash
# Activate the CLI globally
dart pub global activate sg_cli
```

## 🚀 All Commands

| Command | Description |
|---------|-------------|
| `sg help` | Show available commands |
| `sg init` | Initialize a new Max Architecture project |
| `sg create screen <name>` | Create a new screen |
| `sg create sub_screen <name> in <parent>` | Create a sub-screen inside a parent screen |
| `sg create bs <name>` | Create a bottom sheet |
| `sg create dialog <name>` | Create a dialog |
| `sg create event <name> in <screen>` | Create a BLoC event for a screen |
| `sg setup_flavors` | Setup dev/staging/prod flavors |
| `sg setup_deeplink` | Setup deep linking |
| `sg setup_firebase` | Setup Firebase (auto via FlutterFire CLI) |
| `sg setup_patrol` | Add Patrol integration testing |
| `sg setup_firebase_manual` | Setup Firebase (manual config) |

---

## 🏗️ `sg init`

Initializes a new project with the full Max Architecture boilerplate.

```bash
sg init
```

**What it does:**
- Copies the complete project structure (app, core, presentation layers)
- Sets up routing, theming, networking, state management
- Configures pubspec.yaml with all dependencies
- Replaces package names to match your project
- Runs `flutter pub get`

---

## 📱 `sg create screen <name>`

Creates a new screen with BLoC, View, State, and Event files.

```bash
sg create screen user_profile
```

**Creates:**
```
presentation/screens/user_profile/
├── logic/
│   ├── user_profile_bloc.dart
│   ├── user_profile_event.dart
│   └── user_profile_state.dart
└── view/
    └── user_profile_screen.dart
```

**Also adds:**
- Route name in `_route_names.dart`
- Route builder in `screen_routes.dart`

> ⚠️ Names must be **lowercase with underscores** only (e.g., `user_profile`, not `UserProfile`)

---

## 📄 `sg create sub_screen <name> in <parent>`

Creates a sub-screen inside an existing screen's folder.

```bash
sg create sub_screen edit_profile in user_profile
```

**Creates:**
```
presentation/screens/user_profile/sub_screens/edit_profile/
├── logic/
│   ├── edit_profile_bloc.dart
│   ├── edit_profile_event.dart
│   └── edit_profile_state.dart
└── view/
    └── edit_profile_screen.dart
```

---

## 📋 `sg create bs <name>`

Creates a bottom sheet widget.

```bash
sg create bs select_country
```

**Creates:**
```
presentation/bottom_sheets/select_country/
├── logic/
│   ├── select_country_bloc.dart
│   ├── select_country_event.dart
│   └── select_country_state.dart
└── view/
    └── select_country_bs.dart
```

**Also adds:**
- Route in `bottom_sheet_routes.dart`

---

## 💬 `sg create dialog <name>`

Creates a dialog widget.

```bash
sg create dialog confirm_delete
```

**Creates:**
```
presentation/dialogs/confirm_delete/
└── confirm_delete_dialog.dart
```

**Also adds:**
- Route in `dialog_routes.dart`

---

## ⚡ `sg create event <name> in <screen>`

Adds a new event to an existing screen's BLoC.

```bash
sg create event load_orders in user_profile
```

**Adds to `user_profile_event.dart`:**
```dart
class LoadOrders extends UserProfileEvent {}
```

**Adds handler to `user_profile_bloc.dart`:**
```dart
on<LoadOrders>(_onLoadOrders);
```

---

## 🔧 `sg setup_flavors`

Sets up build flavors for dev, staging, and production.

```bash
sg setup_flavors
```

**What it configures:**
- Android `build.gradle` flavor dimensions
- iOS schemes and configurations
- Separate entry points (`main_dev.dart`, `main_staging.dart`, `main_prod.dart`)

---

## 🔗 `sg setup_deeplink`

Configures deep linking for the app.

```bash
sg setup_deeplink
```

---

## 🔥 `sg setup_firebase`

Sets up Firebase using the FlutterFire CLI (automatic).

```bash
sg setup_firebase
```

**Prerequisites:**
- Firebase CLI installed
- FlutterFire CLI installed (`dart pub global activate flutterfire_cli`)

### Manual Firebase Setup

If automatic setup fails:

```bash
sg setup_firebase_manual
```

This copies config files manually instead of using FlutterFire.

---

## 🧪 `sg setup_patrol`

Adds Patrol integration testing. Not part of `sg init`.

```bash
sg setup_patrol
flutter pub global activate patrol_cli
patrol test
```

**What it configures:**
- `patrol_test/` with a launch test, `BasePatrolTest` and UI helpers
- `patrol` dev dependency + `patrol:` section in `pubspec.yaml`
- Android: `MainActivityTest.java`, `PatrolJUnitRunner`, Android Test Orchestrator
- iOS: `RunnerUITests` target, build phases, schemes, `Podfile`, `pod install`

Safe to run again. See [Testing](testing.md).

---

## ✅ Naming Rules

All names must follow these rules:
- **Lowercase only** — `user_profile` ✅, `UserProfile` ❌
- **Underscores for spaces** — `user_profile` ✅, `user-profile` ❌
- **No special characters** — `my_screen` ✅, `my@screen` ❌
- **No numbers at start** — `screen_1` ✅, `1_screen` ❌

## 📚 Related Docs

- [Architecture Overview](architecture-overview.md) — Where generated files go
- [Navigation](navigation.md) — How routes work
- [State Management](state-management.md) — How BLoCs are structured

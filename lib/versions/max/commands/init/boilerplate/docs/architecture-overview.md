# Architecture Overview

> This guide explains the folder structure, layers, and data flow of the Max Architecture.

## 📂 Folder Structure

```
lib/
├── _app_initializer.dart        # Runs once at startup (init storage, services)
├── main.dart                    # Entry point
│
├── app/                         # App shell — routing, navigation, settings
│   ├── app.dart                 # MaterialApp with theme, routes, localization
│   ├── app_settings.dart        # Global config (app name, base URL, etc.)
│   ├── app_state.dart           # App lifecycle (foreground/background)
│   ├── app_routes/              # Route definitions
│   │   ├── _route_names.dart    # All route name constants
│   │   ├── app_route_config.dart    # Master route map
│   │   ├── screen_routes.dart       # Screen route builders
│   │   ├── bottom_sheet_routes.dart # Bottom sheet route builders
│   │   ├── dialog_routes.dart       # Dialog route builders
│   │   ├── route_arguments.dart     # Typed argument classes
│   │   └── route_arguments_provider.dart  # Args extraction from settings
│   └── navigation/
│       ├── app_route.dart       # AppRoute model (path + builder)
│       ├── navigator.dart       # Go class — the main navigation API
│       ├── nested_navigator.dart # For tabbed/nested navigation
│       └── route_config.dart    # RouteConfig model
│
├── core/                        # Shared business logic (NOT UI)
│   ├── constants/               # Strings, regex, widget keys, static values
│   ├── data/                    # Static data (country list, current user ref)
│   ├── enums/                   # ProcessState, FolderType, etc.
│   ├── fake_models/             # Mock data for testing
│   ├── local_storage/           # SharedPreferences wrapper
│   │   ├── local_storage.dart   # Abstract interface
│   │   ├── pref_manager.dart    # Concrete implementation
│   │   └── pref_keys.dart       # Storage key constants
│   ├── localization/            # Translations system
│   ├── models/                  # Data models + ViewState models
│   │   ├── view_states/         # DataState, ListState, etc.
│   │   └── response/            # API response wrappers
│   ├── network/
│   │   └── api/                 # Dio client, interceptors, URLs, exceptions
│   ├── repositories/            # Repository classes (API call wrappers)
│   ├── services/                # External services (social auth, etc.)
│   ├── theme/
│   │   ├── styling/             # AppColors (light + dark)
│   │   └── text_style/          # AppTextStyles, InputDecorations
│   └── utils/
│       ├── bloc/                # BaseBlocObserver, BLoC utilities
│       ├── extensions/          # Dart/Flutter extensions
│       ├── state_handlers/      # ⭐ Data + List state handler helpers
│       │   ├── data/            # BasicDataHandler, FilteredDataHandler
│       │   └── list/            # BasicListHandler, FullListHandler, PaginatedListHandler
│       ├── test_utils/          # Test utilities (BasePatrolTest, etc.)
│       └── toast/               # Toast/Snackbar utilities
│
├── environments/                # Dev/Staging/Production configs
│   └── environments.dart
│
├── gen/                         # Generated assets (flutter_gen)
│
└── presentation/                # UI layer
    ├── screens/                 # Full-page screens
    │   └── <screen_name>/
    │       ├── logic/
    │       │   ├── <name>_bloc.dart
    │       │   └── <name>_event.dart
    │       └── view/
    │           ├── <name>_view.dart
    │           └── widgets/
    ├── bottom_sheets/           # Same structure as screens
    ├── dialogs/                 # Same structure as screens
    └── widgets/                 # Shared widgets
        ├── app_button/
        ├── state_widgets/       # ViewStateWidget, SliverListStateWidget
        ├── reactor/             # Reactive + Reactor widgets
        ├── text_field/
        └── ...
```

## 🏛️ The Layers

Max Architecture has **3 main layers**:

### 1. Presentation Layer (`presentation/`)

This is the **UI layer**. It only knows how to show things on screen.

- **Screens** — Full pages (each with its own BLoC + View)
- **Bottom Sheets** — Modal sheets (same structure as screens)
- **Dialogs** — Popup dialogs
- **Widgets** — Reusable UI components shared across screens

**Rule**: No API calls here. No business logic. Just emit events to BLoC and read states.

### 2. Core Layer (`core/`)

This is the **brain**. It handles:

- **Models** — Data structures (UserModel, ViewStates)
- **Repositories** — API call wrappers
- **Network** — HTTP client configuration
- **State Handlers** — Helpers that manage loading/error/success in BLoCs
- **Utils** — Extensions, validators, helpers

**Rule**: No Flutter widgets here. This layer is pure Dart logic.

### 3. App Layer (`app/`)

This is the **shell** that glues everything together:

- **Routes** — Maps screen names to widgets
- **Navigation** — The `Go` class for pushing/popping routes
- **Settings** — App-wide configuration
- **State** — App lifecycle management

## 🔄 Data Flow

Here's how data flows through the architecture:

```
User Action (tap button)
    ↓
View → adds Event to BLoC
    ↓
BLoC → calls StateHandler
    ↓
StateHandler → calls Repository method
    ↓
Repository → calls ApiClient
    ↓
ApiClient → sends HTTP request via Dio
    ↓
API Response comes back
    ↓
ApiClient → parses response into ResponseModel
    ↓
Repository → returns parsed data (or throws ApiException)
    ↓
StateHandler → updates ViewState (loading → success or error)
    ↓
BLoC → emits new state
    ↓
StateWidget → automatically rebuilds UI
    ↓
User sees the result ✅
```

## 📛 Naming Conventions

| Thing | Convention | Example |
|-------|-----------|---------|
| Screen folder | `snake_case` | `user_profile/` |
| BLoC file | `<name>_bloc.dart` | `user_profile_bloc.dart` |
| Event file | `<name>_event.dart` | `user_profile_event.dart` |
| View file | `<name>_view.dart` | `user_profile_view.dart` |
| Widget file | `snake_case.dart` | `profile_header.dart` |
| Model file | `snake_case.dart` | `user_model.dart` |
| Repository | `<name>_repository.dart` | `auth_repository.dart` |
| Route names | `camelCase` strings | `'userProfile'` |
| Constants | `camelCase` | `defaultPadding` |
| Enums | `PascalCase` | `ProcessState.loading` |

## 📏 Architecture Rules

1. **One widget per file** — Never put multiple widget classes in one file
2. **No widget methods** — Never write `Widget _buildHeader()`. Create a separate widget file instead
3. **No API calls in UI** — Always go through Repository → BLoC
4. **Handle all states** — Every screen must handle loading, error, and success states
5. **Use const constructors** — Wherever possible for performance
6. **No hardcoded strings** — Use `AppStrings` or localization
7. **No hardcoded colors** — Use `AppColors` from theme
8. **Dispose everything** — Controllers, subscriptions, streams — always dispose
9. **Use state handlers** — Don't write manual loading/error logic in BLoCs
10. **Keep BLoCs thin** — BLoCs should delegate to handlers and repositories

## 📚 Next Steps

- [State Management](state-management.md) — Understand ViewStates and ProcessState
- [State Handlers](state-handlers.md) — The core pipeline (most important doc!)
- [Navigation](navigation.md) — How routing works
- [Networking](networking.md) — API client setup

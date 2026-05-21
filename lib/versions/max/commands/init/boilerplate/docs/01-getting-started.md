# Getting Started

> Run the project, explore the folders, and understand where everything lives.

## Prerequisites

Before you start, make sure you have these installed:

| Tool | How to Check | Minimum Version |
|------|-------------|-----------------|
| Flutter SDK | `flutter --version` | 3.41.1 or higher |
| Dart SDK | `dart --version` | 3.11.0 or higher |
| Android Studio or VS Code | Open it | Latest stable |
| Xcode (Mac only) | `xcode-select --version` | Latest stable |

Run `flutter doctor` to verify everything is set up. Fix any issues it reports before continuing.

## Step 1: Open the Project

Open the project folder in your IDE (VS Code or Android Studio). You'll see something like this in the file explorer:

```
your_project/
├── lib/                    ← All your Dart code lives here
├── test/                   ← Unit and widget tests
├── integration_test/       ← Patrol integration tests
├── assets/                 ← Images, fonts, SVGs
├── docs/                   ← You're reading this right now
├── pubspec.yaml            ← Dependencies and project config
├── sg_cli.yaml             ← SG CLI configuration
└── analysis_options.yaml   ← Linting rules
```

## Step 2: Install Dependencies

Open a terminal in the project folder and run:

```bash
flutter pub get
```

This downloads all the packages the project needs. You should see it complete without errors.

## Step 3: Run the App

```bash
flutter run
```

Pick a device (emulator or physical device) and let it build. The first build takes a while — that's normal. You should see the home screen of the app.

If you get errors, check:
- Did `flutter pub get` finish successfully?
- Is your emulator running?
- Run `flutter doctor` and fix any issues

## Step 4: Explore the Folder Structure

Now let's walk through `lib/` — this is where all the action is.

### `lib/main.dart` — The Entry Point

This is where the app starts. It does two things:

```dart
Future<void> main() async {
  await initializeApp();   // Set up everything the app needs
  runApp(const MyApp());   // Start the app
}
```

### `lib/_app_initializer.dart` — What Happens at Startup

The `initializeApp()` function runs before the app shows anything. It:

1. Initializes local storage (SharedPreferences)
2. Loads app settings (theme, locale)
3. Detects the user's country
4. Loads the current user from storage (if they're logged in)
5. Sets up the BLoC observer (for debugging and analytics)
6. Initializes all routes (screens, bottom sheets, dialogs)
7. Figures out which screen to show first (login vs home)
8. Waits at least 1200ms (so the splash screen doesn't flash and disappear)

You don't need to touch this file unless you're adding a new startup step.

### `lib/app/` — The Shell

```
app/
├── app.dart                 ← The MaterialApp widget (themes, routes, localization)
├── app_settings.dart        ← Theme mode and locale management
├── app_state.dart           ← App-wide state: route registry, navigator keys, current route
├── app_routes/
│   ├── _route_names.dart    ← All route names as string constants
│   ├── app_route_config.dart    ← Base class for typed route configs
│   ├── route_arguments.dart     ← Base class for route arguments + all argument classes
│   ├── route_arguments_provider.dart  ← Singleton that holds current route's arguments
│   ├── screen_routes.dart       ← List of all screen routes
│   ├── bottom_sheet_routes.dart ← List of all bottom sheet routes
│   └── dialog_routes.dart       ← List of all dialog routes
└── navigation/
    ├── navigator.dart       ← The Go class — how you navigate between screens
    ├── app_route.dart       ← Binds a route config to its BLoC provider
    ├── nested_navigator.dart← For tabbed/nested navigation
    └── route_config.dart    ← Base class for route group files
```

**Key thing to know**: When you run `sg create screen product_list`, the CLI automatically adds entries to `_route_names.dart`, `route_arguments.dart`, and `screen_routes.dart`. You don't have to edit these files manually.

### `lib/core/` — The Brain

```
core/
├── constants/          ← App-wide values: strings, regex, widget keys, padding values
├── data/               ← Static data: country list, current logged-in user
├── enums/              ← ProcessState (loading/success/error), FolderType
├── local_storage/      ← SharedPreferences wrapper for saving data locally
├── localization/       ← Multi-language support (translations)
├── models/             ← Data classes (UserModel, etc.)
│   ├── response/       ← API response wrappers (RawResponse, NormalResponse, PaginationResponse)
│   └── view_states/    ← State models (DataState, ListState — used in BLoCs)
├── network/
│   └── api/            ← Dio HTTP client, interceptors, API URLs
├── repositories/       ← Classes that call APIs (AuthRepository, etc.)
├── services/           ← External services (Google/Apple sign-in)
├── theme/
│   ├── styling/        ← AppColors (light + dark mode), AppThemeData, InputDecorations
│   └── text_style/     ← AppTextStyles (all font sizes and weights)
└── utils/
    ├── bloc/           ← BaseBloc, BaseEvent, BaseState, BlocObserver
    ├── extensions/     ← Handy extensions on String, List, BuildContext, DateTime, etc.
    ├── state_handlers/ ← The magic: auto-manages loading/error/success for your BLoCs
    │   ├── data/       ← BasicDataHandler, FilteredDataHandler
    │   └── list/       ← BasicListHandler, PaginatedListHandler, FullListHandler
    ├── test_utils/     ← Base classes and helpers for Patrol integration tests
    └── toast/          ← Toast notification system
```

**The most important folder here is `core/utils/state_handlers/`** — this is what makes Max Architecture special. State handlers automatically manage loading spinners, error messages, and empty states for you. You'll learn about them in [Your First API Call](03-your-first-api-call.md).

### `lib/presentation/` — The Face

```
presentation/
├── screens/            ← Full-page screens
│   └── home/           ← Example: the home screen
│       ├── logic/
│       │   ├── home_bloc.dart    ← Business logic (handles events, calls APIs)
│       │   ├── home_event.dart   ← Events (things that can happen)
│       │   └── home_state.dart   ← State (data the screen shows)
│       └── view/
│           ├── home_screen.dart  ← The UI widget
│           └── widgets/          ← Screen-specific widgets
├── bottom_sheets/      ← Bottom sheet components (same structure as screens)
└── widgets/            ← Shared widgets used across multiple screens
    ├── app_button/     ← AppButton with 5 variants and 5 sizes
    ├── text_field/     ← CommonTextFormField with .email(), .password(), .search(), .phone()
    ├── otp/            ← OTP input with SMS autodetect
    ├── state_widgets/  ← Widgets that auto-show loading/error/empty/data
    ├── image_picker/   ← Image pick, preview, edit, delete flow
    ├── reactor/        ← Lightweight reactive state (alternative to BLoC for simple cases)
    └── ...             ← More: appbar, back button, auth button, toast, chips, tabs, etc.
```

**Every screen follows the same pattern**: a `logic/` folder with BLoC + events + state, and a `view/` folder with the screen widget + any screen-specific widgets.

### `lib/environments/` — Environment Config

```
environments/
└── environments.dart   ← API URLs, tokens, and deep link domains for dev/staging/production
```

This file has maps for each environment. When you build the app with a specific flavor, it picks the right URLs automatically.

## Step 5: Trace the Home Screen

Let's follow the code from `main.dart` all the way to the home screen. This will help you understand how everything connects.

1. **`main.dart`** calls `initializeApp()` then `runApp(MyApp())`

2. **`app/app.dart`** — `MyApp` is a `MaterialApp` that gets its routes from `AppState.allRoutesForMaterialApp`. This is a map of route names → screen builders

3. **`app/app_state.dart`** — `AppState.initializeRoutes()` collects all routes from `ScreenRoutes`, `BottomSheetRoutes`, and `DialogRoutes`

4. **`app/app_routes/screen_routes.dart`** — Contains a `HomeRoute` entry that maps to the home screen's BLoC and widget

5. **`presentation/screens/home/logic/home_bloc.dart`** — The BLoC that handles home screen logic

6. **`presentation/screens/home/view/home_screen.dart`** — The widget that shows the home screen UI

When the app starts, `prepareInitialRoute()` decides whether to show the login screen or the home screen based on whether a user is logged in.

## Step 6: Find Where Things Are Defined

Here's a quick reference for "where do I find X?":

| I Need To Find... | Look In... |
|-------------------|------------|
| Colors | `lib/core/theme/styling/app_colors.dart` |
| Text styles (fonts) | `lib/core/theme/text_style/app_text_styles.dart` |
| API base URL | `lib/environments/environments.dart` |
| Route names | `lib/app/app_routes/_route_names.dart` |
| Reusable widgets | `lib/presentation/widgets/` |
| Validators (email, phone, etc.) | `lib/core/utils/validators.dart` |
| String constants | `lib/core/constants/app_strings.dart` |
| Padding/margin values | `lib/core/constants/constants.dart` |
| The logged-in user | `lib/core/data/current_user.dart` |
| Local storage keys | `lib/core/local_storage/pref_keys.dart` |

## Common Mistakes

**"I edited a file in `gen/` and my changes disappeared"**
Files in `lib/gen/` are auto-generated (asset references). Don't edit them manually. They get regenerated when you run the asset generator.

**"I used a relative import and got a lint error"**
Max Architecture enforces `always_use_package_imports`. Always import like this:

```dart
// CORRECT
import 'package:your_project/core/models/user_model.dart';

// WRONG — will cause a lint error
import '../../../core/models/user_model.dart';
```

**"I don't know what `max_arch` means in the imports"**
When the project was first created with `sg init`, the CLI replaced all `package:max_arch` references with your actual project name. If you see `max_arch` somewhere, it's the placeholder name used in the boilerplate template.

---

## What to Read Next

Go to **[Your First Screen](02-your-first-screen.md)** — you'll create a screen, understand what files get generated, and navigate to it.

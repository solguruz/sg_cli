# App Settings & Initialization

> How the app bootstraps and manages global UI state (theme, locale).

## 🏗️ File Structure

```
app/
├── app_settings.dart    # Global UI state (theme + locale) via ValueNotifiers
├── app_state.dart       # Route registry, navigator keys, current route info
├── app.dart             # MyApp widget — MaterialApp with ValueListenableBuilder
lib/
├── _app_initializer.dart  # Bootstrap sequence (called before runApp)
├── main.dart              # Entry point
```

## 🚀 App Initialization

The app boots via [`initializeApp()`](../lib/_app_initializer.dart) before `runApp()`:

```dart
// main.dart
void main() async {
  await initializeApp();
  runApp(const MyApp());
}
```

### Bootstrap sequence:

```dart
Future<void> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalStorage.initialize();     // 1. SharedPreferences ready
  AppSettings.init();                  // 2. Load saved theme + locale
  deviceCountry = LocalStorage.getDeviceCountry() ?? await getDeviceCountry();
  currentUser = LocalStorage.getCurrentUser();

  Bloc.observer = MyBlocObserver();    // 3. BLoC debugging

  AppState.initializeRoutes();         // 4. Register all routes
  prepareInitialRoute();               // 5. Determine start screen
}
```

> The function also enforces a minimum 1200ms splash screen duration.

## ⚙️ AppSettings

[`AppSettings`](../lib/app/app_settings.dart) is a **static class** managing global UI state through `ValueNotifier`s — no BLoC, no Provider, just lightweight notifiers.

### Internal state:

| Notifier | Type | Default |
|----------|------|---------|
| `_themeMode` | `ValueNotifier<ThemeMode>` | `ThemeMode.system` |
| `_locale` | `ValueNotifier<Locale>` | First locale in `Translations.currentLocales` |
| `_uiSettings` | `ValueNotifier<({ThemeMode, Locale})>` | Combined record of both |

### Public API:

```dart
// Read current values
AppSettings.themeMode.value    // ThemeMode.dark
AppSettings.locale.value       // Locale('en')
AppSettings.uiSettings         // Combined ValueNotifier for MaterialApp

// Change theme
AppSettings.setLightTheme();
AppSettings.setDarkTheme();
AppSettings.setSystemTheme();
AppSettings.changeTheme(ThemeMode.dark);

// Change locale
AppSettings.changeLocale(Locale('es'));
```

### How changes propagate:

```
AppSettings.changeTheme(ThemeMode.dark)
  → Updates _themeMode ValueNotifier
  → Persists to LocalStorage.setThemeMode()
  → Updates combined _uiSettings notifier
  → MyApp's ValueListenableBuilder rebuilds MaterialApp
```

### Initialization:

`AppSettings.init()` loads persisted settings from `LocalStorage`:

```dart
static void init() {
  _themeMode.value = LocalStorage.getThemeMode();  // defaults to ThemeMode.system

  final localeCode = LocalStorage.getLocale();
  if (localeCode != null) {
    _locale.value = Locale(localeCode);
  }
  _updateSettings();
}
```

## 🏠 MyApp Widget

[`MyApp`](../lib/app/app.dart) uses a single `ValueListenableBuilder` on `AppSettings.uiSettings` to rebuild whenever theme or locale changes:

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<({ThemeMode themeMode, Locale locale})>(
      valueListenable: AppSettings.uiSettings,
      builder: (_, uiSettings, _) {
        return MaterialApp(
          // Theme
          theme: AppThemes.light(),
          darkTheme: AppThemes.dark(),
          themeMode: uiSettings.themeMode,

          // Localization
          locale: uiSettings.locale,
          supportedLocales: Translations.currentLocales,
          localizationsDelegates: Translations.delegates,
          localeResolutionCallback: Translations.resolveLocale,

          // Navigation
          navigatorKey: AppState.rootNavigatorKey,
          initialRoute: Routes.initialRoute,
          routes: AppState.allRoutesForMaterialApp,
          navigatorObservers: [AppState.navigationObserver],
        );
      },
    );
  }
}
```

> **Why a record type?** Using `({ThemeMode themeMode, Locale locale})` ensures a **single** `ValueListenableBuilder` handles both theme and locale changes, avoiding nested builders.

## 🗺️ AppState

[`AppState`](../lib/app/app_state.dart) is a static class managing routing and navigation infrastructure:

### What it holds:

| Property | Purpose |
|----------|---------|
| `routes` | List of all `AppRoute` objects |
| `allRoutesForMaterialApp` | `Map<String, WidgetBuilder>` for `MaterialApp.routes` |
| `rootNavigatorKey` | `GlobalKey<NavigatorState>` for root navigator |
| `mainPageNavigatorKey` | `GlobalKey<NavigatorState>` for nested navigation |
| `scaffoldMessengerKey` | `GlobalKey<ScaffoldMessengerState>` for snackbars |
| `appContext` | Root `BuildContext` (set in `MaterialApp.builder`) |
| `colors` | Auto-selects `AppColors.light()` or `AppColors.dark()` |

### Route initialization:

```dart
static void initializeRoutes() {
  routes = [
    ...ScreenRoutes.instance.routes(),
    ...BottomSheetRoutes.instance.routes(),
    ...DialogRoutes.instance.routes(),
  ];
  for (final route in routes) {
    allRoutesForMaterialApp[route.name] = (context) => route.blocProvider;
  }
}
```

### Accessing route arguments:

```dart
// Get current route's typed arguments
final args = AppState.currentTypedArguments<ProfileArguments>();

// Get current route name
final routeName = AppState.currentRouteName;
```

## ✅ Quick Reference

### Change theme from a settings screen:

```dart
// In a BLoC or directly from UI
AppSettings.setDarkTheme();
```

### Change language from a settings screen:

```dart
AppSettings.changeLocale(Locale('es'));
```

### Access adaptive colors anywhere:

```dart
final colors = AppState.colors;  // Auto light/dark
Container(color: colors.bgPrimary);
```

### Check current theme/locale:

```dart
final isDark = AppSettings.themeMode.value == ThemeMode.dark;
final currentLang = AppSettings.locale.value.languageCode;
```

## 📚 Related Docs

- [Theming](theming.md) — Color palettes, text styles, ThemeData configuration
- [Localization](localization.md) — Adding languages, translation system
- [Local Storage](local-storage.md) — Persistence layer used by AppSettings
- [Navigation](navigation.md) — Route system managed by AppState
- [Architecture Overview](architecture-overview.md) — Where these files live

# Localization

> How multi-language support works in Max Architecture.

## 🏗️ File Structure

```
core/
├── constants/
│   └── app_strings.dart         # String key constants (static const)
└── localization/
    ├── translations.dart        # Translation engine + delegates
    └── locales/
        └── english.dart         # English translations (part file)
```

## 📝 How It Works

The localization system has three layers:

1. **`AppStrings`** — Static `const` string constants. Each constant's value is the lookup key (e.g., `static const String orderPlaced = 'orderPlaced'`). Use `AppStrings.orderPlaced.tr` in widgets to get the translated text.
2. **`Translations`** — Looks up the key in the current locale's map
3. **Locale files** — `part of` files containing `const Map<String, String>` data

### The flow:

```
AppStrings.welcomeMessage.tr
  → Translations.translate('welcomeMessage')
    → _translationsData[AppSettings.locale.value.languageCode]['welcomeMessage']
      → "Welcome back!"
```

> The current locale comes from `AppSettings.locale`, which is a `ValueNotifier<Locale>`.

## 📄 Adding Translations

### Step 1: Add string key to `AppStrings`

```dart
// In core/constants/app_strings.dart
class AppStrings {
  // Existing keys...
  static const String orderPlaced = 'orderPlaced';
}
```

`AppStrings.orderPlaced` is a constant whose value is the string `'orderPlaced'`. That string is the key used to look up the translated text. It is NOT the translated text itself — it is just a named constant for the key.

### Step 2: Add the value in locale files

```dart
// In core/localization/locales/english.dart
part of '../translations.dart';

const _english = <String, String>{
  // Existing entries...
  // AppStrings.orderPlaced resolves to 'orderPlaced' — the key, not the translation
  AppStrings.orderPlaced: 'Order placed successfully!',
};
```

> **Note:** Locale files use the `part of` directive. The map is `const` and private (`_english`).

### Step 3: Use in widgets

```dart
Text(AppStrings.orderPlaced.tr)
```

## 🌍 Adding a New Language

### Step 1: Create a new locale file

```dart
// In core/localization/locales/spanish.dart
part of '../translations.dart';

const _spanish = <String, String>{
  // AppStrings.somethingWentWrong resolves to 'somethingWentWrong' (the key constant)
  AppStrings.somethingWentWrong: 'Algo salió mal',
  AppStrings.noDataFound: 'No se encontraron datos',
  AppStrings.orderPlaced: '¡Pedido realizado con éxito!',
  // ... all keys must be present
};
```

### Step 2: Register in `translations.dart`

```dart
// In core/localization/translations.dart
part 'locales/english.dart';
part 'locales/spanish.dart';  // Add part directive

final Map<String, Map<String, String>> _translationsData = {
  'en': _english,
  'es': _spanish,  // Register the map
};
```

### Step 3: Switch language at runtime

```dart
// Use AppSettings — NOT Translations directly
AppSettings.changeLocale(Locale('es'));
```

This automatically:
- Updates `AppSettings.locale` ValueNotifier
- Persists to `LocalStorage`
- Rebuilds `MaterialApp` via `ValueListenableBuilder`

> ⚠️ `changeLocale` validates the locale exists in `_translationsData` and isn't already active. Invalid locales are rejected with a console warning.

## 🔄 How MaterialApp Reacts

[`MyApp`](../lib/app/app.dart) listens to `AppSettings.uiSettings` and automatically applies locale changes:

```dart
ValueListenableBuilder<({ThemeMode themeMode, Locale locale})>(
  valueListenable: AppSettings.uiSettings,
  builder: (_, uiSettings, _) {
    return MaterialApp(
      locale: uiSettings.locale,
      supportedLocales: Translations.currentLocales,
      localizationsDelegates: Translations.delegates,
      localeResolutionCallback: Translations.resolveLocale,
    );
  },
);
```

## 🔡 String Interpolation

For dynamic strings, use placeholder replacement:

```dart
// In locale file
AppStrings.mustBeAtLeastNCharacters: 'must be at least {No} characters long',

// In AppStrings
static String mustBeAtLeast(int n) =>
    _translate(mustBeAtLeastNCharacters).replaceAll('{No}', n.toString());
```

## ✅ Best Practices

1. **Never hardcode strings in UI** — Always use `AppStrings`
2. **Use `AppStrings` constants as keys** — e.g., `AppStrings.orderPlaced: 'Order placed'` in locale maps
3. **Add all keys to all locale files** — Missing keys fall back to English, then show the raw key
4. **Switch locale via `AppSettings`** — Never call `Translations` methods directly for locale changes
5. **Keep keys descriptive** — `login_email_label` not `label_1`

## 📚 Related Docs

- [Architecture Overview](architecture-overview.md) — Where localization files live
- [Theming](theming.md) — Theme switching (also via `AppSettings`)

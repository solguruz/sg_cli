# Theming

> How to use colors, text styles, and themes in Max Architecture.

## File Structure

```
core/theme/
├── styling/
│   ├── app_colors.dart         # Color palette (light + dark)
│   ├── app_theme_data.dart     # ThemeData for MaterialApp
│   └── input_decorations.dart  # TextFormField styling
└── text_style/
    └── app_text_styles.dart    # Typography system
```

## How to Use Colors

There are two ways to access colors, depending on whether you have `BuildContext` or not:

### With BuildContext (inside widgets) — use `context.colors`

```dart
// Inside any widget's build method:
Container(
  color: context.colors.bgBrandDefault,
  child: Text(
    AppStrings.hello.tr,
    style: AppTextStyles.p1Regular.withColor(context.colors.textBrandPrimary),
  ),
)
```

`context.colors` returns the correct `AppColors` instance (light or dark) based on the current theme mode. This is the preferred way — use it whenever you have context.

### Without BuildContext — use `AppState.colors`

```dart
// Inside a BLoC, utility function, or anywhere without context:
final primaryColor = AppState.colors.textBrandPrimary;
final bgColor = AppState.colors.bgBrandDefault;
```

`AppState.colors` reads from the stored `appContext` and returns the correct light/dark colors. Use this when you don't have access to `BuildContext`.

### How it works under the hood

```dart
// In build_context_ext.dart — the context extension:
AppColors get colors => isDarkMode ? AppColors.dark() : AppColors.light();

// In app_state.dart — the static accessor:
static AppColors get colors => appContext.isDarkMode ? AppColors.dark() : AppColors.light();
```

Both do the same thing — check the current brightness and return the right color set. Never call `AppColors.light()` or `AppColors.dark()` directly in your code.

## AppColors — The Color System

`AppColors` provides all your app's colors organized by **context** (text, background, icon, stroke) and **palette** (Brand, Secondary, Green, Yellow, Red, Neutral).

**File location:** `lib/core/theme/styling/app_colors.dart`

### Color naming pattern

Every color follows this pattern: `{context}{Palette}{Variant}`

```
context.colors.textBrandPrimary
               │    │     │
               │    │     └── Variant: Primary, Secondary, Disable, Light
               │    └──────── Palette: Brand, Secondary, Warning, Success, Error, Neutral
               └───────────── Context: text, bg, icon, stroke
```

### Text colors

| Color | What to use it for |
|-------|--------------------|
| `textBrandPrimary` | Primary text in brand color |
| `textBrandSecondary` | Secondary text in brand color |
| `textNeutralPrimary` | Main body text (most common) |
| `textNeutralSecondary` | Subtitle, hint text |
| `textNeutralDisable` | Disabled text |
| `textSuccessPrimary` | Success messages |
| `textErrorPrimary` | Error messages |
| `textWarningPrimary` | Warning messages |
| `textNeutralWhite` | White text (on dark backgrounds) |

### Background colors

| Color | What to use it for |
|-------|--------------------|
| `bgBrandDefault` | Primary action backgrounds (buttons, badges) |
| `bgBrandHover` | Hover state |
| `bgBrandPressed` | Pressed state |
| `bgBrandDisabled` | Disabled state |
| `bgBrandLight50` | Light brand tint (cards, chips) |
| `bgBrandLight100` | Medium brand tint |
| `bgBrandLight200` | Subtle brand tint |
| `bgNeutralDefault` | Default surface background |
| `bgErrorDefault` | Error background |
| `bgSuccessDefault` | Success background |

Same pattern for `Secondary`, `Warning`, `Success`, `Error`, `Neutral` palettes.

### Icon and stroke colors

Same naming pattern:
```dart
context.colors.iconBrandPrimary     // brand-colored icon
context.colors.iconNeutralPrimary   // standard icon color
context.colors.strokeBrandDefault   // brand-colored border
context.colors.strokeNeutralDefault // standard border color
```

### Shades (direct palette access)

Each palette also has raw shades from 50 to 950:
```dart
context.colors.brand.shade500       // raw brand color
context.colors.neutral.shade100     // light gray
context.colors.shadesWhite          // pure white (flips to black in dark mode)
context.colors.shadesBlack          // pure black (flips to white in dark mode)
```

## How to Use Text Styles

Text styles are static constants on `AppTextStyles`. They don't depend on theme mode — they're the same in light and dark.

**File location:** `lib/core/theme/text_style/app_text_styles.dart`

### Naming pattern

```
AppTextStyles.{size}{Weight}

Examples:
AppTextStyles.h1Bold          // Heading 1, Bold
AppTextStyles.p2Regular       // Paragraph 2, Regular
AppTextStyles.c1Medium        // Caption 1, Medium
```

### Available sizes

| Category | Sizes | Font Size |
|----------|-------|-----------|
| Headings | h1, h2, h3, h4, h5, h6 | 40, 36, 32, 28, 24, 20 |
| Paragraphs | p1, p2, p3, p4 | 18, 16, 14, 12 |
| Captions | c1, c2 | 10, 8 |

### Available weights

Each size has 5 weights: `Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`

Plus italic variants: `h1RegularItalic`, `p2BoldItalic`, etc.

### Usage

```dart
// Just the text style
Text(AppStrings.welcomeBack.tr, style: AppTextStyles.h3SemiBold)

// Text style with a specific color
Text(
  AppStrings.subtitle.tr,
  style: AppTextStyles.p2Regular.withColor(context.colors.textNeutralSecondary),
)

// Text style with underline
Text(
  AppStrings.termsAndConditions.tr,
  style: AppTextStyles.p3Medium.withDecoration(TextDecoration.underline),
)

// Combine both
Text(
  AppStrings.error.tr,
  style: AppTextStyles.p2SemiBold
    .withColor(context.colors.textErrorPrimary)
    .withDecoration(TextDecoration.lineThrough),
)
```

### Extensions

| Extension | What it does |
|-----------|-------------|
| `.withColor(Color)` | Returns a copy with the given color |
| `.withDecoration(TextDecoration)` | Returns a copy with underline, strikethrough, etc. |

**Important:** `AppTextStyles` uses the **Inter** variable font with `FontVariation('wght', weight)`. The font files are at `assets/fonts/inter/`.

## AppThemeData

Configures the `ThemeData` for the entire app.

**File location:** `lib/core/theme/styling/app_theme_data.dart`

```dart
// In app.dart — both themes are provided
MaterialApp(
  theme: AppThemes.light(),
  darkTheme: AppThemes.dark(),
  themeMode: uiSettings.themeMode,  // From AppSettings
)
```

### What it configures:
- App bar — background color, elevation
- Bottom sheet — background, shape
- Input decoration — default field styling
- Tab bar — indicator, label colors
- Page transitions — Cupertino-style on all platforms
- Color scheme — from brand palette

## Switching Themes at Runtime

Use `AppSettings` to change the theme — it persists and rebuilds the UI automatically:

```dart
// In a BLoC event handler:
AppSettings.setLightTheme();
AppSettings.setDarkTheme();
AppSettings.setSystemTheme();

// Or with explicit ThemeMode
AppSettings.changeTheme(ThemeMode.dark);
```

How it works:
1. `AppSettings.changeTheme()` updates the `ValueNotifier`
2. Saves the choice to `LocalStorage.setThemeMode()`
3. `MyApp`'s `ValueListenableBuilder` rebuilds `MaterialApp` with the new `themeMode`
4. On next app start, `AppSettings.init()` reads the saved theme from `LocalStorage`

## InputDecorations

Standard text field styling helpers:

**File location:** `lib/core/theme/styling/input_decorations.dart`

```dart
TextFormField(
  decoration: InputDecorations.denseDecoration(context),
)
```

Automatically adapts to light/dark mode.

## Adding New Colors

### Step 1: Add a getter to `AppColors`

```dart
// In app_colors.dart
Color get bgWarningLight => isDarkMode ? yellow.shade800 : yellow.shade50;
```

### Step 2: Use it

```dart
Container(color: context.colors.bgWarningLight)
```

The `isDarkMode` check inside the getter handles light/dark automatically.

## Adding New Text Styles

```dart
// In app_text_styles.dart
static TextStyle h1Thin = const TextStyle(
  fontFamily: 'Inter',
  fontSize: 48,
  fontVariations: [FontVariation('wght', 100)],
);
```

## Common Mistakes

**"I'm calling `AppColors.light()` or `AppColors.dark()` directly"**
Never access `AppColors` directly. Always use `context.colors` (in widgets) or `AppState.colors` (without context). These automatically pick light or dark based on the current theme.

```dart
// WRONG
Container(color: AppColors.light().bgBrandDefault)

// CORRECT — in a widget
Container(color: context.colors.bgBrandDefault)

// CORRECT — without context (BLoC, utility)
Container(color: AppState.colors.bgBrandDefault)
```

**"I'm hardcoding colors"**
Never use raw `Color(0xFF...)` or `Colors.red` in your widgets. Always use `context.colors.xxx` — it handles dark mode automatically.

**"I'm using `Theme.of(context).textTheme` instead of `AppTextStyles`"**
Use `AppTextStyles` directly — it's our design system. Flutter's built-in `textTheme` is not configured to match our typography.

```dart
// WRONG
style: Theme.of(context).textTheme.headlineMedium

// CORRECT
style: AppTextStyles.h3SemiBold
```

## Related Docs

- [Architecture Overview](architecture-overview.md) — Where theme files live
- [Localization](localization.md) — Language switching (also via `AppSettings`)
- [Widgets](widgets.md) — Pre-built widgets that use these styles

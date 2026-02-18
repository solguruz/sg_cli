# Theming

> How colors, text styles, and themes work in Max Architecture.

## 🏗️ File Structure

```
core/theme/
├── styling/
│   ├── app_colors.dart         # Color palette (light + dark)
│   ├── app_theme_data.dart     # ThemeData for MaterialApp
│   └── input_decorations.dart  # TextFormField styling
└── text_style/
    └── app_text_styles.dart    # Typography system
```

## 🎨 AppColors

`AppColors` provides all your app's colors with automatic light/dark mode support.

### How it works:

```dart
// Get colors based on current brightness
final colors = AppColors.light();  // or AppColors.dark()

// Use semantic color names
colors.textPrimary;
colors.textSecondary;
colors.bgPrimary;
colors.bgSecondary;
colors.strokePrimary;
colors.iconPrimary;
colors.bgError;
colors.textSuccess;
```

### The color palette:

The app uses three `MaterialColor` palettes with shades 50-950:

| Palette     | Purpose               |
|-------------|----------------------|
| `brand`     | Primary brand color   |
| `secondary` | Accent/secondary      |
| `neutral`   | Grays, text, borders  |

Each palette has shades: `50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950`

```dart
// Access shade directly
brand.shade500;
neutral.shade100;
secondary.shade700;
```

### Customizing the brand color:

To change your app's primary color, update the `brand` MaterialColor in `app_colors.dart`:

```dart
final MaterialColor brand = MaterialColor(
  0xFF2563EB, // Your primary color (shade 500)
  {
    50: Color(0xFFEFF6FF),
    100: Color(0xFFDBEAFE),
    200: Color(0xFFBFDBFE),
    300: Color(0xFF93C5FD),
    400: Color(0xFF60A5FA),
    500: Color(0xFF2563EB),  // Base
    600: Color(0xFF1D4ED8),
    700: Color(0xFF1E40AF),
    800: Color(0xFF1E3A8A),
    900: Color(0xFF1E3A5F),
    950: Color(0xFF172554),
  },
);
```

> 💡 **Tip:** Use [Tailwind CSS colors](https://tailwindcss.com/docs/colors) for ready-made palettes.

## 📝 AppTextStyles

A complete typography system using the **Inter** variable font.

### Text style categories:

| Category | Sizes  | Usage           |
|----------|--------|-----------------|
| **h1-h6** | Large → Small | Headings       |
| **p1-p4** | Large → Small | Body/paragraph |
| **c1-c2** | Small         | Captions       |

### Weight variants:

Each size has weight variants: `Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`

```dart
// Usage
Text('Hello', style: AppTextStyles.h3SemiBold);
Text('Body text', style: AppTextStyles.p2Regular);
Text('Caption', style: AppTextStyles.c1Medium);
```

### Changing text color:

Use the `AppTextStyleExtension`:

```dart
// Apply color to any text style
Text(
  'Colored heading',
  style: AppTextStyles.h3SemiBold.withColor(AppColors.light().textPrimary),
);
```

### The font:

The boilerplate uses **Inter** (variable font), located at `assets/fonts/inter/`.

To change the font, replace the `.ttf` files in that folder and update `pubspec.yaml`:

```yaml
fonts:
  - family: Inter
    fonts:
      - asset: assets/fonts/your_font/YourFont-Variable.ttf
```

## 🎭 AppThemeData

Configures the `ThemeData` for the entire app:

```dart
// In app.dart — controlled by AppSettings.uiSettings
MaterialApp(
  theme: AppThemes.light(),
  darkTheme: AppThemes.dark(),
  themeMode: uiSettings.themeMode,  // From AppSettings
)
```

### What it configures:

- **App bar** — Background color, elevation
- **Bottom sheet** — Background, shape
- **Input decoration** — Default field styling
- **Tab bar** — Indicator, label colors
- **Page transitions** — Cupertino-style on all platforms
- **Color scheme** — From brand palette

## 🔄 Switching Themes at Runtime

Use `AppSettings` to change the theme — it automatically persists and rebuilds the UI:

```dart
// Quick access methods
AppSettings.setLightTheme();
AppSettings.setDarkTheme();
AppSettings.setSystemTheme();

// Or with explicit ThemeMode
AppSettings.changeTheme(ThemeMode.dark);
```

### How it works under the hood:

1. `AppSettings.changeTheme()` updates the `_themeMode` `ValueNotifier`
2. Persists the choice to `LocalStorage.setThemeMode()`
3. Updates the combined `_uiSettings` notifier
4. `MyApp`'s `ValueListenableBuilder` rebuilds `MaterialApp` with the new `themeMode`

> On app restart, `AppSettings.init()` reads the saved theme from `LocalStorage.getThemeMode()` (defaults to `ThemeMode.system`).

## 🎨 InputDecorations

Standard input field styling:

```dart
// Use in TextFormField
TextFormField(
  decoration: InputDecorations.denseDecoration(context),
)
```

Automatically adapts to light/dark mode.

## 📝 Adding New Colors

### Step 1: Add to AppColors

```dart
// In app_colors.dart, add a getter:
Color get bgWarning => isDarkMode ? Colors.orange.shade900 : Colors.orange.shade50;
```

### Step 2: Use it

```dart
Container(
  color: AppColors.light().bgWarning,
)
```

## 📝 Adding New Text Styles

```dart
// In app_text_styles.dart, add:
static TextStyle h1Thin = TextStyle(
  fontFamily: 'Inter',
  fontSize: 48,
  fontVariations: [FontVariation('wght', 100)],
);
```

## 📚 Related Docs

- [Architecture Overview](architecture-overview.md) — Where theme files live
- [Localization](localization.md) — Language switching (also via `AppSettings`)
- [Widgets](widgets.md) — Pre-built widgets that use these styles

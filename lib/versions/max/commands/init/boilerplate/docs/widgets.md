# Widgets

> Pre-built widget catalog with usage examples — all constructors and parameters verified against source code.

## 📂 Widget Directory

```
presentation/widgets/
├── app_button/                    # Multi-variant button + controller
├── text_field/                    # Text input with validation
├── otp/                          # OTP input + timer + controller
├── animated_tab_buttons/          # Segmented tab selector
├── app_icons/                     # SVG icon wrapper
├── image_picker/                  # Image upload combo
├── state_widgets/                 # ViewState auto-switching widgets
├── reactor/                       # Cross-BLoC state sync
├── appbar.dart                    # Custom app bar
├── auth_button.dart               # Social auth button
├── back_button.dart               # Back navigation button
├── blur_container.dart            # Frosted glass effect
├── common_checkbox_tile.dart      # Checkbox list tile
├── common_choice_chips.dart       # Single-select chips
├── common_dropdown_widget.dart    # Dropdown selector
├── common_form_label.dart         # Form field label
├── common_sliver_appbar.dart      # Sliver-compatible app bar
├── common_switch_list_tile.dart   # Switch toggle tile
├── dialog_wrapper.dart            # Animated dialog container
├── empty_view.dart                # Empty state placeholder
├── error_view.dart                # Error state placeholder
├── loader.dart                    # Loading spinner
└── tapper.dart                    # Clickable wrapper
```

---

## 🔘 AppButton

A versatile button with five visual variants, built-in loading/disabled state via `AppButtonController`, and icon support.

### Variants

| Variant     | Factory              | Appearance                          |
|-------------|----------------------|-------------------------------------|
| `primary`   | `AppButton.primary`  | Solid brand color background        |
| `secondary` | `AppButton.secondary`| Soft-fill brand tint                |
| `outline`   | `AppButton.outline`  | White background with border        |
| `ghost`     | `AppButton.ghost`    | Transparent background              |
| `link`      | `AppButton.link`     | Transparent with underlined text    |

### Sizes

| Size | Enum           | Height |
|------|----------------|--------|
| XS   | `ButtonSize.xs`| 30     |
| S    | `ButtonSize.s` | 36     |
| M    | `ButtonSize.m` | 40 (default) |
| L    | `ButtonSize.l` | 46     |
| XL   | `ButtonSize.xl`| 56     |

### Basic usage

```dart
// Primary (default variant)
AppButton.primary(
  label: 'Submit',
  onPressed: () => handleSubmit(),
)

// Outline variant
AppButton.outline(
  label: 'Cancel',
  onPressed: () => context.pop(),
)

// Link variant
AppButton.link(
  label: 'Learn More',
  onPressed: () {},
)

// Full-width button
AppButton.primary(
  label: 'Continue',
  onPressed: () {},
  fillWidth: true,
  size: ButtonSize.xl,
)
```

### With loading state

```dart
final _buttonController = AppButtonController();

AppButton.primary(
  label: 'Save',
  controller: _buttonController,
  onPressed: () async {
    _buttonController.startLoading();
    await saveData();
    _buttonController.stopLoading();
  },
)
```

`AppButtonController` extends `ChangeNotifier` with:
- `startLoading()` / `stopLoading()` — shows spinner, disables tap
- `disable()` / `enable()` — disables/enables without spinner
- `isLoading` / `isDisabled` — current state getters

### With icons

```dart
// Left icon (SVG path or IconData)
AppButton.withLeftIcon(
  label: 'Add Item',
  iconData: Icons.add,
  onPressed: () {},
)

// Right icon
AppButton.withRightIcon(
  label: 'Next',
  iconData: Icons.arrow_forward,
  variant: ButtonVariant.outline,
  onPressed: () {},
)

// Icon-only button
AppButton.icon(
  iconData: Icons.close,
  onPressed: () {},
  variant: ButtonVariant.ghost,
)
```

### Destructive mode

Any variant supports `isDestructive: true` to switch to error-colored styling:

```dart
AppButton.primary(
  label: 'Delete Account',
  isDestructive: true,
  onPressed: () => deleteAccount(),
)
```

### Direct constructor (full control)

```dart
AppButton(
  label: 'Custom',
  onPressed: () {},
  variant: ButtonVariant.outline,
  size: ButtonSize.l,
  fillWidth: true,
  bgColor: Colors.amber,
  foregroundColor: Colors.black,
  borderColor: Colors.amber.shade700,
  radius: 24,
  elevation: 2,
)
```

---

## ✏️ CommonTextFormField

Feature-rich text input with built-in validation, password toggle, phone country picker, and search clear button. Uses `TextFieldController` (not a raw `TextEditingController`).

### TextFieldController

```dart
final emailController = TextFieldController();

// Access value
emailController.text;

// Check validation
emailController.isValid;
emailController.validationError;

// Clear
emailController.clear();

// Dispose when done
emailController.dispose();
```

### Basic usage

```dart
CommonTextFormField(
  textFieldController: emailController,
  labelText: 'Full Name',
  hintText: 'Enter your name',
  isRequired: true,
)
```

### Named constructors

```dart
// Email field — auto-sets keyboard type, validator, prefix icon, autofill hints
CommonTextFormField.email(
  textFieldController: emailController,
  labelText: 'Email',
)

// Password field — auto-adds eye toggle, obscure text, lock icon
CommonTextFormField.password(
  textFieldController: passwordController,
  labelText: 'Password',
)

// Phone field — shows country code picker prefix, auto-formats
CommonTextFormField.phone(
  textFieldController: phoneController,
  labelText: 'Phone Number',
  onSelectCountry: (country) => selectedCountry = country,
)

// Search field — search icon prefix, clear (×) suffix, search action
CommonTextFormField.search(
  textFieldController: searchController,
  hintText: 'Search...',
  onChanged: (val) => filterResults(val),
)
```

### Key parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `textFieldController` | `TextFieldController` | **Required** — wraps controller + focus + validation key |
| `labelText` | `String?` | Label shown above the field |
| `hintText` | `String?` | Placeholder text (defaults to `labelText`) |
| `isRequired` | `bool` | Adds asterisk to label + required validation |
| `validator` | `String? Function(String?)?` | Custom validation function |
| `onChanged` | `void Function(String)?` | Value change callback |
| `prefixIconData` | `IconData?` | Icon before the text |
| `suffixIconData` | `IconData?` | Icon after the text |
| `prefixIcon` | `Widget?` | Custom prefix widget |
| `suffixIcon` | `Widget?` | Custom suffix widget |
| `maxLength` | `int?` | Character limit |
| `maxLines` | `int?` | Multi-line support (default: 1) |
| `enabled` | `bool` | Enable/disable field |
| `isCustomError` | `bool` | Shows `PasswordErrorWidget` below |
| `autoValidate` | `bool` | Always validate mode |

---

## 🔢 OTP Widgets

A complete OTP verification flow driven by a single `OtpController`.

### OtpController

```dart
final otpController = OtpController(
  otpLength: 6,            // Number of digits (default: 6)
  timerDuration: 60,        // Countdown seconds (default: 60)
  autoStartTimer: true,     // Start timer on creation (default: true)
  onCompleted: (code) => verifyOtp(code),
  onResendTap: () => requestNewCode(),
  onTimerEnd: () => showExpiredMessage(),
);
```

**Controller properties:**
- `otp` — current OTP string
- `isValid` — true when `otp.length == otpLength`
- `state` — `OtpState.idle`, `.countdown`, or `.expired`
- `remainingSeconds` / `formatTime()` — timer state
- `canResend` — true when `idle` or `expired`
- `isLoading` / `errorMessage` — loading/error state

**Controller methods:**
- `startTimer()` / `resend()` — timer control
- `setError(message)` / `clearError()` — error management
- `startLoading()` / `stopLoading()` — loading state
- `clear()` — reset OTP input

### OtpInputWidget

Renders the pin code input boxes:

```dart
OtpInputWidget(
  controller: otpController,
  obscureText: false,    // Hide digits (default: false)
  showCursor: true,      // Show blinking cursor (default: true)
  readOnly: false,       // Disable input (default: false)
)
```

### OtpResendWidget

Shows countdown timer or resend button:

```dart
OtpResendWidget(
  controller: otpController,
  timerPrefix: 'Resend code in',    // Text before countdown
  resendText: 'Resend Code',        // Button label
)
```

Custom builders for full control:

```dart
OtpResendWidget(
  controller: otpController,
  timerBuilder: (context, remainingSeconds, formattedTime) {
    return Text('Code expires in $formattedTime');
  },
  resendButtonBuilder: (context, onTap, enabled) {
    return TextButton(
      onPressed: enabled ? onTap : null,
      child: Text('Send again'),
    );
  },
)
```

---

## 👆 Tapper

A lightweight clickable wrapper with optional Material ink effect:

```dart
// Simple tap (no splash)
Tapper(
  onTap: () => handleTap(),
  child: Text('Tap me'),
)

// With decoration (adds Material ink splash)
Tapper(
  onTap: () => handleTap(),
  padding: EdgeInsets.all(16),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: Colors.grey),
  ),
  child: Text('Styled tap target'),
)
```

---

## 📸 ImagePickerCombo

Image upload with preview, edit, and delete — wraps `FormField<XFile?>` for form validation:

```dart
ImagePickerCombo(
  onChanged: (file) => setState(() => selectedImage = file),
  isRequired: true,
  height: 235,           // Total widget height (default: 235)
  imageHeight: 145,      // Preview image height (default: 145)
  initialValue: existingFile,
)
```

Shows `CommonUploadImageWidget` when empty, `CommonPickedFileView` when an image is selected (with edit/delete buttons).

---

## 📑 AnimatedTabWidget

Segmented tab selector built on `CupertinoSlidingSegmentedControl`:

```dart
AnimatedTabWidget(
  tabs: [
    AnimatedTabItemModel(label: 'Active'),
    AnimatedTabItemModel(label: 'Completed'),
    AnimatedTabItemModel(label: 'Cancelled'),
  ],
  selectedTabIndex: _selectedTab,
  onTap: (index) => setState(() => _selectedTab = index),
  disabledTabs: [2],          // Disable specific tab indices
  useSmallerFonts: true,       // Smaller text for 3+ tabs (default: true)
)
```

---

## 🏷️ CommonChoiceChips

Single-select chip group (generic typed):

```dart
CommonChoiceChips<String>(
  selectedItem: _selectedSize,
  allItems: ['Small', 'Medium', 'Large'],
  getLabel: (item) => item,
  onChanged: (item) => setState(() => _selectedSize = item),
  label: 'Size',
  isRequired: true,
)
```

Named constructors for size presets:
- `CommonChoiceChips.small(...)` — smaller chip height
- `CommonChoiceChips.extraSmall(...)` — 36px chip height

Additional options: `isScrollable`, `spacing`, `readOnly`, `selectedBorderColor`, `selectedBgColor`.

---

## 📋 CommonDropDownWidget

Generic dropdown selector using `dropdown_button2`:

```dart
CommonDropDownWidget<Category>(
  items: categories,
  value: _selectedCategory,
  hintText: 'Select category',
  dropDownLabel: 'Category',
  isRequired: true,
  getName: (item) => item.name,
  onChanged: (value) => setState(() => _selectedCategory = value),
)
```

Shows a check icon next to the selected item. Supports `validator`, `menuMaxHeight`, `fillColor`, and custom styling.

---

## 💬 DialogWrapper

An animated dialog container that wraps your custom content with scale-in animation:

```dart
DialogWrapper(
  alignment: Alignment.center,
  child: Column(
    children: [
      Text('Confirm Delete'),
      Text('Are you sure you want to delete this item?'),
      Row(
        children: [
          AppButton.ghost(label: 'Cancel', onPressed: () => context.pop()),
          AppButton.primary(label: 'Delete', onPressed: () => handleDelete()),
        ],
      ),
    ],
  ),
)
```

> **Note:** `DialogWrapper` only provides the animation shell (`child` + `alignment`). Build your dialog content as a regular widget tree inside `child`.

---

## 🌫️ BlurContainer

Frosted glass effect container (requires `width` and `height`):

```dart
BlurContainer(
  width: 200,
  height: 100,
  blur: 10,              // Blur intensity (default: 10)
  borderRadius: 16,      // Corner radius (default: 0)
  color: Colors.white,   // Blur tint color
  child: Text('On top of blur'),
  overlay: backgroundWidget,  // Widget behind the blur
)
```

---

## ☑️ CommonCheckboxTile

Custom checkbox tile with leading/trailing control:

```dart
CommonCheckboxTile(
  title: Text('Accept Terms & Conditions'),
  subtitle: Text('Required to continue'),
  value: _accepted,
  onChanged: (value) => setState(() => _accepted = value ?? false),
  controlAffinity: ListTileControlAffinity.leading,
)
```

---

## 🔄 CommonSwitchListTile

Toggle switch with title:

```dart
CommonSwitchListTile(
  title: 'Enable Notifications',
  isEnabled: _notificationsEnabled,
  onChanged: (value) => setState(() => _notificationsEnabled = value),
)
```

Also supports `titleWidget` for custom title content.

---

## 📱 CommonAppbar & CommonSliverAppbar

Custom app bars with consistent styling and auto back button:

```dart
// Standard app bar (implements PreferredSizeWidget)
CommonAppbar(
  title: 'Profile',
  actions: [IconButton(icon: Icon(Icons.edit), onPressed: () {})],
  show: false,  // Animate hide/show (default: true)
)

// Sliver app bar (for CustomScrollView)
CommonSliverAppbar(
  title: 'Products',
  pinned: true,       // Stay visible on scroll (default: true)
  height: kTextTabBarHeight,
  bottom: TabBar(...),
)
```

Both auto-show `CommonBackButton` as `leading` when `context.canPop` is true.

---

## ⬅️ CommonBackButton

Back navigation button — auto-calls `context.pop()`:

```dart
CommonBackButton(
  onPressed: () => customBackAction(),  // Optional override
)
```

---

## 🔑 AuthButton

Social authentication button — renders as an outlined, full-width XL button with a left SVG icon:

```dart
AuthButton(
  label: 'Sign in with Google',
  leftIcon: 'assets/images/svg/google.svg',
  onTap: () => signInWithGoogle(),
  controller: googleBtnController,   // Optional AppButtonController
)
```

---

## 📊 State Widgets

See dedicated docs:
- [State Widgets](state-widgets.md) — `ViewStateWidget`, `SliverListStateWidget`, `SliverGridStateWidget`
- [State Handlers](state-handlers.md) — How data flows into these widgets

---

## ⚛️ Reactor

See dedicated doc:
- [Reactor](reactor.md) — Cross-BLoC state synchronization

---

## 📝 EmptyView & ErrorView

Placeholder widgets for empty and error states:

```dart
// Empty state
EmptyView(
  title: 'No orders yet',
  subtitle: 'Start shopping to see your orders here',
  svgPath: 'assets/images/svg/empty/no_data.svg',
  onRetry: () => loadOrders(),     // Optional retry button
  buttonText: 'Refresh',           // Retry button label
)

// Error state
ErrorView(
  title: 'Something went wrong',
  subtitle: error.message,
  onRetry: () => bloc.add(LoadOrders()),
)
```

---

## ⏳ CommonLoader

Platform-adaptive loading spinner (Cupertino on iOS, Material elsewhere):

```dart
CommonLoader()              // Default 30px centered spinner
CommonLoader(size: 50)      // Custom size
CommonLoader(visible: false) // Hidden
CommonLoader(progress: 75)  // Determinate progress (0-100)
```

---

## 📚 Related Docs

- [Theming](theming.md) — Colors and text styles used by widgets
- [State Widgets](state-widgets.md) — Auto-switching state widgets

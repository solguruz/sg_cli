# Utilities

> Helper classes, extensions, and utility functions available in Max Architecture.

## File Structure

```
core/utils/
├── validators.dart              # Form validation
├── input_formatters.dart        # Input formatting
├── extensions.dart              # Extension hub (exports all extensions)
├── extensions/                  # Extension methods
│   ├── build_context_ext.dart   # Context helpers
│   ├── color_ext.dart           # Color utilities
│   ├── date_time_ext.dart       # Date formatting
│   ├── int_ext.dart             # Integer helpers
│   ├── list_merging.dart        # List operations
│   ├── scroll_controller_ext.dart
│   ├── string.dart              # String utilities
│   ├── string_list.dart         # List helpers
│   ├── statastic_number.dart    # Number formatting
│   └── type_defs.dart           # Type aliases
├── global_data_manager.dart     # User data sync
├── console_print.dart           # Debug logging
├── device_info.dart             # Device information
├── os_version.dart              # OS version check
├── log_out.dart                 # Logout handler
├── prepare_initial_route.dart   # Initial route logic
├── toast/                       # Toast notifications
│   ├── toast.dart
│   └── toast_widget.dart
└── analytics/
    └── analytics_helper.dart    # Analytics wrapper
```

---

## Validators

**File location:** `lib/core/utils/validators.dart`

There are **two types** of validators. Understanding this is important because they're used differently.

### Type 1: Direct Validators — pass them directly to `validator:`

These are simple static methods that match the `String? Function(String?)` signature. You pass them directly — no function call needed.

```dart
// These go directly as the validator — no () needed
validator: Validators.email         // checks email format
validator: Validators.password      // checks not empty
validator: Validators.strongPassword // uppercase + lowercase + number + special + min 8
validator: Validators.usaZipCode    // XXXXX or XXXXX-XXXX format
```

**How `CommonTextFormField` named constructors use them:**

When you use `CommonTextFormField.email(...)`, it already sets `validator: Validators.email` as the default. Same for `.password()` which defaults to `validator: Validators.password`. You don't need to pass the validator yourself unless you want to override the default.

```dart
// The .email() constructor ALREADY has Validators.email built in:
CommonTextFormField.email(
  textFieldController: bloc.emailController,
  // validator: Validators.email  ← this is already set by default, you don't need to write it
)

// The .password() constructor ALREADY has Validators.password built in:
CommonTextFormField.password(
  textFieldController: bloc.passwordController,
  // validator: Validators.password  ← already set by default
)

// But you CAN override it:
CommonTextFormField.password(
  textFieldController: bloc.passwordController,
  validator: Validators.strongPassword,  // overrides the default with stricter rules
)
```

For a plain `CommonTextFormField(...)` (no named constructor), there's no default validator — you pass the one you need:

```dart
CommonTextFormField(
  textFieldController: bloc.nameController,
  labelText: AppStrings.fullName.tr,
  validator: Validators.email,  // or any direct validator
)
```

### Type 2: Factory Validators — call them to GET a validator function

These methods take parameters and RETURN a validator function. You must call them with `()`.

```dart
// These NEED to be called — they return a validator function
validator: Validators.required(AppStrings.fullName.tr, isRequired: true)
validator: Validators.required(AppStrings.fullName.tr, isRequired: true, minLength: 3, maxLength: 50)
validator: Validators.phoneInternational(country: selectedCountry)
validator: Validators.doubleValue(label: AppStrings.price.tr, isRequired: true)
```

**Why the difference?** Because these validators need extra information (field name, country, min/max length) that can't be known at compile time. So they're functions that return functions.

### Special Validators: Password Matching

These are used inline inside a custom validator — they check the value against another field's current text:

```dart
// New password field — checks format AND optionally matches confirm field
CommonTextFormField.password(
  textFieldController: bloc.newPasswordController,
  validator: (value) => Validators.newPassword(
    value,
    confirmPasswordController: bloc.confirmPasswordController.controller,
    checkMatch: true,
  ),
)

// Confirm password field — checks it matches the new password
CommonTextFormField.password(
  textFieldController: bloc.confirmPasswordController,
  validator: (value) => Validators.confirmPassword(
    value,
    newPasswordController: bloc.newPasswordController.controller,
  ),
)
```

### Quick Reference Table

| Validator | How to Use | What It Checks |
|-----------|-----------|---------------|
| `Validators.email` | Direct: `validator: Validators.email` | Valid email format |
| `Validators.password` | Direct: `validator: Validators.password` | Not empty |
| `Validators.strongPassword` | Direct: `validator: Validators.strongPassword` | Uppercase + lowercase + number + special + min 8 |
| `Validators.usaZipCode` | Direct: `validator: Validators.usaZipCode` | XXXXX or XXXXX-XXXX |
| `Validators.url` | Direct: `validator: Validators.url` | Valid URL format |
| `Validators.required(name, isRequired:)` | Factory: `validator: Validators.required(...)` | Not empty, optional min/max length |
| `Validators.phoneInternational(country:)` | Factory: `validator: Validators.phoneInternational(...)` | Country-aware phone length |
| `Validators.doubleValue(label:)` | Factory: `validator: Validators.doubleValue(...)` | Valid decimal number |
| `Validators.newPassword(value, ...)` | Inline: `validator: (v) => Validators.newPassword(v, ...)` | Matches confirm password |
| `Validators.confirmPassword(value, ...)` | Inline: `validator: (v) => Validators.confirmPassword(v, ...)` | Matches new password |

### How Validation Runs

`CommonTextFormField` uses `autovalidateMode: AutovalidateMode.onUserInteraction` — meaning validation runs **as the user types** (after the first interaction). The error message appears below the field automatically.

Each `TextFieldController` has a `fieldKey` (`GlobalKey<FormFieldState>`) — so you can check `emailController.isValid` or `emailController.validationError` anytime from the BLoC, without needing a `Form` widget.

---

## Input Formatters

**File location:** `lib/core/utils/input_formatters.dart`

Restrict and format input as the user types.

```dart
// Percentage (clamps 0-100, auto-adds %)
CommonTextFormField(
  textFieldController: bloc.percentController,
  inputFormatters: [InputFormatters.percentage()],
)

// Phone number (country-aware digit limit)
CommonTextFormField.phone(
  textFieldController: bloc.phoneController,
  inputFormatters: InputFormatters.phone(selectedCountry),
)

// USA zip code (auto-formats to XXXXX-XXXX)
CommonTextFormField(
  textFieldController: bloc.zipController,
  inputFormatters: InputFormatters.usaZipCode(),
)
```

| Formatter | What It Does |
|-----------|-------------|
| `InputFormatters.percentage()` | Clamps to 0-100, auto-adds % |
| `InputFormatters.phone(country)` | Limits digits based on country's phone length |
| `InputFormatters.usaZipCode()` | Auto-formats XXXXX-XXXX |

---

## Extensions

### BuildContext Extensions

**File location:** `lib/core/utils/extensions/build_context_ext.dart`

```dart
// Screen dimensions
context.width                    // MediaQuery width
context.height                   // MediaQuery height

// Theme
context.theme                    // Theme.of(context)
context.isDarkMode               // true if dark theme active
context.colors                   // AppColors (light or dark based on theme)

// Navigation
context.pop()                    // Navigator.maybePop
context.forcePop()               // Navigator.pop (forces)
context.canPop                   // true if can go back
context.navigatorState           // Navigator.of(context)
context.arguments                // Current route's RouteArguments

// Bottom sheet
await context.showBottomSheet(child)  // Show modal bottom sheet
```

### String Extensions

**File location:** `lib/core/utils/extensions/string.dart`

```dart
'hello world'.toCapitalize()     // "Hello world"
'hello world'.toNormalize()      // "hello world" (lowercase + remove diacritics)
'user@email.com'.censorEmail()   // "user****l.com"
'item'.toPluralize()             // "items"

// Safe number parsing (returns null if invalid, doesn't throw)
'42'.toInt                       // 42
'3.14'.toDouble                  // 3.14
'abc'.toInt                      // null

// Nullable helper
String? name = null;
name.nullable                    // null (returns null if empty string too)

// Localization
// .tr is a String extension getter — AppStrings.hello.tr calls Translations.translate(AppStrings.hello) and returns the localized string
AppStrings.hello.tr              // translated string via .tr getter
```

### DateTime Extensions

**File location:** `lib/core/utils/extensions/date_time_ext.dart`

```dart
DateTime.now().timeAgo           // "2 hours ago", "3 days ago", etc.
DateTime.now().tryDayOfWeek      // "Today", "Tomorrow", or "Monday"
DateTime.now().easyReadableDate  // "Jan 15, 2024" style
DateTime.now().cleaned           // Same date with time zeroed (00:00:00)
DateTime.now().dateOnly          // "15/01/2024"
DateTime.now().timeOnly          // "10:30 AM"
DateTime.now().dayDateTime       // "Monday, Jan 15 | 10:30 AM"
DateTime.now().toTimeOfDay       // TimeOfDay
```

### List Extensions

**File location:** `lib/core/utils/extensions/string_list.dart` and `list_merging.dart`

```dart
// Search
items.textSearch('query', (item) => item.name)   // filter by text match

// Replace
items.replaceWhere((item) => item.id == '123', newItem)
items.replaceAt(index, newItem)

// Dedup
items.removeDuplicates                          // removes exact duplicates
items.removeDuplicatesWhere((a, b) => a.id == b.id)

// Other
items.addIfNotContains(newItem)
items.separate(separator)                        // insert separator between items
items.fuse()                                     // flatten nested lists
items.conditionalMap(condition, mapper)
items.mapIndexed((index, item) => ...)
```

### Other Extensions

```dart
// Number formatting
12500.toFormattedString()        // "12.5K"

// Color
Colors.blue.toHex()              // "#2196F3"

// ScrollController
scrollController.animateToMaxScrollExtent()  // scroll to bottom with animation
```

### TypeDefs

**File location:** `lib/core/utils/extensions/type_defs.dart`

```dart
typedef FutureCallback<T> = Future<T> Function();
typedef FutureOrCallback<T> = FutureOr<T> Function();
typedef SingleVoidCallback<T> = void Function(T value);
typedef SingleFutureCallback<T> = Future<void> Function(T value);
typedef ReplaceValidator<T> = bool Function(T item);
typedef ReplaceValue<T> = T Function(T item);
```

---

## Toast

**File location:** `lib/core/utils/toast/toast.dart`

Overlay-based toast notifications. No `context` needed — uses `AppState.rootNavigatorKey`.

```dart
// Success toast (green)
Toast.show(AppStrings.profileUpdated.tr);

// Error toast (red)
Toast.show(response.message, isPositive: false);

// Persistent toast (stays until manually removed)
Toast.show(AppStrings.uploading.tr, isPersistent: true, showLoader: true);

// Remove persistent toast
Toast.removeNotification();

// Custom duration
Toast.show(AppStrings.saved.tr, duration: const Duration(seconds: 5));

// Close all previous toasts first
Toast.show(AppStrings.newMessage.tr, closeAllPrevious: true);
```

**Toast.show() signature:**

```dart
static bool show(
  String? message, {
  bool isPositive = true,          // true = green, false = red
  bool closeAllPrevious = true,    // dismiss existing toasts first
  Duration duration = const Duration(seconds: 2),
  IconData? icon,                  // custom icon
  bool isPersistent = false,       // stays until removeNotification()
  bool showLoader = false,         // shows spinner alongside message
})
```

**Properties:**
- `Toast.isActive` — true if a toast is currently showing
- `Toast.currentMessage` — the text of the current toast

---

## GlobalDataManager

**File location:** `lib/core/utils/global_data_manager.dart`

Manages user data sync between API responses and local storage.

```dart
// Sync all user data (called on app start)
GlobalDataManager.syncAll();

// Save user after login/profile update
await GlobalDataManager.saveUser(userModel);
```

`saveUser()` updates `currentUser`, saves the auth token to ApiClient, and persists the user to `LocalStorage`.

---

## Console Print

**File location:** `lib/core/utils/console_print.dart`

Debug logging helpers:

```dart
xPrint('API loaded', title: 'Network');      // prints with title prefix
xErrorPrint('Failed to parse', stackTrace: s);  // prints error with stack trace
```

Only prints in debug mode (`kReleaseMode == false`).

---

## Common Mistakes

**"I'm confused about which validators need `()` and which don't"**
Direct validators (email, password, strongPassword, usaZipCode) are passed without `()`. Factory validators (required, phoneInternational, doubleValue) need to be called with `()` because they take parameters:

```dart
// DIRECT — no parentheses, just pass the reference
validator: Validators.email,
validator: Validators.password,

// FACTORY — needs parentheses, returns a validator function
validator: Validators.required(AppStrings.name.tr, isRequired: true),
validator: Validators.phoneInternational(country: selectedCountry),
```

**"I'm using Toast.show with context"**
Toast doesn't need context. It uses `AppState.rootNavigatorKey` internally:

```dart
// WRONG
Toast.show(context, message: 'Saved');

// CORRECT
Toast.show(AppStrings.saved.tr);
```

**"I'm using `context.screenWidth` instead of `context.width`"**
The actual extension property is `context.width` and `context.height` — not `screenWidth`/`screenHeight`.

## Related Docs

- [Theming](theming.md) — Colors and text styles
- [Widgets](widgets.md) — Pre-built widgets using these utilities

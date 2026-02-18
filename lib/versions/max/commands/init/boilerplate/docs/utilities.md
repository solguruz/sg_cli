# Utilities

> Helper classes, extensions, and utility functions available in Max Architecture.

## 📂 File Structure

```
core/utils/
├── validators.dart              # Form validation
├── input_formatters.dart        # Input formatting
├── extensions.dart              # Extension exports
├── extensions/                  # Extension methods
│   ├── build_context_ext.dart   # Context helpers
│   ├── color_ext.dart           # Color utilities
│   ├── date_time_ext.dart       # Date formatting
│   ├── int_ext.dart             # Integer helpers
│   ├── list_merging.dart        # List merge/diff
│   ├── scroll_controller_ext.dart
│   ├── string.dart              # String utilities
│   ├── string_list.dart         # List<String> helpers
│   ├── statastic_number.dart    # Number formatting
│   └── type_defs.dart           # Type aliases
├── image_cropper.dart           # Image cropping
├── picker.dart                  # File/date pickers
├── system_actions.dart          # System utilities
├── device_info.dart             # Device information
├── console_print.dart           # Debug logging
├── global_data_manager.dart     # Global state
├── log_out.dart                 # Logout handler
├── name.dart                    # Name formatting
├── os_version.dart              # OS version check
├── prepare_initial_route.dart   # Initial route logic
├── toast/                       # Toast notifications
│   ├── toast.dart
│   └── toast_widget.dart
└── analytics/
    └── analytics_helper.dart    # Analytics wrapper
```

---

## ✅ Validators

Form validation functions:

```dart
// Email
TextFormField(
  validator: Validators.email,
)

// Required field
TextFormField(
  validator: Validators.required,
)

// Password (min 8 chars, uppercase, lowercase, number, special)
TextFormField(
  validator: Validators.password,
)

// Phone number
TextFormField(
  validator: Validators.phone,
)

// Custom
TextFormField(
  validator: (value) => Validators.minLength(value, 3),
)
```

---

## 🔤 Input Formatters

Restrict input as the user types:

```dart
TextFormField(
  inputFormatters: [
    InputFormatters.phoneNumber,     // Format: (123) 456-7890
    InputFormatters.digitsOnly,      // Numbers only
    InputFormatters.noSpaces,        // No whitespace
    InputFormatters.maxLength(10),   // Limit characters
    InputFormatters.uppercase,       // Force uppercase
  ],
)
```

---

## 🔧 Extensions

### BuildContext Extensions

```dart
// Screen dimensions
context.screenWidth;
context.screenHeight;

// Theme
context.theme;
context.textTheme;
context.colorScheme;

// MediaQuery
context.padding;
context.viewInsets;
```

### String Extensions

```dart
'hello world'.capitalize;      // "Hello world"
'hello world'.titleCase;       // "Hello World"
'user@email.com'.isValidEmail; // true
''.isNullOrEmpty;              // true
'hello'.isNotNullOrEmpty;      // true
```

### DateTime Extensions

```dart
DateTime.now().formatted;           // "Jan 15, 2024"
DateTime.now().timeAgo;             // "2 hours ago"
DateTime.now().toApiFormat;         // "2024-01-15T10:30:00Z"
DateTime.now().isToday;             // true
DateTime.now().isSameDay(other);    // true/false
```

### Int Extensions

```dart
1.seconds;   // Duration(seconds: 1)
500.ms;      // Duration(milliseconds: 500)
2.minutes;   // Duration(minutes: 2)
```

### Color Extensions

```dart
Colors.blue.withBrightness(0.8);  // Darken
Colors.blue.toHex;                 // "#2196F3"
```

### List Merging

Advanced list operations for merging, diffing, and updating lists efficiently:

```dart
newList.mergeWith(
  oldList,
  key: (item) => item.id,
  onUpdate: (oldItem, newItem) => newItem,
);
```

---

## 🖼️ ImageCropper

Crop images with a built-in UI:

```dart
final croppedFile = await ImageCropperUtil.cropImage(
  sourcePath: file.path,
  aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1), // Square
);
```

---

## 📁 Picker

File and date selection:

```dart
// Pick image from gallery
final file = await Picker.pickImage();

// Pick image from camera
final file = await Picker.pickImageFromCamera();

// Pick file
final file = await Picker.pickFile();

// Pick date
final date = await Picker.pickDate(context);

// Pick time
final time = await Picker.pickTime(context);
```

---

## 🔧 SystemActions

System-level utilities:

```dart
// Copy to clipboard
SystemActions.copyToClipboard('Hello');

// Open URL in browser
SystemActions.openUrl('https://google.com');

// Share text
SystemActions.share('Check this out!');

// Hide keyboard
SystemActions.hideKeyboard(context);
```

---

## 📱 DeviceInfo

Device identification:

```dart
final deviceId = await DeviceInfo.getDeviceId();
final deviceName = await DeviceInfo.getDeviceName();
final platform = DeviceInfo.platform; // "ios" or "android"
```

---

## 🖨️ ConsolePrint

Debug logging with colored output:

```dart
consolePrint('API Response: $data');
consolePrint('Error occurred', isError: true);
```

---

## 🌍 GlobalDataManager

Global state that persists across screens:

```dart
// Store global data
GlobalDataManager.instance.set('selectedCity', 'Mumbai');

// Retrieve
final city = GlobalDataManager.instance.get<String>('selectedCity');
```

---

## 🍞 Toast

In-app notification toasts:

```dart
Toast.show(context, message: 'Item saved!');
Toast.showError(context, message: 'Something went wrong');
Toast.showSuccess(context, message: 'Profile updated');
```

---

## 📊 AnalyticsHelper

Analytics event tracking wrapper:

```dart
AnalyticsHelper.logEvent('button_clicked', {
  'screen': 'home',
  'button': 'submit',
});
```

## 📚 Related Docs

- [Theming](theming.md) — Colors and styles
- [Widgets](widgets.md) — Pre-built widgets using these utilities

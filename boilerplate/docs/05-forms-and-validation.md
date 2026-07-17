# Forms & Validation

> You'll build a working login form with email, password, validation, a submit button with loading state, and proper error handling.

## What You'll Build

By the end of this tutorial, you'll have:
- An email field with email validation
- A password field with visibility toggle
- A submit button that shows a loading spinner while the API call is in progress
- Success handling (navigate to home) and error handling (show a toast)
- Proper controller management following the architecture's rules

## Prerequisites

- You've completed [Your First API Call](03-your-first-api-call.md)
- You understand BLoC events and state

## The Controller Rule

**All controllers live in the BLoC. Always.** This includes:
- `TextFieldController` (for text fields)
- `AppButtonController` (for buttons with loading state)
- `ScrollController` (for scroll-based features)
- `PageController` (for page views)
- Any other controller that manages a component

**Why?** Because the BLoC's lifecycle is tied to the screen. When the screen closes, the BLoC's `close()` method runs. That's where you dispose controllers. If you put controllers in the State, they don't get cleaned up properly.

There's one exception: ViewStates (`DataState`, `ListState`) have a built-in `searchController`. Those are automatically disposed when you add the ViewState to the BLoC's `viewStates` list — the `BaseBloc.close()` method calls `dispose()` on each ViewState for you.

## TextFieldController — What Makes It Special

We don't use Flutter's raw `TextEditingController`. We have our own `TextFieldController` that wraps everything together and makes validation super easy.

**File location:** `lib/presentation/widgets/text_field/common_text_field_controller.dart`

```dart
class TextFieldController {
  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey<FormFieldState> fieldKey;  // ← each field validates independently

  String get text;                    // current text value
  set text(String value);             // set text programmatically
  bool get isValid;                   // does this field pass its validator RIGHT NOW?
  String? get validationError;        // current error text (null if valid)
  bool get hasFocus;                  // is the field focused?
  bool get isMounted;                 // is the widget in the tree?
  void clear();                       // clear the text
  void dispose();                     // cleanup
}
```

**The key feature:** Every `TextFieldController` has its own `fieldKey` which is a `GlobalKey<FormFieldState>`. This means each text field can validate itself independently — you can check `emailController.isValid` or `passwordController.validationError` anytime, without needing a `Form` widget wrapped around it.

`CommonTextFormField` uses this `fieldKey` internally and sets `autovalidateMode: AutovalidateMode.onUserInteraction` — so validation runs as the user types. You can check the result anytime through the controller.

## Two Patterns: With Form vs Without Form

You have two choices for handling form validation. Pick the one that fits your use case.

### Pattern 1: Without Form Widget (submit button enables/disables)

Use this when the submit button should be **disabled until all fields are valid**. No `Form` widget needed — each field validates independently through its `TextFieldController`.

```dart
// In the BLoC — check individual field validity
on<CheckFormValidityEvent>((event, emit) {
  final isFormValid = emailController.isValid && passwordController.isValid;
  submitController.isFormValid ? submitController.enable() : submitController.disable();
});
```

In this pattern, you listen to text changes and fire a `CheckFormValidityEvent`. The BLoC checks each controller's `isValid` and enables/disables the button accordingly. No `Form`, no `formKey`.

### Pattern 2: With Form Widget (submit button always enabled, validates on tap)

Use this when the submit button is **always enabled** and you want to show all validation errors when the user taps submit. This needs a `Form` widget with a `formKey`.

```dart
// In the BLoC — validate via formKey, then submit
on<SubmitLoginEvent>((event, emit) async {
  if (!(formKey.currentState?.validate() ?? false)) return;
  // ... proceed with API call
});
```

In this pattern, `formKey.currentState?.validate()` triggers all field validators at once and shows error messages. The `Form` widget is needed because `validate()` works on the form's children.

**When to use which:**

| Scenario | Pattern | Needs Form Widget? |
|----------|---------|-------------------|
| Submit button disabled until form is valid | Pattern 1 (check `isValid` per field) | No |
| Submit button always enabled, validate on tap | Pattern 2 (use `formKey.validate()`) | Yes |
| Mix of both (disable button + validate on tap) | Both patterns together | Yes |

## Step 1: Generate the Screen

```bash
sg create screen login
```

## Step 2: Set Up the BLoC State

The state only holds simple data — no controllers here.

**Update `login_state.dart`:**

```dart
part of 'login_bloc.dart';

class LoginState extends BaseState {
  final bool isSubmitting;

  const LoginState({
    required this.isSubmitting,
  });

  factory LoginState.initial() => const LoginState(
    isSubmitting: false,
  );

  LoginState copyWith({
    bool? isSubmitting,
  }) => LoginState(
    isSubmitting: isSubmitting ?? this.isSubmitting,
  );

  @override
  List<Object?> get props => [isSubmitting];
}
```

**Notice:** No controllers in the state. Just `bool` and `String?`. The state is clean and simple.

## Step 3: Add the Login Event

**Update `login_event.dart`:**

```dart
part of 'login_bloc.dart';

abstract class LoginEvent extends BaseEvent {
  const LoginEvent();
}

class SubmitLoginEvent extends LoginEvent {
  const SubmitLoginEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}
```

## Step 4: Create the BLoC with Controllers

**This is the key part.** All controllers are created as fields in the BLoC, and disposed in `close()`.

**Update `login_bloc.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:max_arch/app/app_routes/app_route_config.dart';
import 'package:max_arch/app/app_routes/route_arguments.dart';
import 'package:max_arch/app/navigation/navigator.dart';
import 'package:max_arch/core/constants/app_strings.dart';
import 'package:max_arch/core/repositories/auth_repository.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';
import 'package:max_arch/core/utils/bloc/base_event.dart';
import 'package:max_arch/core/utils/bloc/base_state.dart';
import 'package:max_arch/core/utils/extensions.dart';
import 'package:max_arch/core/utils/toast/toast.dart';
import 'package:max_arch/presentation/widgets/app_button/app_button_controller.dart';
import 'package:max_arch/presentation/widgets/text_field/common_text_field_controller.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends BaseBloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginState.initial());

  // All controllers live HERE in the BLoC — not in the state
  final emailController = TextFieldController();
  final passwordController = TextFieldController();
  final submitController = AppButtonController();
  final formKey = GlobalKey<FormState>();

  @override
  void eventListeners() {
    on<SubmitLoginEvent>(_onSubmitLogin);
  }

  Future<void> _onSubmitLogin(SubmitLoginEvent event, Emitter<LoginState> emit) async {
    // Validate the form first — if invalid, stop here
    if (!(formKey.currentState?.validate() ?? false)) return;

    // Start loading
    submitController.startLoading();
    emit(state.copyWith(isSubmitting: true));

    // Call the API
    final response = await AuthRepository.loginWithEmail(
      email: emailController.text,
      password: passwordController.text,
    );

    // Stop loading
    submitController.stopLoading();
    emit(state.copyWith(isSubmitting: false));

    if (response.isSuccess) {
      // Success — navigate to home
      Toast.show(AppStrings.loginSuccessful.tr);
      Go.replaceAllTo(HomeRoute(arguments: HomeArguments(email: emailController.text)));
    } else {
      // Error — show toast
      Toast.show(response.message, isPositive: false);
    }
  }

  @override
  Future<void> close() {
    // Dispose all controllers when the screen closes
    emailController.dispose();
    passwordController.dispose();
    submitController.dispose();
    return super.close();
  }
}

extension LoginExtension on BuildContext {
  LoginBloc get loginBloc => BlocProvider.of<LoginBloc>(this);
}
```

**What's happening:**
- All controllers AND the `formKey` live in the BLoC — nothing in the widget, nothing in the state
- `_onSubmitLogin` validates the form first — if invalid, it returns without calling the API
- The UI just fires the event: `bloc.add(const SubmitLoginEvent())` — zero logic in the widget
- Every event gets logged by `BlocObserver` in the console, which is why validation must happen inside the event handler, not in the UI's `onPressed`
- `close()` disposes all controllers when the screen is removed
- `super.close()` at the end also disposes any ViewStates from the `viewStates` list

## Step 5: Build the Form UI

The screen accesses controllers through the BLoC: `bloc.emailController`, `bloc.submitController`, etc.

**Update `login_screen.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:max_arch/core/constants/app_strings.dart';
import 'package:max_arch/core/constants/constants.dart';
import 'package:max_arch/core/utils/extensions.dart';
import 'package:max_arch/core/utils/validators.dart';
import 'package:max_arch/presentation/screens/login/logic/login_bloc.dart';
import 'package:max_arch/presentation/widgets/app_button/app_button.dart';
import 'package:max_arch/presentation/widgets/appbar.dart';
import 'package:max_arch/presentation/widgets/text_field/common_text_form_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  late final bloc = context.loginBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.login.tr),
      body: Form(
        key: bloc.formKey,
        child: Padding(
          padding: const EdgeInsets.all(kHorizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Email Field — controller comes from BLoC
              CommonTextFormField.email(
                textFieldController: bloc.emailController,
                labelText: AppStrings.email.tr,
                hintText: AppStrings.enterYourEmail.tr,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),

              // Password Field — controller comes from BLoC
              CommonTextFormField.password(
                textFieldController: bloc.passwordController,
                labelText: AppStrings.password.tr,
                hintText: AppStrings.enterYourPassword.tr,
                validator: Validators.password,
              ),
              const SizedBox(height: 32),

              // Submit Button — controller comes from BLoC
              AppButton(
                label: AppStrings.login.tr,
                controller: bloc.submitController,
                fillWidth: true,
                size: ButtonSize.l,
                onPressed: () => bloc.add(const SubmitLoginEvent()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

**Notice:** Every controller is accessed through `bloc.xxx`, not `bloc.state.xxx`. The state has no controllers — only the BLoC does.

## How Disposal Works

There are two disposal paths in Max Architecture. Understanding this prevents memory leaks:

### Path 1: ViewState Controllers (automatic)

ViewStates like `DataState` and `ListState` have built-in controllers (e.g., `searchController`). These are disposed automatically when you add the ViewState to the `viewStates` list:

```dart
// In your BLoC
@override
List<ViewState> get viewStates => [state.productsState];
// ↑ BaseBloc.close() loops through this list and calls dispose() on each
// ↑ DataState.dispose() disposes its searchController
// ↑ ListState.dispose() disposes its searchController
// You don't need to do anything else — it's handled for you
```

### Path 2: BLoC-Level Controllers (manual in close())

Controllers you create directly in the BLoC (TextFieldController, AppButtonController, ScrollController, PageController, etc.) must be disposed manually in `close()`:

```dart
// In your BLoC
final emailController = TextFieldController();
final scrollController = ScrollController();
final pageController = PageController();
final submitController = AppButtonController();

@override
Future<void> close() {
  emailController.dispose();
  scrollController.dispose();
  pageController.dispose();
  submitController.dispose();
  return super.close();  // ← this also disposes ViewStates from the viewStates list
}
```

### Why This Works

The BLoC's lifecycle is bound to the screen via `BlocRouteProvider`. When the user navigates away:
1. Flutter removes the route
2. `BlocProvider` calls `bloc.close()`
3. Your `close()` override disposes all BLoC-level controllers
4. `super.close()` disposes all ViewState controllers via the `viewStates` list
5. No memory leaks

## Available Validators

Max Architecture comes with these built-in validators in `lib/core/utils/validators.dart`:

| Validator | What It Checks |
|-----------|---------------|
| `Validators.email` | Valid email format |
| `Validators.password` | Not empty, minimum length |
| `Validators.strongPassword` | Uppercase, lowercase, number, special char, minimum 8 chars |
| `Validators.url` | Valid URL format |
| `Validators.usaZipCode` | Valid US zip code (XXXXX or XXXXX-XXXX) |
| `Validators.phoneInternational(country: ...)` | Valid phone for a specific country (17 countries supported) |
| `Validators.required(value, isRequired: true)` | Not empty, optional min/max length |
| `Validators.newPassword(password, confirmPasswordController: ...)` | Matches confirm password field |
| `Validators.confirmPassword(password, newPasswordController: ...)` | Matches new password field |

## Available Text Field Types

| Constructor | What It Creates |
|-------------|----------------|
| `CommonTextFormField(...)` | Standard text field |
| `CommonTextFormField.email(...)` | Email field (email keyboard, auto-correct off) |
| `CommonTextFormField.password(...)` | Password field (obscured, visibility toggle) |
| `CommonTextFormField.search(...)` | Search field (search icon, clear button) |
| `CommonTextFormField.phone(...)` | Phone field (number keyboard, country picker) |

## Common Mistakes

**"I put controllers in the State class"**
Controllers should NEVER go in the state. They go in the BLoC as direct fields. The state should only hold simple, serializable data (booleans, strings, ViewStates).

```dart
// WRONG — controllers in the state
class LoginState extends BaseState {
  final TextFieldController emailController;  // NO!
  ...
}

// CORRECT — controllers in the BLoC
class LoginBloc extends BaseBloc<LoginEvent, LoginState> {
  final emailController = TextFieldController();  // YES!
  ...
}
```

**"I forgot to dispose controllers in close()"**
Every controller you create in the BLoC must be disposed in `close()`. If you skip this, you'll get memory leaks and the controller's listeners will keep firing after the screen is gone.

```dart
@override
Future<void> close() {
  emailController.dispose();
  passwordController.dispose();
  submitController.dispose();
  return super.close();  // don't forget super.close()!
}
```

**"I forgot to add ViewStates to the viewStates list"**
If your BLoC state has a `DataState` or `ListState` with `hasSearch: true`, add it to `viewStates` so its `searchController` gets auto-disposed:

```dart
// DON'T FORGET THIS
@override
List<ViewState> get viewStates => [state.productsState];
```

**"I'm validating in the UI code instead of using Validators"**
Don't write validation logic in your widget. Use the `Validators` class:

```dart
// WRONG — manual validation
validator: (value) {
  if (value == null || value.isEmpty) return AppStrings.required.tr;
  if (!value.contains('@')) return AppStrings.invalidEmail.tr;
  return null;
}

// CORRECT — use the built-in validator
validator: Validators.email,
```

**"The submit button doesn't show a loading spinner"**
Make sure you:
1. Created an `AppButtonController` in the BLoC (not the state)
2. Passed it to `AppButton` via the `controller` parameter: `controller: bloc.submitController`
3. Called `submitController.startLoading()` before the API call and `stopLoading()` after

---

## What to Read Next

You've completed the onboarding path. You now know how to:
- Create screens and navigate between them
- Fetch single items and paginated lists from APIs
- Build forms with validation and submit handling
- Manage controllers properly (BLoC-level + ViewState-level)

**Next steps:**
- Browse the [How-To Recipes](how-to/) for quick copy-paste solutions to everyday tasks
- Check the [Cheat Sheet](reference/cheat-sheet.md) for a quick reference of all commands and methods
- Look at the [Common Mistakes](reference/common-mistakes.md) when something goes wrong

**Related reference docs:**
- [Widgets](widgets.md) — Full widget catalog (buttons, text fields, OTP, image picker, tabs, and more)
- [Theming](theming.md) — Colors, text styles, and dark mode
- [Utilities](utilities.md) — Extensions, validators, and helpers

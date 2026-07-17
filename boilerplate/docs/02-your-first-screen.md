# Your First Screen

> You'll create a new screen, understand what files get generated, and navigate to it from the home screen.

## What You'll Build

By the end of this tutorial, you'll have:
- A new "User Profile" screen generated with the CLI
- A button on the home screen that navigates to it
- Arguments passed from home to the profile screen (a user name)
- A back button to return to home

## Prerequisites

- You've read [Getting Started](01-getting-started.md) and can run the project
- The `sg` CLI is installed (run `sg help` to verify)

## Step 1: Generate the Screen

Open your terminal in the project folder and run:

```bash
sg create screen user_profile
```

You'll see output like this:

```
Creating screen: user_profile
  Created: lib/presentation/screens/user_profile/logic/user_profile_bloc.dart
  Created: lib/presentation/screens/user_profile/logic/user_profile_event.dart
  Created: lib/presentation/screens/user_profile/logic/user_profile_state.dart
  Created: lib/presentation/screens/user_profile/view/user_profile_screen.dart
  Updated: lib/app/app_routes/_route_names.dart
  Updated: lib/app/app_routes/route_arguments.dart
  Updated: lib/app/app_routes/app_route_config.dart
  Updated: lib/app/app_routes/screen_routes.dart
```

That one command just created 4 new files and updated 4 existing files. Let's look at what each one does.

## Step 2: Understand What Got Created

### The BLoC (`logic/user_profile_bloc.dart`)

This is the brain of your screen. It handles events (things that happen) and manages state (data the screen shows).

```dart
class UserProfileBloc extends BaseBloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc() : super(UserProfileState.initial());

  @override
  void eventListeners() {}
}

extension UserProfileExtension on BuildContext {
  UserProfileBloc get userProfileBloc => BlocProvider.of<UserProfileBloc>(this);
}
```

**What to notice:**
- It extends `BaseBloc` with two type parameters: the event type and the state type
- `UserProfileState.initial()` sets the starting state
- `eventListeners()` is where you'll register event handlers later (empty for now)
- The `extension` at the bottom lets you access the BLoC from any widget using `context.userProfileBloc`

### The Events (`logic/user_profile_event.dart`)

Events are things that can happen on this screen. Right now it's empty — you'll add events as you build features.

```dart
part of 'user_profile_bloc.dart';

abstract class UserProfileEvent extends BaseEvent {
  const UserProfileEvent();
}
```

### The State (`logic/user_profile_state.dart`)

State is the data your screen shows. It starts with an `initial()` factory and a `copyWith()` method.

```dart
part of 'user_profile_bloc.dart';

class UserProfileState extends BaseState {
  const UserProfileState();

  factory UserProfileState.initial() => const UserProfileState();

  UserProfileState copyWith() => const UserProfileState();

  @override
  List<Object?> get props => [];
}
```

**What to notice:**
- `props` is from Equatable — it lists the fields BLoC uses to check if the state changed
- `copyWith()` creates a new state with some fields changed (empty for now, you'll add fields later)
- `initial()` is the state when the screen first loads

### The Screen Widget (`view/user_profile_screen.dart`)

This is the UI — what the user sees.

```dart
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfileScreen> {
  late final bloc = context.userProfileBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.userProfile.tr),
      body: Center(child: Text(AppStrings.welcomeToUserProfile.tr)),
    );
  }
}
```

**What to notice:**
- `context.userProfileBloc` gives you access to the BLoC (from the extension we saw earlier)
- `CommonAppbar` is a pre-built widget that handles the app bar for you

## Step 3: See What Got Auto-Updated

The CLI also updated 4 route files. Let's look at each one.

### Route Name (`_route_names.dart`)

A new constant was added:

```dart
class Routes {
  Routes._();

  static String initialRoute = home;
  static const String selectCountry = '/select_country';
  static const String home = '/home';
  static const String userProfile = '/user_profile';    // ← NEW
}
```

### Route Arguments (`route_arguments.dart`)

A new arguments class was added:

```dart
class UserProfileArguments extends RouteArguments {
  const UserProfileArguments();

  static UserProfileArguments? get() => RouteArgumentsProvider.get<UserProfileArguments>();
}
```

### Route Config (`app_route_config.dart`)

A new route class was added:

```dart
class UserProfileRoute extends AppRouteConfig<UserProfileArguments> {
  const UserProfileRoute({super.arguments});

  @override
  String get routeName => Routes.userProfile;
}
```

### Screen Routes (`screen_routes.dart`)

The route was registered so the app knows about it:

```dart
AppRoute(
  config: const UserProfileRoute(),
  blocProvider: BlocRouteProvider<UserProfileBloc>(
    bloc: (context) => UserProfileBloc(),
    page: () => UserProfileScreen(),
  ),
),
```

**You didn't have to write any of this.** The CLI did it all. The screen is now fully registered and ready to navigate to.

## Step 4: Navigate to Your New Screen

Open the home screen file at `lib/presentation/screens/home/view/home_screen.dart` and add a button that navigates to the profile screen:

```dart
import 'package:flutter/material.dart';
import 'package:max_arch/app/app_routes/app_route_config.dart';
import 'package:max_arch/app/navigation/navigator.dart';
import 'package:max_arch/presentation/screens/home/logic/home_bloc.dart';
import 'package:max_arch/presentation/widgets/app_button/app_button.dart';
import 'package:max_arch/presentation/widgets/appbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  late final bloc = context.homeBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.home.tr),
      body: Center(
        child: AppButton(
          label: AppStrings.goToProfile.tr,
          onPressed: () => bloc.add(const GoToProfileEvent()),
        ),
      ),
    );
  }
}
```

**Notice:** The UI just fires `GoToProfileEvent`. It doesn't call `Go.to()` directly. Navigation is logic — it belongs in the BLoC.

Now add the event and handle it in the home BLoC:

**Add to `home_event.dart`:**

```dart
class GoToProfileEvent extends HomeEvent {
  const GoToProfileEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}
```

**Add to `home_bloc.dart` inside `eventListeners()`:**

```dart
@override
void eventListeners() {
  on<GoToProfileEvent>((event, emit) {
    Go.to(const UserProfileRoute());
  });
}
```

Run the app, tap the button, and you'll see the User Profile screen. The back arrow in the app bar already works — it's built into `CommonAppbar`. And the `GoToProfileEvent` gets logged by `BlocObserver` in the console.

## Step 5: Pass Arguments

Let's pass a user name from the home screen to the profile screen.

### 5a. Add a field to the arguments class

Open `lib/app/app_routes/route_arguments.dart` and update `UserProfileArguments`:

```dart
class UserProfileArguments extends RouteArguments {
  final String userName;

  const UserProfileArguments({required this.userName});

  static UserProfileArguments? get() => RouteArgumentsProvider.get<UserProfileArguments>();
}
```

### 5b. Pass the argument when navigating

In the home BLoC, update the event handler:

```dart
on<GoToProfileEvent>((event, emit) {
  Go.to(UserProfileRoute(
    arguments: UserProfileArguments(userName: 'Vikas Patel'),
  ));
});
```

### 5c. Read the argument — store it in state, not in `build()`

> **Rule:** `UserProfileArguments.get()` must only be called inside `State.initial()`. `RouteArgumentsProvider` is a mutable global — its value changes every time a new route is pushed. Calling `.get()` in `build()` or an event handler will return the wrong result once any navigation happens.

Open `lib/presentation/screens/user_profile/logic/user_profile_state.dart` and store the argument as a state field:

```dart
part of 'user_profile_bloc.dart';

class UserProfileState extends BaseState {
  final String userName;

  const UserProfileState({required this.userName});

  factory UserProfileState.initial() {
    final args = UserProfileArguments.get();
    return UserProfileState(
      userName: args?.userName ?? '',
    );
  }

  UserProfileState copyWith({String? userName}) => UserProfileState(
    userName: userName ?? this.userName,
  );

  @override
  List<Object?> get props => [userName];
}
```

Now read it from state in the screen — not from `.get()`:

```dart
class _UserProfileState extends State<UserProfileScreen> {
  late final bloc = context.userProfileBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.userProfile.tr),
      body: Center(
        child: BlocSelector<UserProfileBloc, UserProfileState, String>(
          selector: (state) => state.userName,
          builder: (context, userName) => Text(
            '${AppStrings.hello.tr}, $userName!',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      ),
    );
  }
}
```

The argument is captured once at construction time in `State.initial()` — it's safe forever after that, regardless of what navigation happens next.

## Step 6: Navigate Back

Navigation back also goes through BLoC events. Add a back event to the user profile BLoC:

**Add to `user_profile_event.dart`:**

```dart
class GoBackEvent extends UserProfileEvent {
  const GoBackEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}
```

**Add to `user_profile_bloc.dart` inside `eventListeners()`:**

```dart
on<GoBackEvent>((event, emit) {
  Go.back();
});
```

**Use in the screen:**

```dart
AppButton(
  label: AppStrings.goBack.tr,
  variant: AppButtonVariant.outline,
  onPressed: () => bloc.add(const GoBackEvent()),
),
```

To pass a result back:

```dart
// In the BLoC event handler
on<GoBackWithResultEvent>((event, emit) {
  Go.back(result: event.result);
});

// In the calling screen's BLoC — receive the result
on<GoToProfileEvent>((event, emit) async {
  final result = await Go.to(UserProfileRoute(
    arguments: UserProfileArguments(userName: 'Vikas'),
  ));
  // result contains whatever the profile screen passed back
});
```

## Quick Reference: Go Class Navigation Methods

| Method | What It Does |
|--------|-------------|
| `Go.to(route)` | Push a new screen on top |
| `Go.replaceTo(route)` | Replace the current screen with a new one |
| `Go.popAndTo(route)` | Pop current screen, then push a new one |
| `Go.replaceAllTo(route)` | Clear the entire stack and show this screen |
| `Go.back()` | Go back to the previous screen |
| `Go.back(result: value)` | Go back and pass a result to the previous screen |
| `Go.openBottomSheet(route)` | Open a bottom sheet |
| `Go.openDialog(route)` | Open a dialog |

## Common Mistakes

**"I tried to navigate but nothing happened"**
Make sure you imported the route config class. If `UserProfileRoute` isn't imported, Dart won't give an error — it just won't find the route.

```dart
// Make sure this import is at the top of the file
import 'package:max_arch/app/app_routes/app_route_config.dart';
```

**"I used Navigator.push instead of Go.to"**
Don't use Flutter's built-in `Navigator.push()` or `Navigator.pushNamed()`. Always use the `Go` class. The `Go` class handles argument injection, BLoC creation, and nested navigation automatically. `Navigator.push` bypasses all of that.

```dart
// WRONG
Navigator.pushNamed(context, '/user_profile');

// CORRECT
Go.to(const UserProfileRoute());
```

**"Arguments are null even though I passed them"**
You're probably calling `.get()` outside of `State.initial()`. `RouteArgumentsProvider` is a mutable global that gets overwritten on every navigation push. By the time `build()` runs (or an event fires), a new route may have already overwritten the value.

```dart
// ✅ CORRECT — read once in State.initial(), store as a state field
factory UserProfileState.initial() {
  final args = UserProfileArguments.get();
  return UserProfileState(userName: args?.userName ?? '');
}

// ❌ WRONG — .get() in build() returns null once navigation moves on
Widget build(BuildContext context) {
  final args = UserProfileArguments.get(); // unreliable
}
```

---

## What to Read Next

Go to **[Your First API Call](03-your-first-api-call.md)** — you'll fetch data from an API and display it on screen using the state handler pipeline.

**Related reference docs:**
- [Navigation](navigation.md) — Deep dive into the routing system
- [CLI Commands](cli-commands.md) — All `sg create` commands

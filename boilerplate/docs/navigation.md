# Navigation

> Type-safe routing and navigation using typed route configs, the `Go` class, and `RouteArgumentsProvider`.

## Overview

Max Architecture replaces Flutter's stringly-typed `Navigator.pushNamed` with a **type-safe route config system**. Instead of passing route name strings and untyped `Object?` arguments, you navigate using **typed route objects** that carry their arguments through generics.

**The key innovation:** Each route is a class (`AppRouteConfig<T>`) generic over its argument type (`T extends RouteArguments`). The `Go` class accepts these typed configs, so the compiler enforces that you pass the correct arguments for each route. No runtime casting, no wrong-argument bugs.

### Core Components

| Component | Location | Purpose |
|---|---|---|
| `Go` | `app/navigation/navigator.dart` | Static navigation API — push, pop, bottom sheets, dialogs |
| `AppRouteConfig<T>` | `app/app_routes/app_route_config.dart` | Abstract typed route config — ties a route name to its argument type |
| `RouteArguments` | `app/app_routes/route_arguments.dart` | Base class for all route argument types |
| `RouteArgumentsProvider` | `app/app_routes/route_arguments_provider.dart` | Global accessor — retrieve current route's arguments without `BuildContext` |
| `AppRoute` | `app/navigation/app_route.dart` | Route definition — binds an `AppRouteConfig` to a `BlocRouteProvider` widget |
| `RouteConfig` | `app/navigation/route_config.dart` | Abstract base for route group files (screens, bottom sheets, dialogs) |
| `AppState` | `app/app_state.dart` | Initializes all routes, maintains the route registry and navigator keys |
| `BlocRouteProvider<T>` | `core/utils/bloc/bloc_route_provider.dart` | Wraps each route's page with its BLoC provider, auto-injects arguments |
| `NestedNavigator` | `app/navigation/nested_navigator.dart` | Sub-navigator for tabbed/nested navigation with shared axis transitions |

## How It Works

### The Flow: Route Registration → Navigation → Argument Access

```
1. AppState.initializeRoutes()
   → Collects routes from ScreenRoutes, BottomSheetRoutes, DialogRoutes
   → Builds allRoutesForMaterialApp map

2. Go.to(HomeRoute(arguments: HomeArguments(email: 'test@test.com')))
   → Looks up the correct NavigatorState (root or nested)
   → Calls pushNamed with route name and typed arguments

3. BlocRouteProvider.build()
   → Calls AppState.applyNewSettingsFor(context)
   → Which calls RouteArgumentsProvider.set(arguments)
   → Creates the BLoC and builds the page

4. Inside the screen:
   → HomeArguments.get() returns the typed arguments
   → No casting, no context needed
```

### Why This Is Better Than Standard Flutter Navigation

| Standard Flutter | Max Architecture |
|---|---|
| `Navigator.pushNamed('/home', arguments: {'email': 'x'})` | `Go.to(HomeRoute(arguments: HomeArguments(email: 'x')))` |
| Arguments are `Object?` — cast at destination | Arguments are generic `T extends RouteArguments` — type-checked at call site |
| Wrong argument type → runtime crash | Wrong argument type → compile error |
| Route name typos → runtime "route not found" | Route names encapsulated in config classes |
| BLoC creation scattered across route builders | `BlocRouteProvider` auto-wraps every route |
| Arguments accessed via `ModalRoute.of(context)` | Arguments accessed via `HomeArguments.get()` — no context needed |

## Route Files

All route configuration lives in `app/app_routes/`:

```
app/app_routes/
├── _route_names.dart              # Route name string constants
├── app_route_config.dart          # Typed route config classes
├── route_arguments.dart           # Typed argument classes
├── route_arguments_provider.dart  # Global argument accessor
├── screen_routes.dart             # Screen route registrations
├── bottom_sheet_routes.dart       # Bottom sheet route registrations
└── dialog_routes.dart             # Dialog route registrations
```

### `_route_names.dart` — Route Name Constants

```dart
class Routes {
  Routes._();

  static String initialRoute = home;
  static const String selectCountry = '/select_country';
  static const String home = '/home';
}
```

### `app_route_config.dart` — Typed Route Configs

Each route gets its own class, generic over its argument type:

```dart
abstract class AppRouteConfig<T extends RouteArguments> {
  final T? arguments;
  const AppRouteConfig({this.arguments});
  String get routeName;
}

class HomeRoute extends AppRouteConfig<HomeArguments> {
  const HomeRoute({super.arguments});

  @override
  String get routeName => Routes.home;
}

class SelectCountryRoute extends AppRouteConfig<SelectCountryArguments> {
  const SelectCountryRoute({super.arguments});

  @override
  String get routeName => Routes.selectCountry;
}
```

**This is the core of type safety.** `HomeRoute` can only accept `HomeArguments`. Try to pass `SelectCountryArguments` to `HomeRoute` and the compiler rejects it.

### `route_arguments.dart` — Typed Arguments

```dart
abstract class RouteArguments {
  const RouteArguments();
}

class EmptyArguments extends RouteArguments {
  const EmptyArguments();
  static EmptyArguments? get() => RouteArgumentsProvider.get<EmptyArguments>();
}

class HomeArguments extends RouteArguments {
  final String? email;
  const HomeArguments({this.email});
  static HomeArguments? get() => RouteArgumentsProvider.get<HomeArguments>();
}

class SelectCountryArguments extends RouteArguments {
  final CountryCode? selectedCountry;
  const SelectCountryArguments({this.selectedCountry});
  static SelectCountryArguments? get() => RouteArgumentsProvider.get<SelectCountryArguments>();
}
```

Each argument class includes a `static get()` method that reads from `RouteArgumentsProvider`. **This must only be called from `State.initial()`** — see the Arguments rule below.

```dart
// ✅ ONLY correct usage — inside State.initial() factory
factory HomeState.initial() {
  final args = HomeArguments.get();
  return HomeState(email: args?.email ?? '');
}
```

### `route_arguments_provider.dart` — The Global Accessor

```dart
class RouteArgumentsProvider {
  RouteArgumentsProvider._();

  static RouteArguments? _currentArguments;

  static void set(RouteArguments? arguments) {
    _currentArguments = arguments;
  }

  static T? get<T extends RouteArguments>() {
    if (_currentArguments is T) return _currentArguments as T;
    return null;
  }

  static void clear() {
    _currentArguments = null;
  }
}
```

This is set automatically when a route builds (via `BlocRouteProvider` → `AppState.applyNewSettingsFor()`), so you never call `set()` manually.

### `screen_routes.dart` — Screen Registration

```dart
class ScreenRoutes extends RouteConfig {
  static final ScreenRoutes _instance = ScreenRoutes._();
  static ScreenRoutes get instance => _instance;
  ScreenRoutes._();

  @override
  List<AppRoute> routes() {
    return [
      AppRoute(
        config: const HomeRoute(),
        blocProvider: BlocRouteProvider<HomeBloc>(
          bloc: (context) => HomeBloc(),
          page: () => HomeScreen(),
        ),
      ),
    ];
  }
}
```

Each `AppRoute` pairs a typed `AppRouteConfig` with a `BlocRouteProvider` that creates the BLoC and renders the page.

### `bottom_sheet_routes.dart` & `dialog_routes.dart`

Same pattern — they extend `RouteConfig` and return `List<AppRoute>`:

```dart
class BottomSheetRoutes extends RouteConfig {
  // ...
  @override
  List<AppRoute> routes() {
    return [
      AppRoute(
        config: const SelectCountryRoute(),
        blocProvider: BlocRouteProvider<SelectCountryBloc>(
          bloc: (context) => SelectCountryBloc(),
          page: () => SelectCountryBottomSheet(),
        ),
      ),
    ];
  }
}
```

## The `Go` Class — Navigation API

`Go` provides static methods for all navigation. Every method accepts typed `AppRouteConfig` objects instead of raw strings.

### Push a Screen

```dart
// No arguments
Go.to(const HomeRoute());

// With typed arguments
Go.to(HomeRoute(arguments: HomeArguments(email: 'user@example.com')));
```

### Go Back

```dart
// Simple back
Go.back();

// Back with result
Go.back<bool>(result: true);
```

### Back to a Specific Route

```dart
Go.backTo(const HomeRoute());

// With result
Go.backTo<String>(const HomeRoute(), result: 'done');
```

### Replace Current Screen

```dart
Go.replaceTo(const HomeRoute());
```

### Pop and Push

```dart
Go.popAndTo(const HomeRoute());
```

### Clear Stack and Push

```dart
// After login — clear everything and go home
Go.replaceAllTo(HomeRoute(arguments: HomeArguments(email: email)));
```

### Open Bottom Sheet

```dart
final result = await Go.openBottomSheet<CountryCode>(
  SelectCountryRoute(arguments: SelectCountryArguments(selectedCountry: current)),
  enableDrag: true,
  showDragHandle: true,
);
```

### Open Dialog

```dart
final confirmed = await Go.openDialog<bool>(
  const ConfirmDeleteRoute(),
  isDismissible: true,
  alignment: Alignment.center,
);
if (confirmed == true) {
  // User confirmed
}
```

### Navigate to an Ad-Hoc Widget

For one-off screens that don't need route registration:

```dart
Go.toWidget(const SomeTemporaryPage());
```

### Context-Aware Navigation

All `Go` methods accept an optional `BuildContext`. If omitted, they use `AppState.appContext` (the root context). Pass a context when navigating from within a nested navigator:

```dart
// Uses root navigator
Go.to(const HomeRoute());

// Uses the navigator closest to this context
Go.to(const HomeRoute(), context: context);
```

## Route Initialization

Routes must be initialized before the app starts. This happens in `AppState.initializeRoutes()`:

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

The `allRoutesForMaterialApp` map is passed directly to `MaterialApp.routes`:

```dart
MaterialApp(
  navigatorKey: AppState.rootNavigatorKey,
  initialRoute: Routes.initialRoute,
  routes: AppState.allRoutesForMaterialApp,
  navigatorObservers: [AppState.navigationObserver],
  // ...
)
```

## Automatic BLoC + Arguments Injection

When a route is navigated to, `BlocRouteProvider.build()` is called by Flutter's route system:

```dart
class BlocRouteProvider<T extends BaseBloc> extends StatelessWidget {
  final Widget Function() page;
  final T Function(BuildContext context) bloc;

  @override
  Widget build(BuildContext routeContext) {
    return BlocProvider<T>(
      create: (blocContext) {
        AppState.applyNewSettingsFor(routeContext);  // ← Sets RouteArgumentsProvider
        return bloc(blocContext)..attachContext(routeContext);
      },
      lazy: false,
      child: page(),
    );
  }
}
```

`AppState.applyNewSettingsFor()` extracts arguments from `ModalRoute.of(context)` and calls `RouteArgumentsProvider.set()`, making them available globally. The BLoC is created eagerly (`lazy: false`) and has its context attached.

## Nested Navigation

For tabbed interfaces (e.g., bottom navigation bars), use `NestedNavigator`:

```dart
NestedNavigator(
  initialInnerRoute: Routes.homeTab,
  parentRoute: Routes.home,
)
```

The nested navigator:
- Gets its own `GlobalKey<NavigatorState>` (auto-created when `AppRoute` has `subRoutes`)
- Uses shared axis vertical transitions (via the `animations` package)
- Resolves child routes from the parent's `subRoutes` list

When `Go` navigates, it automatically picks the correct navigator. The `_navigatorStateFromScreenRoute` method checks if the target route is a sub-route of any parent route and uses that parent's navigator key. If not found, it falls back to the root navigator.

## Navigation Observer

`AppState.navigationObserver` logs all route transitions using `xPrint`:

```
[Navigation] home
[Navigation] settings
```

This observer is passed to `MaterialApp.navigatorObservers` and tracks `didPush` and `didReplace` events.

## Adding a New Route

### Step 1: Add Route Name

```dart
// In _route_names.dart
static const String orderDetails = '/order_details';
```

### Step 2: Create Argument Class

```dart
// In route_arguments.dart
class OrderDetailsArguments extends RouteArguments {
  final String orderId;
  const OrderDetailsArguments({required this.orderId});
  static OrderDetailsArguments? get() => RouteArgumentsProvider.get<OrderDetailsArguments>();
}
```

### Step 3: Create Route Config

```dart
// In app_route_config.dart
class OrderDetailsRoute extends AppRouteConfig<OrderDetailsArguments> {
  const OrderDetailsRoute({super.arguments});

  @override
  String get routeName => Routes.orderDetails;
}
```

### Step 4: Register Route

```dart
// In screen_routes.dart → routes() list
AppRoute(
  config: const OrderDetailsRoute(),
  blocProvider: BlocRouteProvider<OrderDetailsBloc>(
    bloc: (context) => OrderDetailsBloc(),
    page: () => OrderDetailsScreen(),
  ),
),
```

### Step 5: Navigate

```dart
Go.to(OrderDetailsRoute(arguments: OrderDetailsArguments(orderId: '123')));
```

### Step 6: Access Arguments — ONLY from `State.initial()`

> **Critical rule:** `RouteArgumentsProvider` is a mutable global singleton. Its value changes every time a new route is pushed. If you call `XxxArguments.get()` in `build()`, an event handler, or anywhere outside `State.initial()`, you will read the WRONG route's arguments.

The **only correct place** to call `XxxArguments.get()` is inside the BLoC state's `initial()` factory. Store the values as state fields — they are safe forever after that point.

```dart
// ✅ CORRECT — read args once in State.initial(), store as state fields
class OrderDetailsState extends BaseState {
  final String orderId;

  const OrderDetailsState({required this.orderId});

  factory OrderDetailsState.initial() {
    final args = OrderDetailsArguments.get();
    return OrderDetailsState(
      orderId: args?.orderId ?? '',
    );
  }

  // copyWith, props...
}

// In the screen or BLoC event handler — read from state, never from .get()
final orderId = state.orderId;
```

```dart
// ❌ WRONG — .get() called outside State.initial()
Widget build(BuildContext context) {
  final args = OrderDetailsArguments.get(); // may return null or wrong route's args
  ...
}

// ❌ WRONG — .get() in an event handler
on<SomeEvent>((event, emit) {
  final args = OrderDetailsArguments.get(); // RouteArgumentsProvider already moved on
});
```

> **Tip:** `sg create screen order_details` auto-generates the route name, route config, argument class, route registration, BLoC, and screen file.

## Related Docs

- [Architecture Overview](architecture-overview.md) — Full folder structure
- [State Handlers (BLoC)](state-handlers.md) — How BLoCs work with routes
- [CLI Commands](cli-commands.md) — `sg create screen` auto-generates routes

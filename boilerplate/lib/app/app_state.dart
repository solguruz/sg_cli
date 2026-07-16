import 'package:flutter/material.dart';
import 'package:max_arch/app/app_routes/bottom_sheet_routes.dart';
import 'package:max_arch/app/app_routes/dialog_routes.dart';
import 'package:max_arch/app/app_routes/route_arguments.dart';
import 'package:max_arch/app/app_routes/route_arguments_provider.dart';
import 'package:max_arch/app/app_routes/screen_routes.dart';
import 'package:max_arch/app/navigation/app_route.dart';
import 'package:max_arch/core/theme/styling/app_colors.dart';
import 'package:max_arch/core/utils/console_print.dart';

class AppState {
  AppState._();

  static List<AppRoute> routes = [];
  static final Map<String, Widget Function(BuildContext)> allRoutesForMaterialApp = {};

  static final navigationObserver = _AppNavigatorObserver();

  static ModalRoute? _currentModalRoute;

  static void applyNewSettingsFor(BuildContext context) {
    _currentModalRoute = ModalRoute.of(context);
    RouteArgumentsProvider.set(_currentModalRoute?.settings.arguments as RouteArguments?);
  }

  static RouteArguments get currentRouteArguments => (_currentModalRoute?.settings.arguments as RouteArguments?) ?? const EmptyArguments();

  static T? currentTypedArguments<T extends RouteArguments>() {
    final args = _currentModalRoute?.settings.arguments;
    if (args is T) return args;
    return null;
  }

  static String? get currentRouteName => _currentModalRoute?.settings.name ?? '';

  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  static final mainPageNavigatorKey = GlobalKey<NavigatorState>();
  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static late BuildContext appContext;

  static BuildContext get currentContext => _currentModalRoute?.navigator?.context ?? appContext;

  static AppColors get colors => appContext.isDarkMode ? AppColors.dark() : AppColors.light();

  /// Must required step before running the app
  static void initializeRoutes() {
    routes = [...ScreenRoutes.instance.routes(), ...BottomSheetRoutes.instance.routes(), ...DialogRoutes.instance.routes()];
    for (final route in routes) {
      allRoutesForMaterialApp[route.name] = (context) => route.blocProvider;
    }
  }
}

class _AppNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    _print(route);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    final wasNested = route.navigator != AppState.rootNavigatorKey.currentState;
    final wasLastRoute = !(route.navigator?.canPop() ?? true);
    final context = previousRoute?.navigator?.context ?? (wasNested && !wasLastRoute ? route.navigator?.context : AppState.currentContext);
    if (context != null) AppState.applyNewSettingsFor(context);
    _print(route, didPop: true);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {}

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _print(newRoute);
  }
}

void _print(Route? route, {bool didPop = false}) {
  final rName = (route?.settings.name ?? '').replaceFirst('/', '');
  xPrint(rName, title: didPop ? "Navigation (Pop)" : "Navigation");
}

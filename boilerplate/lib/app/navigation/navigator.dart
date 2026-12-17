import 'package:material_ui/material_ui.dart';
import 'package:max_arch/app/app_routes/app_route_config.dart';
import 'package:max_arch/app/app_routes/route_arguments.dart';
import 'package:max_arch/app/app_state.dart';
import 'package:max_arch/core/utils/extensions.dart';
import 'package:max_arch/presentation/widgets/dialog_wrapper.dart';

class Go {
  Go._();

  /// Legacy way of navigating back to a specific route.
  @Deprecated("Use Navigator.popUntilWithResult instead")
  static void backToNamed<T extends Object?>(String routeName, {T? result, BuildContext? context}) {
    final state = (context != null ? Navigator.maybeOf(context) : null) ?? _navigatorStateFromScreenRoute(routeName) ?? AppState.currentNavigatorState;
    if (state != null) {
      state.popUntilWithResult<T>(
        (route) => route.settings.name == routeName || route.isFirst,
        result,
      );
      return;
    }
    final fallbackContext = context ?? AppState.currentContext;
    Navigator.maybeOf(fallbackContext)?.popUntilWithResult<T>(
      (route) => route.settings.name == routeName || route.isFirst,
      result,
    );
  }

  /// Legacy way of navigating to a specific route.
  @Deprecated("Use Navigator.pushNamed instead")
  static Future<T?> toNamed<T extends Object?>(String routeName, {RouteArguments? arguments, BuildContext? context}) {
    final state = context?.navigatorState ?? _navigatorStateFromScreenRoute(routeName);
    return state?.pushNamed<T>(routeName, arguments: arguments) ?? Future.value();
  }

  static void back<T extends Object?>({T? result, BuildContext? context}) {
    final state = (context != null ? Navigator.maybeOf(context) : null) ?? AppState.currentNavigatorState;
    if (state != null) {
      state.maybePop(result);
      return;
    }
    final fallbackContext = context ?? AppState.currentContext;
    Navigator.maybeOf(fallbackContext)?.maybePop(result);
  }

  static void backTo<T extends Object?>(AppRouteConfig route, {T? result, BuildContext? context}) {
    final state = context?.navigatorState ?? _navigatorStateFromScreenRoute(route.routeName);
    state?.popUntilWithResult<T>(
      (item) => item.settings.name == route.routeName || item.isFirst,
      result,
    );
  }

  static Future<T?> to<T extends Object?, A extends RouteArguments>(AppRouteConfig<A> route, {BuildContext? context}) {
    final state = context?.navigatorState ?? _navigatorStateFromScreenRoute(route.routeName);
    return state?.pushNamed<T>(route.routeName, arguments: route.arguments) ?? Future.value();
  }

  static Future<T?> replaceTo<T extends Object?, TO extends Object?, A extends RouteArguments>(
    AppRouteConfig<A> route, {
    TO? result,
    BuildContext? context,
  }) {
    final state = context?.navigatorState ?? _navigatorStateFromScreenRoute(route.routeName);
    return state?.pushReplacementNamed<T, TO>(route.routeName, arguments: route.arguments, result: result) ?? Future.value();
  }

  static Future<T?> popAndTo<T extends Object?, TO extends Object?, A extends RouteArguments>(
    AppRouteConfig<A> route, {
    TO? result,
    BuildContext? context,
  }) {
    final state = context?.navigatorState ?? _navigatorStateFromScreenRoute(route.routeName);
    return state?.popAndPushNamed<T, TO>(route.routeName, arguments: route.arguments, result: result) ?? Future.value();
  }

  static Future<T?> replaceAllTo<T extends Object?, A extends RouteArguments>(
    AppRouteConfig<A> route,
  ) {
    final state = _navigatorStateFromScreenRoute(route.routeName);
    return state?.pushNamedAndRemoveUntil<T>(route.routeName, (route) => false, arguments: route.arguments) ?? Future.value();
  }

  static Future<T?> openBottomSheet<T, A extends RouteArguments>(
    AppRouteConfig<A> route, {
    BuildContext? context,
    bool enableDrag = true,
    bool showDragHandle = true,
    bool useSafeArea = true,
    bool isDismissible = true,
    String? barrierLabel,
  }) {
    context ??= _navigatorStateFromScreenRoute(route.routeName)?.context;
    if (context == null) return Future.value();

    final bottomSheetView = AppState.routes.where((element) => element.name == route.routeName).firstOrNull?.blocProvider;
    if (bottomSheetView == null) return Future.value();
    final motionOff = MediaQuery.disableAnimationsOf(context);
    return showModalBottomSheet<T>(
      context: context,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
      isScrollControlled: true,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      barrierLabel: barrierLabel,
      sheetAnimationStyle: motionOff ? AnimationStyle.noAnimation : null,
      routeSettings: RouteSettings(name: route.routeName, arguments: route.arguments),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (BuildContext context) => bottomSheetView,
    );
  }

  static Future<T?> openDialog<T extends Object?, A extends RouteArguments>(
    AppRouteConfig<A> route, {
    BuildContext? context,
    bool isDismissible = true,
    AlignmentGeometry alignment = Alignment.center,
  }) {
    final state = _navigatorStateFromScreenRoute(route.routeName);
    final dialogView = AppState.routes.where((element) => element.name == route.routeName).firstOrNull?.blocProvider;
    if (dialogView == null || state == null) return Future.value();

    return state.push<T>(
      RawDialogRoute(
        pageBuilder: (context, animation, secondaryAnimation) => DialogWrapper(alignment: alignment, child: dialogView),
        settings: RouteSettings(name: route.routeName, arguments: route.arguments),
        barrierDismissible: isDismissible,
      ),
    );
  }

  static Future<T?> toWidget<T extends Object?>(
    Widget page, {
    BuildContext? context,
    Map<String, dynamic>? arguments,
  }) {
    return Navigator.of(context.secured).push<T>(
      MaterialPageRoute(
        builder: (BuildContext context) => page,
        settings: RouteSettings(
          name: "/${page.runtimeType}",
          arguments: arguments,
        ),
      ),
    );
  }

  static NavigatorState? _navigatorStateFromScreenRoute(String routeName) {
    final navigatorKey = AppState.routes.where((parent) => parent.subRoutes.any((sub) => sub.name == routeName)).firstOrNull?.navigatorKey;
    return navigatorKey?.currentState ?? AppState.rootNavigatorKey.currentState;
  }
}

import 'package:max_arch/app/app_routes/app_route_config.dart';
import 'package:max_arch/app/navigation/app_route.dart';
import 'package:max_arch/app/navigation/route_config.dart';
import 'package:max_arch/core/utils/bloc/bloc_route_provider.dart';
import 'package:max_arch/presentation/screens/home/logic/home_bloc.dart';
import 'package:max_arch/presentation/screens/home/view/home_screen.dart';

class ScreenRoutes extends RouteConfig {
  static final ScreenRoutes _instance = ScreenRoutes._();

  static ScreenRoutes get instance => _instance;

  ScreenRoutes._();

  @override
  List<AppRoute> routes() {
    return [
      // Screen Routes
      AppRoute(
        config: const HomeRoute(),
        blocProvider: BlocRouteProvider<HomeBloc>(
          bloc: (context) => HomeBloc(),
          page: () => HomeScreen(), // ignore: prefer_const_constructors
        ),
      ),
    ];
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';
import 'package:max_arch/core/utils/bloc/base_event.dart';
import 'package:max_arch/core/utils/bloc/base_state.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends BaseBloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeState.initial());
  
  @override
  void eventListeners() {}
}

extension HomeExtension on BuildContext {
  HomeBloc get homeBloc => BlocProvider.of<HomeBloc>(this);
}

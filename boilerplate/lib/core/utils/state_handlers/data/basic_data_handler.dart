import 'package:max_arch/core/constants/app_strings.dart';
import 'package:max_arch/core/enums/process_state.dart';
import 'package:max_arch/core/models/response/normal_response_model.dart';
import 'package:max_arch/core/models/view_states/data_state.dart';
import 'package:max_arch/core/models/wrapped_model.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';

/// 🔥 BASIC DATA HANDLER (WITHOUT FILTER)
///
/// < DataType >
class BasicDataHandler<D> {
  BasicDataHandler({
    required this.bloc,
    required this.getViewState,
    required this.updateViewState,
    required this.repositoryCall,
  });

  final BaseBloc bloc;
  final DataState<D> Function() getViewState;
  final void Function(DataState<D> newViewState) updateViewState;
  final Future<NormalResponse<D>> Function() repositoryCall;

  Future<void> load({bool isRefresh = false, bool isSilent = false}) async {
    if (bloc.isClosed) return;

    // backup used if using silentRefresh
    final backedUpState = getViewState();

    updateViewState(
      backedUpState.copyWith(
        state: isSilent ? null : ProcessState.loading,
        data: isSilent ? null : Wrapped.value(null),
      ),
    );

    final response = await repositoryCall();

    if (bloc.isClosed) return;

    if (response.hasError || response.data == null) {
      if (isSilent) {
        updateViewState(backedUpState);
        return;
      }
    }

    if (response.hasError) {
      updateViewState(
        getViewState().copyWith(
          state: ProcessState.error,
          errorMessage: response.message,
          data: Wrapped.value(null),
        ),
      );

      return;
    }

    final newData = response.data;
    if (newData != null) {
      updateViewState(
        getViewState().copyWith(
          state: ProcessState.success,
          data: Wrapped.value(newData),
        ),
      );
    } else {
      updateViewState(
        getViewState().copyWith(
          state: ProcessState.error,
          errorMessage: response.message ?? AppStrings.somethingWentWrong,
          data: Wrapped.value(null),
        ),
      );
    }
  }

  Future<void> refresh() async {
    if (bloc.isClosed) return;

    await load(isRefresh: true);
  }

  Future<void> silentRefresh() async {
    if (bloc.isClosed) return;

    await load(isRefresh: true, isSilent: true);
  }
}

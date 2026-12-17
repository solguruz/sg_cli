import 'package:max_arch/core/enums/process_state.dart';
import 'package:max_arch/core/models/filter_model.dart';
import 'package:max_arch/core/models/pagination_data_model.dart';
import 'package:max_arch/core/models/response/list_response_model.dart';
import 'package:max_arch/core/models/view_states/list_state_with_filter.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';

class FullListHandler<I, F extends FilterModel> {
  /// FULL LIST HANDLER - List with all features (pagination, search, filter)
  ///
  /// < ItemType, FilterType >
  FullListHandler({
    required this.bloc,
    required this.getViewState,
    required this.updateViewState,
    required this.repositoryCall,
    required this.loadMoreEvent,
  });

  final BaseBloc bloc;
  final ListStateWithFilter<I, F> Function() getViewState;
  final void Function(ListStateWithFilter<I, F> newViewState) updateViewState;
  final Future<ListResponse<I>> Function() repositoryCall;
  final dynamic Function() loadMoreEvent;

  late final int? _pageSize = getViewState().paginationData?.limit;

  Future<void> load({bool isRefresh = false, bool isSilent = false}) async {
    if (bloc.isClosed) return;

    // backup used if using silentRefresh
    final backedUpState = getViewState();
    final pageSize = _pageSize;
    final loaded = backedUpState.items.length;

    if (isRefresh && !isSilent) backedUpState.searchController?.clear();

    updateViewState(
      backedUpState.copyWith(
        state: isSilent ? null : ProcessState.loading,
        paginationData: isRefresh ? PaginationData.initial(limit: isSilent && loaded > 0 ? loaded : pageSize) : null,
        isLoadingMore: false,
        items: isSilent ? null : const [],
      ),
    );

    final requested = getViewState().filter;
    final response = await repositoryCall();

    if (bloc.isClosed) return;
    if (getViewState().filter != requested) return;

    if (response.hasError) {
      if (isSilent) {
        updateViewState(backedUpState);
        return;
      }

      updateViewState(
        getViewState().copyWith(
          state: ProcessState.error,
          items: const [],
          errorMessage: response.message,
        ),
      );

      return;
    }

    final paginationData = response.paginationData!;
    final newItems = paginationData.list!;
    paginationData.clearData();

    updateViewState(
      getViewState().copyWith(
        state: ProcessState.success,
        items: newItems,
        isLoadingMore: false,
        paginationData: isSilent && pageSize != null
            ? paginationData.copyWith(
                limit: pageSize,
                offset: newItems.length - pageSize,
              )
            : paginationData,
      ),
    );
  }

  Future<void> loadMore() async {
    if (bloc.isClosed || !getViewState().canLoadMore) return;

    updateViewState(getViewState().copyWith(isLoadingMore: true));

    final requested = getViewState().filter;
    final response = await repositoryCall();

    if (bloc.isClosed) return;
    if (getViewState().filter != requested) return;

    if (response.hasError) {
      Future.delayed(const Duration(seconds: 1), () => bloc.add(loadMoreEvent()));
      return;
    }

    final paginationData = response.paginationData!;
    final newItems = [...getViewState().items, ...?response.paginationData?.list];
    paginationData.clearData();

    updateViewState(
      getViewState().copyWith(
        state: ProcessState.success,
        isLoadingMore: false,
        items: newItems,
        paginationData: paginationData,
      ),
    );
  }

  Future<void> refresh() async {
    if (bloc.isClosed) return;

    await load(isRefresh: true);
  }

  Future<void> silentRefresh() async {
    if (bloc.isClosed) return;

    await load(isRefresh: true, isSilent: true);
  }

  Future<void> updateFilter(F newFilter) async {
    if (bloc.isClosed) return;
    final currentState = getViewState();

    updateViewState(
      currentState.copyWith(
        filter: newFilter,
        paginationData: PaginationData.initial(limit: _pageSize),
      ),
    );
    await load();
  }

  Future<void> clearFilters() async {
    if (bloc.isClosed) return;
    final currentState = getViewState();

    updateViewState(
      currentState.copyWith(
        filter: currentState.filter.clear() as F,
        paginationData: PaginationData.initial(limit: _pageSize),
      ),
    );
    await load();
  }

  Future<void> search() async {
    if (bloc.isClosed) return;
    final currentState = getViewState();

    final query = currentState.searchController?.text ?? '';

    updateViewState(
      currentState.copyWith(
        state: ProcessState.loading,
        paginationData: PaginationData.initial(search: query, limit: currentState.paginationData?.limit),
      ),
    );

    await load();
  }
}

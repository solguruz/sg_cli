part of 'general.dart';

class DataStateWidget<B extends StateStreamable<S>, S, D> extends StatelessWidget {
  /// Universal ViewState widget
  ///
  /// < Bloc, State, DataType >
  const DataStateWidget({
    super.key,
    required this.dataStateSelector,
    required this.dataSelector,
    required this.child,
    this.onRetryError,
    this.onRetryEmpty,
    this.emptyTitle,
    this.emptySubtitle,
    this.svgPath,
    this.loaderView,
    this.errorView,
    this.emptyView,
  });

  final DataState<D> Function(S state) dataStateSelector;
  final D? Function(S state) dataSelector;
  final Widget Function(D? data) child;
  final VoidCallback? onRetryError;
  final VoidCallback? onRetryEmpty;
  final String Function(B bloc, D? data)? emptyTitle;
  final String? Function(B bloc, D? data)? emptySubtitle;
  final String? Function(B bloc, D? data)? svgPath;
  final Widget? loaderView;
  final Widget? errorView;
  final Widget? emptyView;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<B, S, DataState<D>>(
      selector: dataStateSelector,
      builder: (context, viewState) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: switch (viewState.state) {
            ProcessState.loading => loaderView ?? const CommonLoader(),
            ProcessState.error =>
              errorView ??
                  ErrorView(
                    title: viewState.errorMessage ?? AppStrings.somethingWentWrong,
                    onRetry: onRetryError,
                    svgPath: svgPath?.call(context.read<B>(), null),
                  ),
            ProcessState.success => BlocSelector<B, S, D?>(
              selector: dataSelector,
              builder: (context, data) {
                if (viewState.hasData) return child(data);

                final bloc = context.read<B>();
                return emptyView ??
                    EmptyView(
                      title: emptyTitle?.call(bloc, data) ?? AppStrings.noDataFound,
                      subtitle: emptySubtitle?.call(bloc, data),
                      svgPath: svgPath?.call(bloc, data),
                      onRetry: onRetryEmpty,
                    );
              },
            ),
          },
        );
      },
    );
  }
}

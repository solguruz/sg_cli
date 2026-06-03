# State Widgets

> Widgets that automatically show the right UI (loading, error, empty, content) based on your ViewState.

## Generic Type Legend

| Letter | Meaning | Example |
|--------|---------|---------|
| `B` | BLoC class | `ProfileBloc` |
| `S` | BLoC State class | `ProfileState` |
| `D` | **D**ata model — the single object type in `DataState<D>` and `NormalResponse<D>` | `UserModel` |
| `I` | **I**tem model — one element of a list in `ListState<I>` and `PaginationResponse<I>` | `ProductModel` |
| `F` | **F**ilter model — extends `FilterModel`, used by filter widgets | `ProductFilter` |

## What Are State Widgets?

State widgets are **smart UI components** that look at your ViewState's `ProcessState` and automatically decide what to show:

| ProcessState | What the Widget Shows |
|-------------|----------------------|
| `loading` | Full-screen loader (`CommonLoader`) |
| `success` + no data | Empty state illustration (`EmptyView`) |
| `success` + has data | Your custom content widget |
| `error` | Error illustration + retry button (`ErrorView`) |

**You never write `if/else` for loading states again.**

## Available State Widgets

| Widget | Use For |
|--------|---------|
| `DataStateWidget` | Single object screens (profile, detail, settings) |
| `DataStateWithFilterWidget` | Single object screens that also carry an active filter |
| `SliverListStateWidget` | Scrollable lists with optional pagination |
| `SliverListStateWithFilterWidget` | Lists with filter support |
| `SliverGridFixedStateWidget` | Grids with fixed column count |
| `SliverGridMaxExtentStateWidget` | Grids with max extent sizing |
| + filter variants for each grid | Grids with filter support |

## 1. DataStateWidget

**Use when:** Showing a single object (not a list).

**File location:** `lib/presentation/widgets/state_widgets/general/data_state_widget.dart`

`DataStateWidget` uses `BlocSelector` under the hood — you tell it how to extract the `DataState` from your BLoC state.

```dart
DataStateWidget<ProfileBloc, ProfileState, UserModel>(
  dataStateSelector: (state) => state.profileState,
  onRetryError: () => bloc.add(const LoadProfileEvent()),
  child: (user) {
    return Column(
      children: [
        Text(user.name),
        Text(user.email),
      ],
    );
  },
)
```

**What happens:**
- `loading` → Shows `CommonLoader` (centered spinner)
- `error` → Shows `ErrorView` with error message + "Retry" button
- `success` + data → Shows your `child` widget, passing the loaded data
- `success` + no data → Shows `EmptyView`

### Generic Type Parameters

```
DataStateWidget<B,           S,              D>
                │            │               │
                │            │               └── D = Data model (UserModel) — same D as NormalResponse<D> and DataState<D>
                │            └─────────────────── S = BLoC State (ProfileState)
                └──────────────────────────────── B = BLoC (ProfileBloc)
```

### Key Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `dataStateSelector` | `DataState<D> Function(S state)` | Yes | Extracts the `DataState` from BLoC state |
| `child` | `Widget Function(D data)` | Yes | Builds your UI with the loaded data (non-nullable) |
| `onRetryError` | `VoidCallback?` | No | Called when user taps retry on error screen |
| `onRetryEmpty` | `VoidCallback?` | No | Called when user taps retry on empty screen |
| `emptyTitle` | `String Function(B, D?)?` | No | Custom empty state title |
| `emptySubtitle` | `String? Function(B, D?)?` | No | Custom empty state subtitle |
| `loaderView` | `Widget?` | No | Custom loader (default: `CommonLoader`) |
| `errorView` | `Widget?` | No | Custom error widget (default: `ErrorView`) |
| `emptyView` | `Widget?` | No | Custom empty widget (default: `EmptyView`) |

### Custom Loading/Error/Empty Views

```dart
DataStateWidget<ProfileBloc, ProfileState, UserModel>(
  dataStateSelector: (state) => state.profileState,
  onRetryError: () => bloc.add(const LoadProfileEvent()),
  loaderView: const Center(child: Text('Loading profile...')),
  errorView: const Center(child: Text('Oops!')),
  emptyView: const Center(child: Text('No profile found')),
  child: (user) => Text(user.name),
)
```

## 2. DataStateWithFilterWidget

**Use when:** Showing a single object that also carries an active filter — i.e. your BLoC state holds a `DataStateWithFilter<D, F>` field.

**File location:** `lib/presentation/widgets/state_widgets/general/data_state_with_filter_widget.dart`

The internal logic is identical to `DataStateWidget`. The only difference is the selector returns `DataStateWithFilter<D, F>` instead of `DataState<D>`, which lets the widget react to filter changes alongside data changes.

```dart
DataStateWithFilterWidget<SearchBloc, SearchState, SearchResultModel, SearchFilter>(
  dataStateSelector: (state) => state.searchResultState,
  onRetryError: () => bloc.add(const SearchLoadEvent()),
  child: (result) {
    return Column(
      children: [
        Text('Results for: ${result.query}'),
        Text('${result.items.length} items'),
      ],
    );
  },
)
```

### Generic Type Parameters

```
DataStateWithFilterWidget<B,           S,              D,                   F>
                          │            │               │                    │
                          │            │               │                    └── F = Filter model (SearchFilter) — extends FilterModel
                          │            │               └──────────────────────── D = Data model (SearchResultModel)
                          │            └────────────────────────────────────────── S = BLoC State (SearchState)
                          └─────────────────────────────────────────────────────── B = BLoC (SearchBloc)
```

### Key Parameters

Same as `DataStateWidget` except the selector type:

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `dataStateSelector` | `DataStateWithFilter<D, F> Function(S state)` | Yes | Extracts the `DataStateWithFilter` from BLoC state |
| `child` | `Widget Function(D data)` | Yes | Builds your UI with the loaded data (non-nullable) |
| `onRetryError` | `VoidCallback?` | No | Called when user taps retry on error screen |
| `onRetryEmpty` | `VoidCallback?` | No | Called when user taps retry on empty screen |
| `emptyTitle` | `String Function(B, D?)?` | No | Custom empty state title |
| `emptySubtitle` | `String? Function(B, D?)?` | No | Custom empty state subtitle |
| `loaderView` | `Widget?` | No | Custom loader (default: `CommonLoader`) |
| `errorView` | `Widget?` | No | Custom error widget (default: `ErrorView`) |
| `emptyView` | `Widget?` | No | Custom empty widget (default: `EmptyView`) |

### When to use DataStateWithFilterWidget vs DataStateWidget

Use `DataStateWithFilterWidget` when your BLoC uses `FilteredDataHandler` — it manages a `DataStateWithFilter<D, F>` field and the widget must rebuild on filter changes. For plain `BasicDataHandler` with `DataState<D>`, use `DataStateWidget`.

## 3. SliverListStateWidget

**Use when:** Showing a scrollable list of items, optionally with pagination.

**File location:** `lib/presentation/widgets/state_widgets/list/sliver_list_state_widget.dart`

**Important:** This widget must be used inside a `CustomScrollView` because it's a sliver.

```dart
CustomScrollView(
  slivers: [
    SliverListStateWidget<ProductListBloc, ProductListState, ProductModel>(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      listStateSelector: (state) => state.productsState,
      onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent()),
      onRetryError: () => bloc.add(const LoadProductsEvent()),
      itemBuilder: (context, product, index) {
        return ListTile(
          title: Text(product.name),
          subtitle: Text('\$${product.price}'),
        );
      },
    ),
  ],
)
```

**What happens:**
- `loading` → Shows `CommonLoader`
- `error` → Shows `ErrorView` with retry
- `success` + empty list → Shows `EmptyView`
- `success` + items → Shows your list items
- Scrolls to bottom → Calls `onLoadMore` automatically (if pagination)

### Generic Type Parameters

```
SliverListStateWidget<B,              S,                   I>
                      │              │                     │
                      │              │                     └── I = Item model (ProductModel) — same I as PaginationResponse<I> and ListState<I>
                      │              └──────────────────────── S = BLoC State (ProductListState)
                      └─────────────────────────────────────── B = BLoC (ProductListBloc)
```

### Key Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `listStateSelector` | `ListState<I> Function(S state)` | Yes | Extracts the ListState from BLoC state |
| `itemBuilder` | `Widget Function(BuildContext, I item, int index)` | Yes | Builds each list item |
| `padding` | `EdgeInsetsGeometry` | Yes | Padding around the list |
| `onLoadMore` | `void Function(S state)?` | No | Load next page (for paginated lists) |
| `onRetryError` | `VoidCallback?` | No | Retry on error |
| `onRetryEmpty` | `VoidCallback?` | No | Retry on empty |
| `localSearch` | `bool Function(I item, String searchText)?` | No | Client-side search filter |
| `separatorBuilder` | `Widget Function(BuildContext, int)?` | No | Widget between items |
| `emptyTitle` | `String Function(B, List<I>)?` | No | Custom empty state title |
| `loaderView` | `Widget?` | No | Custom loader |
| `errorView` | `Widget?` | No | Custom error view |
| `emptyView` | `Widget?` | No | Custom empty view |

### With Separator

```dart
SliverListStateWidget<ProductListBloc, ProductListState, ProductModel>(
  padding: const EdgeInsets.all(16),
  listStateSelector: (state) => state.productsState,
  onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent()),
  onRetryError: () => bloc.add(const LoadProductsEvent()),
  separatorBuilder: (context, index) => const Divider(),   // line between items
  itemBuilder: (context, product, index) => ProductTile(product: product),
)
```

### With Local Search Filter

If you want to filter items on the client side (without hitting the API):

```dart
SliverListStateWidget<CountryBloc, CountryState, CountryModel>(
  padding: const EdgeInsets.all(16),
  listStateSelector: (state) => state.countriesState,
  onRetryError: () => bloc.add(const LoadCountriesEvent()),
  localSearch: (country, searchText) {
    return country.name.toLowerCase().contains(searchText.toLowerCase());
  },
  itemBuilder: (context, country, index) => Text(country.name),
)
```

## 4. SliverListStateWithFilterWidget

**Use when:** List with a filter model (e.g., category filter, sort options).

Same as `SliverListStateWidget` but works with `ListStateWithFilter<I, F>` and adds a `filterBuilder` parameter for rendering filter UI.

**File location:** `lib/presentation/widgets/state_widgets/list/sliver_list_state_with_filter_widget.dart`

## 5. Grid Widgets

For grid layouts, use these variants:

| Widget | Layout Type |
|--------|------------|
| `SliverGridFixedStateWidget` | Fixed number of columns (e.g., 2 columns) |
| `SliverGridMaxExtentStateWidget` | Items sized by max extent |

Both have the same parameters as `SliverListStateWidget` plus `gridDelegate` for grid configuration.

**File location:** `lib/presentation/widgets/state_widgets/grid/`

```dart
SliverGridFixedStateWidget<ProductBloc, ProductState, ProductModel>(
  padding: const EdgeInsets.all(16),
  listStateSelector: (state) => state.productsState,
  crossAxisCount: 2,
  mainAxisSpacing: 16,
  crossAxisSpacing: 16,
  childAspectRatio: 0.75,
  onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent()),
  onRetryError: () => bloc.add(const LoadProductsEvent()),
  itemBuilder: (context, product, index) => ProductCard(product: product),
)
```

Filter variants also available: `SliverGridFixedStateWithFilterWidget`, `SliverGridMaxExtentStateWithFilterWidget`.

## Helper Widgets

### CommonLoader

The default loading widget — a centered circular progress indicator:

```dart
const CommonLoader()
```

**File location:** `lib/presentation/widgets/loader.dart`

### EmptyView

Shows when the data is empty (success state but no items):

```dart
EmptyView(
  title: 'No products found',     // optional custom title
  subtitle: 'Try a different search',  // optional subtitle
)
```

**File location:** `lib/presentation/widgets/empty_view.dart`

### ErrorView

Shows when there's an error:

```dart
ErrorView(
  errorMessage: 'Failed to load data',
  onRetry: () => bloc.add(const LoadProductsEvent()),
)
```

**File location:** `lib/presentation/widgets/error_view.dart`

## Related Docs

- [State Handlers](state-handlers.md) — How handlers manage state transitions
- [State Management](state-management.md) — ViewState and ProcessState
- [Widgets](widgets.md) — Other reusable widgets

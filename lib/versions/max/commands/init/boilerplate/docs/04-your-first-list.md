# Your First List

> You'll build a paginated list with search — the most common pattern in mobile apps — using `PaginatedListHandler` and `SliverListStateWidget`.

## What You'll Build

By the end of this tutorial, you'll have:
- A screen that shows a list of products from an API
- Automatic pagination (loads more items when you scroll to the bottom)
- A search bar that filters results from the server
- Loading spinners, error handling, and empty states — all automatic

## Prerequisites

- You've completed [Your First API Call](03-your-first-api-call.md) and understand DataState + BasicDataHandler
- You know the pattern: Repository → Handler → ViewState → Widget

## How Lists Are Different from Single Items

In the previous tutorial, you used `DataState<T>` + `BasicDataHandler` to fetch a single item. For lists, you use:

| Single Item | List |
|-------------|------|
| `DataState<T>` | `ListState<T>` |
| `BasicDataHandler` | `PaginatedListHandler` |
| `DataStateWidget` | `SliverListStateWidget` |
| Returns `NormalResponse<D>` | Returns `PaginationResponse<I>` |

The concepts are the same — the handler does all the work, you just tell it what to fetch and how to display it.

## Step 1: Create a Data Model

**Create file:** `lib/core/models/product_model.dart`

```dart
class ProductModel {
  String? id;
  String? name;
  double? price;
  String? imageUrl;

  ProductModel({
    this.id,
    this.name,
    this.price,
    this.imageUrl,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    name = json['name'];
    price = (json['price'] as num?)?.toDouble();
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image_url': imageUrl,
    };
  }
}
```

**Remember:** All fields are nullable, no `const`/`final`/`required`, and `fromJson` is a named constructor that assigns fields directly.

## Step 2: Add the API Endpoint and Repository

**In `lib/core/network/api/api_urls.dart`:**

```dart
static const String getProducts = '/api/products';
```

**Create file:** `lib/core/repositories/product_repository.dart`

```dart
import 'package:max_arch/core/models/product_model.dart';
import 'package:max_arch/core/models/response/pagination_response_model.dart';
import 'package:max_arch/core/network/api/api_client.dart';
import 'package:max_arch/core/network/api/api_urls.dart';

class ProductRepository {
  ProductRepository._();

  static Future<PaginationResponse<ProductModel>> getProducts({
    required int limit,
    required int offset,
    String? search,
  }) async {
    final rawResponse = await ApiClient.instance.get(
      ApiLinks.getProducts,
      queryParameters: {
        'limit': limit,
        'offset': offset,
        if (search != null) 'search': search,
      },
    );
    return rawResponse.getPaginationResponse<ProductModel>(
      dataParser: (data) => (data['data'] as List).map((e) => ProductModel.fromJson(e)).toList(),
    );
  }
}
```

**What's different from the single-item repository:**
- Instead of `NormalResponse<D>` + `getNormalResponse`, list repos return `PaginationResponse<I>` + `getPaginationResponse`
- The `dataParser` returns a `List<I>` directly — pagination metadata (`limit`, `offset`, `total`) is parsed automatically by `getPaginationResponse`
- Query parameters include `limit` and `offset` for pagination, and `search` for filtering

## Step 3: Generate a Screen

```bash
sg create screen product_list
```

## Step 4: Add ListState to Your BLoC State

**Update `product_list_state.dart`:**

```dart
part of 'product_list_bloc.dart';

class ProductListState extends BaseState {
  final ListState<ProductModel> productsState;

  const ProductListState({
    required this.productsState,
  });

  factory ProductListState.initial() => ProductListState(
    productsState: ListState.initial(
      isPaginated: true,
      hasSearch: true,
    ),
  );

  ProductListState copyWith({
    ListState<ProductModel>? productsState,
  }) => ProductListState(
    productsState: productsState ?? this.productsState,
  );

  @override
  List<Object?> get props => [productsState];
}
```

**What's happening:**
- `ListState.initial(isPaginated: true, hasSearch: true)` sets up the list with:
  - Pagination support (tracks limit, offset, total, canLoadMore)
  - A `searchController` (TextEditingController) for the search bar
  - Starts in loading state with an empty list

## Step 5: Create the Handler and Events in the BLoC

**Update `product_list_bloc.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:max_arch/core/models/product_model.dart';
import 'package:max_arch/core/models/view_states/list_state.dart';
import 'package:max_arch/core/models/view_states/view_state.dart';
import 'package:max_arch/core/repositories/product_repository.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';
import 'package:max_arch/core/utils/bloc/base_event.dart';
import 'package:max_arch/core/utils/bloc/base_state.dart';
import 'package:max_arch/core/utils/state_handlers/list/paginated_list_handler.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

class ProductListBloc extends BaseBloc<ProductListEvent, ProductListState> {
  ProductListBloc() : super(ProductListState.initial());

  late final _productsHandler = PaginatedListHandler<ProductModel>(
    bloc: this,
    getViewState: () => state.productsState,
    updateViewState: (newState) => emit(state.copyWith(productsState: newState)),
    repositoryCall: () => ProductRepository.getProducts(
      limit: state.productsState.paginationData!.limit,
      offset: state.productsState.paginationData!.offset,
      search: state.productsState.currentSearch,
    ),
    loadMoreEvent: () => const LoadMoreProductsEvent(),
  );

  @override
  List<ViewState> get viewStates => [state.productsState];

  @override
  void eventListeners() {
    on<LoadProductsEvent>((event, emit) => _productsHandler.load());
    on<LoadMoreProductsEvent>((event, emit) => _productsHandler.loadMore());
    on<SearchProductsEvent>((event, emit) => _productsHandler.search());
    on<RefreshProductsEvent>((event, emit) => _productsHandler.refresh());
  }

  @override
  void initState() {
    add(const LoadProductsEvent());  // Auto-load first page when screen opens
  }
}

extension ProductListExtension on BuildContext {
  ProductListBloc get productListBloc => BlocProvider.of<ProductListBloc>(this);
}
```

**What's different from BasicDataHandler:**
- `PaginatedListHandler` needs one extra thing: `loadMoreEvent` — this tells it which event to fire when more items need to be loaded
- `repositoryCall` passes pagination params from the current state: `limit`, `offset`, and `search`
- `initState()` fires the initial load automatically — no code needed in the widget
- You wire up 4 events: Load (first page), LoadMore (next page), Search (reset + reload), Refresh (reload from page 1)

**Update `product_list_event.dart`:**

```dart
part of 'product_list_bloc.dart';

abstract class ProductListEvent extends BaseEvent {
  const ProductListEvent();
}

class LoadProductsEvent extends ProductListEvent {
  const LoadProductsEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}

class LoadMoreProductsEvent extends ProductListEvent {
  const LoadMoreProductsEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}

class SearchProductsEvent extends ProductListEvent {
  const SearchProductsEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}

class RefreshProductsEvent extends ProductListEvent {
  const RefreshProductsEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}
```

## Step 6: Build the Screen with SliverListStateWidget

**Update `product_list_screen.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:max_arch/core/models/product_model.dart';
import 'package:max_arch/presentation/screens/product_list/logic/product_list_bloc.dart';
import 'package:max_arch/presentation/widgets/appbar.dart';
import 'package:max_arch/presentation/widgets/state_widgets/list/sliver_list_state_widget.dart';
import 'package:max_arch/presentation/widgets/text_field/common_text_form_field.dart';
import 'package:max_arch/presentation/widgets/text_field/common_text_field_controller.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListState();
}

class _ProductListState extends State<ProductListScreen> {
  late final bloc = context.productListBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.products.tr),
      body: CustomScrollView(
        slivers: [
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CommonTextFormField.search(
                textFieldController: TextFieldController(
                  controller: bloc.state.productsState.searchController!,
                ),
                hintText: AppStrings.searchProducts.tr,
                onChanged: (value) => bloc.add(const SearchProductsEvent()),
              ),
            ),
          ),

          // Product List
          SliverListStateWidget<ProductListBloc, ProductListState, ProductModel>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            listStateSelector: (state) => state.productsState,
            onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent()),
            onRetryError: () => bloc.add(const LoadProductsEvent()),
            itemBuilder: (context, product, index) {
              return ListTile(
                title: Text(product.name ?? AppStrings.notAvailable.tr),
                subtitle: Text('\$${product.price?.toStringAsFixed(2) ?? '0'}'),
                leading: CircleAvatar(child: Text(product.name?[0] ?? '?')),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

**What `SliverListStateWidget` does for you:**
- Shows a **loading spinner** while the first page loads
- Renders your **item list** when data arrives
- Shows a **"load more" spinner** at the bottom when scrolling down
- Automatically triggers `onLoadMore` when the user reaches the bottom
- Shows an **error view** with retry if the API fails
- Shows an **empty view** if no results are found
- All with **animated transitions** between states

**Key parameters:**
- `listStateSelector` — tells it which ListState to watch in the BLoC state
- `itemBuilder` — builds the widget for each item (like `ListView.builder`)
- `onLoadMore` — fires when the user scrolls to the bottom (triggers next page)
- `onRetryError` — fires when user taps retry on error screen
- `padding` — padding around the list

## How Pagination Works Under the Hood

You don't need to manage pagination yourself. Here's what happens automatically:

```
1. LoadProductsEvent fires
   → Handler calls API with offset: 0, limit: 12
   → Gets first 12 items + total count
   → ListState updated: items=[12 products], canLoadMore=true

2. User scrolls to bottom
   → SliverListStateWidget detects end of list
   → Calls onLoadMore → LoadMoreProductsEvent fires
   → Handler calls API with offset: 12, limit: 12
   → Gets next 12 items
   → ListState updated: items=[24 products], canLoadMore=true (or false if total reached)

3. User types in search
   → SearchProductsEvent fires
   → Handler resets pagination (offset back to 0)
   → Calls API with offset: 0, search: "query"
   → ListState updated: items=[search results], fresh pagination
```

All of this is handled by `PaginatedListHandler`. You just wire up the events.

## Quick Reference: Which Handler for Which List?

| I Need... | Use This Handler | State Type |
|-----------|-----------------|------------|
| A simple list (all items at once, no pagination) | `BasicListHandler` | `ListState<T>` |
| A paginated list (load more on scroll) | `PaginatedListHandler` | `ListState<T>` |
| A paginated list with filters | `FullListHandler` | `ListStateWithFilter<T, F>` |

## Common Mistakes

**"Pagination isn't working — it loads the first page but never loads more"**
Make sure you:
1. Passed `loadMoreEvent` to the handler: `loadMoreEvent: () => const LoadMoreProductsEvent()`
2. Added `onLoadMore` to the SliverListStateWidget: `onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent())`
3. Set `isPaginated: true` in `ListState.initial()`

**"I'm building the list manually instead of using SliverListStateWidget"**
Don't use `ListView.builder` or `BlocBuilder` to build your list from scratch. `SliverListStateWidget` handles loading, error, empty, pagination, and animation for you. If you build it manually, you'll have to write all of that yourself.

**"The search triggers an API call on every keystroke"**
The `PaginatedListHandler.search()` method has built-in debouncing. It waits for the user to stop typing before making the API call. You don't need to add your own debounce logic.

**"My list items don't update after I edit one"**
If you edit an item and need the list to reflect the change, call `_productsHandler.silentRefresh()`. This refreshes the data without showing a loading spinner, so the UI updates smoothly.

---

## What to Read Next

Go to **[Forms & Validation](05-forms-and-validation.md)** — you'll build a working form with text fields, validation, submit button with loading state, and error handling.

**Related reference docs:**
- [State Handlers](state-handlers.md) — Deep dive into all 5 handler types
- [State Widgets](state-widgets.md) — All widget options (list, grid, filter variants)
- [Models](models.md) — PaginationData, Wrapped, and other model details

# State Handlers — The Core Pipeline

> **This is the most important doc in the project.** Read this before writing any screen.
>
> Written in the easiest possible language for beginners.

## What Problem Do State Handlers Solve?

Without state handlers, every BLoC would have this **same boring code** repeated over and over:

```dart
// WITHOUT State Handlers — REPETITIVE and BORING
on<LoadProfile>((event, emit) async {
  emit(state.copyWith(profileState: state.profileState.copyWith(state: ProcessState.loading)));
  try {
    final response = await ProfileRepository.getProfile();
    if (response.isSuccess) {
      emit(state.copyWith(profileState: state.profileState.copyWith(
        state: ProcessState.success,
        data: Wrapped(response.data),
      )));
    } else {
      emit(state.copyWith(profileState: state.profileState.copyWith(
        state: ProcessState.error,
        errorMessage: response.message,
      )));
    }
  } catch (e) {
    emit(state.copyWith(profileState: state.profileState.copyWith(
      state: ProcessState.error,
      errorMessage: e.toString(),
    )));
  }
});
// ... and you'd repeat this for EVERY screen
```

With state handlers, the same thing becomes:

```dart
// WITH State Handlers — CLEAN and SIMPLE
late final _profileHandler = BasicDataHandler<UserModel>(
  bloc: this,
  getViewState: () => state.profileState,
  updateViewState: (newState) => emit(state.copyWith(profileState: newState)),
  repositoryCall: () => ProfileRepository.getProfile(),
);

on<LoadProfile>((event, emit) => _profileHandler.load());
on<RefreshProfile>((event, emit) => _profileHandler.refresh());
```

**That's it.** The handler does ALL the loading/error/success logic for you.

## The Full Pipeline

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   UI Event   │────>│   StateHandler   │────>│   StateWidget   │
│ (user taps)  │     │  (manages state) │     │ (auto-updates)  │
└─────────────┘     └──────────────────┘     └─────────────────┘
                            │
                            v
                    ┌──────────────────┐
                    │   Repository     │
                    │  (calls API)     │
                    └──────────────────┘
```

**In words:**
1. User taps something → View sends an **Event** to BLoC
2. BLoC calls the **StateHandler** method (load, refresh, etc.)
3. Handler calls the **Repository** to fetch data
4. Handler updates the **ViewState** (loading → success or error)
5. **StateWidget** sees the new state and automatically shows the right UI

## Available State Handlers

### Generic Type Legend

These letters appear everywhere in handlers and widgets. Learn them once:

| Letter | Meaning | Example |
|--------|---------|---------|
| `B` | BLoC class | `ProfileBloc` |
| `S` | BLoC State class | `ProfileState` |
| `D` | **D**ata model — the single object inside `NormalResponse<D>` and `DataState<D>` | `UserModel` |
| `I` | **I**tem model — one element of a list inside `PaginationResponse<I>` and `ListState<I>` | `ProductModel` |
| `F` | **F**ilter model — extends `FilterModel`, used by filtered handlers | `ProductFilter` |

| Handler | Use When | State Type |
|---------|----------|------------|
| `BasicDataHandler<D>` | Single object, no filters | `DataState<D>` |
| `FilteredDataHandler<D, F>` | Single object with filters | `DataStateWithFilter<D, F>` |
| `BasicListHandler<I>` | Simple list (load all at once, no pagination) | `ListState<I>` |
| `PaginatedListHandler<I>` | Paginated list (load more on scroll) | `ListState<I>` |
| `FullListHandler<I, F>` | Paginated list with filters | `ListStateWithFilter<I, F>` |

## Decision Tree: Which Handler Do I Use?

```
Is your data a SINGLE OBJECT or a LIST?

SINGLE OBJECT:
├── Does it have filters? → FilteredDataHandler
└── No filters? → BasicDataHandler

LIST:
├── Does the API support pagination?
│   ├── YES + needs filters? → FullListHandler
│   └── YES + no filters? → PaginatedListHandler
│
└── No pagination (load everything at once)?
    └── BasicListHandler
```

---

## 1. BasicDataHandler

**Use when:** You're showing a single object (profile, settings, detail screen).

**File location:** `lib/core/utils/state_handlers/data/basic_data_handler.dart`

### Constructor

```dart
BasicDataHandler<D>({
  required BaseBloc bloc,                                    // your BLoC instance
  required DataState<D> Function() getViewState,             // how to read current state
  required void Function(DataState<D>) updateViewState,      // how to write new state
  required Future<NormalResponse<D>> Function() repositoryCall,  // the API call
})
```

### Methods

| Method | What Happens |
|--------|-------------|
| `load()` | Sets loading → calls API → sets success or error |
| `refresh()` | Keeps data visible → calls API → updates data |
| `silentRefresh()` | Calls API without any loading indicator → updates data quietly |

### Full Example: User Profile Screen

**Step 1: BLoC State** (contains a `DataState<UserModel>` as a field)

```dart
part of 'profile_bloc.dart';

class ProfileState extends BaseState {
  final DataState<UserModel> profileState;

  const ProfileState({required this.profileState});

  factory ProfileState.initial() => ProfileState(
    profileState: DataState.initial(),
  );

  ProfileState copyWith({DataState<UserModel>? profileState}) => ProfileState(
    profileState: profileState ?? this.profileState,
  );

  @override
  List<Object?> get props => [profileState];
}
```

**Step 2: Events**

```dart
part of 'profile_bloc.dart';

abstract class ProfileEvent extends BaseEvent {
  const ProfileEvent();
}

class LoadProfileEvent extends ProfileEvent {
  const LoadProfileEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}

class RefreshProfileEvent extends ProfileEvent {
  const RefreshProfileEvent();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};
}
```

**Step 3: BLoC with Handler**

```dart
class ProfileBloc extends BaseBloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileState.initial());

  late final _profileHandler = BasicDataHandler<UserModel>(
    bloc: this,
    getViewState: () => state.profileState,
    updateViewState: (newState) => emit(state.copyWith(profileState: newState)),
    repositoryCall: () => ProfileRepository.getProfile(),
  );

  @override
  List<ViewState> get viewStates => [state.profileState];

  @override
  void eventListeners() {
    on<LoadProfileEvent>((event, emit) => _profileHandler.load());
    on<RefreshProfileEvent>((event, emit) => _profileHandler.refresh());
  }
}

extension ProfileExtension on BuildContext {
  ProfileBloc get profileBloc => BlocProvider.of<ProfileBloc>(this);
}
```

**Step 4: Screen with DataStateWidget**

```dart
DataStateWidget<ProfileBloc, ProfileState, UserModel>(
  viewStateSelector: (state) => state.profileState,
  dataSelector: (state) => state.profileState.data!,
  onRetryError: () => bloc.add(const LoadProfileEvent()),
  child: (user) {
    return Text('${AppStrings.hello.tr}, ${user.name ?? AppStrings.notAvailable.tr}!');
  },
)
```

---

## 2. FilteredDataHandler

**Use when:** Single object + the user can apply filters (like a dashboard with date range).

**File location:** `lib/core/utils/state_handlers/data/filtered_data_handler.dart`

### Extra methods on top of BasicDataHandler:

| Method | What Happens |
|--------|-------------|
| Everything from BasicDataHandler | load, refresh, silentRefresh |
| `updateFilter(filter)` | Updates the filter → reloads data with new filter |
| `clearFilters()` | Clears the filter → reloads data |
| `search()` | Reloads with the current search text |

---

## 3. BasicListHandler

**Use when:** Simple list, no pagination. Load all items at once and show them.

**File location:** `lib/core/utils/state_handlers/list/basic_list_handler.dart`

### Constructor

```dart
BasicListHandler<I>({
  required BaseBloc bloc,
  required ListState<I> Function() getViewState,
  required void Function(ListState<I>) updateViewState,
  required Future<PaginationResponse<I>> Function() repositoryCall,
})
```

### Methods

| Method | What Happens |
|--------|-------------|
| `load()` | Sets loading → calls API → sets items + success or error |
| `refresh()` | Keeps items visible → calls API → replaces items |
| `silentRefresh()` | Quietly refreshes without any indicator |

---

## 4. PaginatedListHandler

**Use when:** Large list where the API returns pages of data.

**File location:** `lib/core/utils/state_handlers/list/paginated_list_handler.dart`

### Constructor

```dart
PaginatedListHandler<I>({
  required BaseBloc bloc,
  required ListState<I> Function() getViewState,
  required void Function(ListState<I>) updateViewState,
  required Future<PaginationResponse<I>> Function() repositoryCall,
  required dynamic Function() loadMoreEvent,   // event to fire for next page
})
```

### Methods

| Method | What Happens |
|--------|-------------|
| `load()` | Loads page 1 → sets items |
| `loadMore()` | Loads next page → **appends** items to existing list |
| `refresh()` | Resets to page 1 → loads fresh data |
| `silentRefresh()` | Quietly refreshes from page 1 |
| `search()` | Resets to page 1 → loads with current search text |

### How pagination works

```
Page 1: Items [1, 2, 3, ..., 12]     → state.items = [1-12]
User scrolls down...
Page 2: Items [13, 14, ..., 24]      → state.items = [1-24]  (APPENDED!)
User scrolls down...
Page 3: Items [25, 26]               → state.items = [1-26]  (APPENDED!)
No more pages → canLoadMore is false → loadMore does nothing
```

### Full Example: Products List

```dart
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
}
```

---

## 5. FullListHandler

**Use when:** Paginated list with filters (e.g., products list with category filter + search + pagination).

**File location:** `lib/core/utils/state_handlers/list/full_list_handler.dart`

### Extra methods on top of PaginatedListHandler:

| Method | What Happens |
|--------|-------------|
| Everything from PaginatedListHandler | load, loadMore, refresh, search |
| `updateFilter(filter)` | Updates filter → resets to page 1 → reloads |
| `clearFilters()` | Clears filter → resets to page 1 → reloads |

---

## How StateHandler Connects to StateWidget

The final piece — the UI widget automatically handles all states:

```dart
// For single data — DataStateWidget
DataStateWidget<ProfileBloc, ProfileState, UserModel>(
  viewStateSelector: (state) => state.profileState,
  dataSelector: (state) => state.profileState.data!,
  onRetryError: () => bloc.add(const LoadProfileEvent()),
  child: (user) => Text(user.name),
)

// For lists — SliverListStateWidget
SliverListStateWidget<ProductListBloc, ProductListState, ProductModel>(
  padding: const EdgeInsets.all(16),
  listStateSelector: (state) => state.productsState,
  onLoadMore: (state) => bloc.add(const LoadMoreProductsEvent()),
  onRetryError: () => bloc.add(const LoadProductsEvent()),
  itemBuilder: (context, product, index) => ProductTile(product: product),
)
```

**What the widget does automatically:**

| State | Widget Shows |
|-------|-------------|
| `loading` | Full-screen `CommonLoader` |
| `success` + empty data | `EmptyView` (no data illustration) |
| `success` + has data | Your custom content widget |
| `error` | `ErrorView` with retry button |

## Complete Recipe: From Zero to Working Screen

```
1. Create your Model (e.g., ProductModel with fromJson)
2. Create your Repository method (returns NormalResponse<D> for single objects, PaginationResponse<I> for lists)
3. Generate the screen with `sg create screen product_list`
4. Add ViewState field to your BLoC state:
   - DataState<T> for single items
   - ListState<T> for lists
5. Create the StateHandler in your BLoC:
   - Tell it: bloc, getViewState, updateViewState, repositoryCall
6. Wire events to handler methods:
   - on<Load>(...) → handler.load()
   - on<LoadMore>(...) → handler.loadMore()  (for paginated lists)
7. Register viewStates for auto-disposal:
   - @override List<ViewState> get viewStates => [state.yourState];
8. Use the StateWidget in your screen:
   - DataStateWidget for single items
   - SliverListStateWidget for lists
9. Done! Loading, error, empty, success — all handled automatically.
```

## Related Docs

- [State Management](state-management.md) — ViewState and ProcessState explained
- [State Widgets](state-widgets.md) — All available state-aware widgets
- [Reactor](reactor.md) — Lightweight reactive state without BLoC
- [Repositories](repositories.md) — How to create repository methods

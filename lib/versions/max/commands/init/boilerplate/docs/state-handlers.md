# State Handlers — The Core Pipeline

> ⭐ **This is the most important doc in the project.** Read this before writing any screen.
>
> Written in the easiest possible language for beginners.

## 🤔 What Problem Do State Handlers Solve?

Without state handlers, every BLoC would have this **same boring code** repeated over and over:

```dart
// ❌ WITHOUT State Handlers — REPETITIVE and BORING
on<LoadProfile>((event, emit) async {
  emit(state.copyWith(processState: ProcessState.loading));
  try {
    final user = await repository.getProfile();
    emit(state.copyWith(processState: ProcessState.success, data: user));
  } catch (e) {
    emit(state.copyWith(processState: ProcessState.error, error: e.toString()));
  }
});

on<RefreshProfile>((event, emit) async {
  emit(state.copyWith(processState: ProcessState.refreshing));
  try {
    final user = await repository.getProfile();
    emit(state.copyWith(processState: ProcessState.success, data: user));
  } catch (e) {
    emit(state.copyWith(processState: ProcessState.success, error: e.toString()));
    // Note: Keep old data on refresh failure!
  }
});
// ... and so on for every single screen ���
```

With state handlers, the same thing becomes:

```dart
// ✅ WITH State Handlers — CLEAN and SIMPLE
late final _profileHandler = BasicDataHandler<ProfileState, UserModel>(
  emit: emit,
  getState: () => state,
  apiCall: () => repository.getProfile(),
);

on<LoadProfile>((event, emit) => _profileHandler.load());
on<RefreshProfile>((event, emit) => _profileHandler.refresh());
```

**That's it.** The handler does ALL the loading/error/success/refreshing logic for you.

## 🎯 The Full Pipeline

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   UI Event   │────▶│   StateHandler   │────▶│   StateWidget   │
│ (user taps)  │     │  (manages state) │     │ (auto-updates)  │
└─────────────┘     └──────────────────┘     └─────────────────┘
                            │
                            ▼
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

## 📋 Available State Handlers

| Handler | Use When | State Type |
|---------|----------|------------|
| `BasicDataHandler` | Single object, no filters | `DataState<T>` |
| `FilteredDataHandler` | Single object with filters | `DataStateWithFilter<T, F>` |
| `BasicListHandler` | Simple list (load all at once) | `ListState<T>` |
| `FullListHandler` | List with client-side search | `ListState<T>` |
| `PaginatedListHandler` | Large list with pagination | `ListState<T>` |

## 🔑 Decision Tree: Which Handler Do I Use?

```
Is your data a SINGLE OBJECT or a LIST?

SINGLE OBJECT:
├── Does it have filters? → FilteredDataHandler
└── No filters? → BasicDataHandler

LIST:
├── Does the API support pagination (page numbers)?
│   └── YES → PaginatedListHandler
│
├── Do you load ALL items at once but need search?
│   └── YES → FullListHandler
│
└── Just a simple list, no search, no pagination?
    └── BasicListHandler
```

---

## 1️⃣ BasicDataHandler

**Use when:** You're showing a single object (profile, settings, detail screen).

### What it does for you:

| Method | What Happens |
|--------|-------------|
| `load()` | Sets loading → calls API → sets success or error |
| `refresh()` | Sets refreshing (keeps data visible) → calls API → updates |
| `silentRefresh()` | Calls API without any loading indicator → updates data quietly |

### Full Example: User Profile Screen

**Step 1: Create the State**

```dart
class ProfileState extends DataState<UserModel> {
  const ProfileState({
    super.processState = ProcessState.loading,
    super.data,
    super.error = '',
  });

  @override
  ProfileState copyWith({
    ProcessState? processState,
    UserModel? data,
    String? error,
  }) {
    return ProfileState(
      processState: processState ?? this.processState,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}
```

**Step 2: Create the Events**

```dart
abstract class ProfileEvent {}
class LoadProfile extends ProfileEvent {}
class RefreshProfile extends ProfileEvent {}
```

**Step 3: Create the BLoC with Handler**

```dart
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _repository;

  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<LoadProfile>((event, emit) => _profileHandler.load());
    on<RefreshProfile>((event, emit) => _profileHandler.refresh());
  }

  late final _profileHandler = BasicDataHandler<ProfileState, UserModel>(
    emit: emit,
    getState: () => state,
    apiCall: () => _repository.getProfile(),
  );
}
```

**Step 4: Use in the View**

```dart
class ProfileView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(context.read<AuthRepository>())
        ..add(LoadProfile()),
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          return ViewStateWidget(
            processState: state.processState,
            error: state.error,
            onRetry: () => context.profileBloc.add(LoadProfile()),
            successWidget: ProfileContent(user: state.data!),
          );
        },
      ),
    );
  }
}
```

---

## 2️⃣ FilteredDataHandler

**Use when:** Single object + the user can apply filters (like a dashboard with date range).

### Extra method:

| Method | What Happens |
|--------|-------------|
| Everything from BasicDataHandler | Same as above |
| `applyFilter(filter)` | Updates filter → sets loading → calls API with filter → success or error |

### Example:

```dart
late final _dashboardHandler = FilteredDataHandler<DashboardState, DashboardData, DateFilter>(
  emit: emit,
  getState: () => state,
  apiCall: () => _repository.getDashboard(filter: state.filter),
);

// Usage
on<ApplyFilter>((event, emit) => _dashboardHandler.applyFilter(event.filter));
```

---

## 3️⃣ BasicListHandler

**Use when:** Simple list, no pagination, no search. Just load and show.

### What it does:

| Method | What Happens |
|--------|-------------|
| `load()` | Sets loading → calls API → sets items + success or error |
| `refresh()` | Keeps items visible → calls API → replaces items |
| `silentRefresh()` | Quietly refreshes the list without any indicator |

### Example: Notifications List

```dart
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final MiscRepository _repository;

  NotificationsBloc(this._repository) : super(const NotificationsState()) {
    on<LoadNotifications>((event, emit) => _listHandler.load());
    on<RefreshNotifications>((event, emit) => _listHandler.refresh());
  }

  late final _listHandler = BasicListHandler<NotificationsState, NotificationModel>(
    emit: emit,
    getState: () => state,
    apiCall: () => _repository.getNotifications(),
  );
}
```

---

## 4️⃣ FullListHandler

**Use when:** You load ALL items at once, but need to **search/filter on the client side** (without hitting the API again).

### What it does:

| Method | What Happens |
|--------|-------------|
| Everything from BasicListHandler | Same as above |
| `search(query)` | Filters the local list by query (no API call!) |
| `clearSearch()` | Shows all items again |

### How search works internally:

```
1. User types "john" in search box
2. FullListHandler has ALL items stored in memory
3. It filters items where name contains "john"
4. Emits state with only matching items
5. User clears search → shows all items again
```

### Example: Country Picker

```dart
late final _countriesHandler = FullListHandler<CountriesState, CountryModel>(
  emit: emit,
  getState: () => state,
  apiCall: () => _repository.getCountries(),
  searchFilter: (country, query) =>
    country.name.toLowerCase().contains(query.toLowerCase()),
);

// Usage
on<SearchCountries>((event, emit) => _countriesHandler.search(event.query));
on<ClearSearch>((event, emit) => _countriesHandler.clearSearch());
```

---

## 5️⃣ PaginatedListHandler

**Use when:** Large list where the API returns pages of data (page 1, page 2, etc.).

### What it does:

| Method | What Happens |
|--------|-------------|
| `load()` | Loads page 1 → sets items |
| `refresh()` | Resets to page 1 → loads fresh data |
| `loadMore()` | Loads next page → **appends** items to existing list |
| `search(query)` | Resets to page 1 → loads with search query |

### How pagination works:

```
Page 1: Items [1, 2, 3, 4, 5]       → state.items = [1-5]
User scrolls down...
Page 2: Items [6, 7, 8, 9, 10]      → state.items = [1-10]  (APPENDED!)
User scrolls down...
Page 3: Items [11, 12]              → state.items = [1-12]  (APPENDED!)
No more pages → loadMore does nothing
```

### Example: Products List

```dart
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductRepository _repository;

  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<LoadProducts>((event, emit) => _listHandler.load());
    on<RefreshProducts>((event, emit) => _listHandler.refresh());
    on<LoadMoreProducts>((event, emit) => _listHandler.loadMore());
    on<SearchProducts>((event, emit) => _listHandler.search(event.query));
  }

  late final _listHandler = PaginatedListHandler<ProductsState, ProductModel>(
    emit: emit,
    getState: () => state,
    apiCall: (page) => _repository.getProducts(page: page, query: state.query),
  );
}
```

---

## 🎨 How StateHandler Connects to StateWidget

The final piece — the UI widget automatically handles all states:

```dart
// For single data
ViewStateWidget(
  processState: state.processState,
  error: state.error,
  onRetry: () => bloc.add(LoadProfile()),
  successWidget: ProfileContent(user: state.data!),
)

// For lists
SliverListStateWidget<UserModel>(
  state: state,                           // Your ListState
  onRetry: () => bloc.add(LoadUsers()),
  onLoadMore: () => bloc.add(LoadMoreUsers()),
  itemBuilder: (context, user, index) => UserTile(user: user),
)
```

**What the widget does automatically:**

| ProcessState | Widget Shows |
|-------------|-------------|
| `loading` | Full-screen `CommonLoader` |
| `success` + empty data | `EmptyView` (no data illustration) |
| `success` + has data | Your custom content widget |
| `error` | `ErrorView` with retry button |
| `refreshing` | Your content + subtle loading indicator |

## 📝 Complete Recipe: From Zero to Working Screen

```
1. Create your Model (e.g., UserModel)
2. Create your State (extends DataState or ListState)
3. Create your Events (LoadX, RefreshX, etc.)
4. Create your BLoC
   - Instantiate the right StateHandler
   - Map events to handler methods
5. Create your View
   - Use ViewStateWidget or SliverListStateWidget
   - Done! Loading/error/empty/success all handled automatically
```

## 📚 Related Docs

- [State Management](state-management.md) — ViewState and ProcessState explained
- [State Widgets](state-widgets.md) — All available state-aware widgets
- [Reactor](reactor.md) — Cross-BLoC state sync
- [Repositories](repositories.md) — How to create repository methods

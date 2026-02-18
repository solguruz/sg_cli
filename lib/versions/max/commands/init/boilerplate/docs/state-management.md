# State Management

> This guide explains how state management works in Max Architecture using **BLoC + ViewState** pattern. Written for beginners — no prior BLoC knowledge needed.

## 🤔 What is "State"?

Think of **state** as "what's happening right now" on a screen.

For example, a screen that shows a user's profile has these possible states:
- ⏳ **Loading** — We're fetching the data from the API
- ✅ **Success** — Data arrived! Show the profile
- ❌ **Error** — Something went wrong. Show error message
- 🔄 **Refreshing** — We already have data, but we're getting fresh data

Max Architecture has a built-in system to handle all of this automatically.

## 🚦 ProcessState — The Traffic Light

`ProcessState` is an enum that tracks what's happening:

```dart
enum ProcessState {
  loading,        // ⏳ First time loading (show full-screen loader)
  success,        // ✅ Data loaded successfully
  error,          // ❌ Something went wrong
  refreshing,     // 🔄 Refreshing in background (don't hide existing data)
}
```

**Real-world analogy**: Think of it like a traffic light for your data:
- 🔴 `loading` = Red light — stop and wait, show a loader
- 🟢 `success` = Green light — go! show the data
- 🔴 `error` = Red light — stop, show what went wrong
- 🟡 `refreshing` = Yellow light — keep showing data but update quietly

## 📦 ViewState — The State Container

`ViewState` is the base class that wraps your data with a `ProcessState`:

```dart
// You don't use ViewState directly — use DataState or ListState instead
abstract class ViewState {
  ProcessState get processState;
  String get error;
}
```

### DataState — For Single Objects

Use `DataState` when your screen shows **one thing** (a profile, a settings page, a detail screen):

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

**What's inside DataState?**
- `processState` — Is it loading? Success? Error?
- `data` — Your actual data (e.g., `UserModel`)
- `error` — Error message string (empty if no error)
- `copyWith()` — Creates a new state with some values changed

### ListState — For Lists of Items

Use `ListState` when your screen shows a **list of items** (users list, products, notifications):

```dart
class UsersListState extends ListState<UserModel> {
  const UsersListState({
    super.processState = ProcessState.loading,
    super.items = const [],
    super.error = '',
    super.paginationData,
    super.query = '',
  });

  @override
  UsersListState copyWith({
    ProcessState? processState,
    List<UserModel>? items,
    String? error,
    PaginationDataModel? paginationData,
    String? query,
  }) {
    return UsersListState(
      processState: processState ?? this.processState,
      items: items ?? this.items,
      error: error ?? this.error,
      paginationData: paginationData ?? this.paginationData,
      query: query ?? this.query,
    );
  }
}
```

**What's extra in ListState?**
- `items` — The list of data (e.g., `List<UserModel>`)
- `paginationData` — Tracks current page, total pages, has more data
- `query` — Search query string (for search functionality)

### DataStateWithFilter — Single Object + Filters

Use this when you have a detail screen with filter options:

```dart
class DashboardState extends DataStateWithFilter<DashboardModel, DashboardFilter> {
  // ... same pattern but with filter field
}
```

### ListStateWithFilter — List + Filters

Use this when you have a searchable/filterable list:

```dart
class ProductsState extends ListStateWithFilter<ProductModel, ProductFilter> {
  // ... same pattern but with filter field
}
```

## 🧠 How States Flow Through BLoC

Here's the lifecycle of a state:

```
1. Screen opens
   → BLoC starts with: ProfileState(processState: loading)
   → Widget shows: Loader ⏳

2. API call succeeds
   → BLoC emits: ProfileState(processState: success, data: user)
   → Widget shows: Profile content ✅

3. User pulls to refresh
   → BLoC emits: ProfileState(processState: refreshing, data: user)
   → Widget shows: Profile content + subtle refresh indicator 🔄

4. Refresh fails
   → BLoC emits: ProfileState(processState: success, data: user, error: 'Failed')
   → Widget shows: Profile content + error toast ❌
   → Note: We keep showing the old data! We don't destroy the UI.

5. First load fails
   → BLoC emits: ProfileState(processState: error, error: 'No internet')
   → Widget shows: Full-screen error with retry button ❌
```

## 🔑 The copyWith Pattern

**Why copyWith?** Because BLoC states are immutable (can't be changed after creation). So to "update" a state, we create a new copy with the changes:

```dart
// ❌ WRONG — you can't do this
state.processState = ProcessState.success;

// ✅ RIGHT — create a new state with changes
emit(state.copyWith(
  processState: ProcessState.success,
  data: userData,
));
```

## 🎯 Decision Tree: Which State Do I Use?

```
Does your screen show a LIST of items?
├── YES → Does it have filters/sorting?
│   ├── YES → ListStateWithFilter
│   └── NO  → ListState
│
└── NO (single object/detail) → Does it have filters?
    ├── YES → DataStateWithFilter
    └── NO  → DataState
```

## 📄 Creating a New State

### Step 1: Create your state class

```dart
// In your BLoC file or a separate state file
class MyScreenState extends DataState<MyModel> {
  const MyScreenState({
    super.processState = ProcessState.loading,
    super.data,
    super.error = '',
  });

  @override
  MyScreenState copyWith({
    ProcessState? processState,
    MyModel? data,
    String? error,
  }) {
    return MyScreenState(
      processState: processState ?? this.processState,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}
```

### Step 2: Use it in your BLoC

```dart
class MyScreenBloc extends Bloc<MyScreenEvent, MyScreenState> {
  MyScreenBloc() : super(const MyScreenState()) {
    // Register event handlers here
  }
}
```

### Step 3: The StateHandler will manage transitions

Don't write loading/error logic manually. Use **State Handlers** (see [state-handlers.md](state-handlers.md)).

## 🔗 The WrappedModel Pattern

Sometimes you need extra UI-specific data attached to your model. `WrappedModel` wraps your API model with local state:

```dart
class WrappedModel<T> {
  final T data;
  // Add any UI-specific fields here

  const WrappedModel({required this.data});
}
```

Use this when you need to track things like "is this item selected?" or "is this expanded?" alongside your API data.

## 📚 Next Steps

- [State Handlers](state-handlers.md) — Learn how handlers automate state transitions (the most important doc!)
- [State Widgets](state-widgets.md) — Widgets that auto-switch based on state
- [Reactor](reactor.md) — Cross-BLoC state synchronization

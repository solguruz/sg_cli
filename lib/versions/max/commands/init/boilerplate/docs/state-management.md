# State Management

> This guide explains how state management works in Max Architecture using **BLoC + ViewState** pattern. Written for beginners — no prior BLoC knowledge needed.

## What is "State"?

Think of **state** as "what's happening right now" on a screen.

For example, a screen that shows a user's profile has these possible states:
- **Loading** — We're fetching the data from the API
- **Success** — Data arrived! Show the profile
- **Error** — Something went wrong. Show error message

Max Architecture has a built-in system to handle all of this automatically.

## ProcessState — The Traffic Light

`ProcessState` is an enum that tracks what's happening:

```dart
enum ProcessState {
  loading,        // First time loading (show full-screen loader)
  success,        // Data loaded successfully
  error,          // Something went wrong
}
```

**Real-world analogy**: Think of it like a traffic light for your data:
- `loading` = Red light — stop and wait, show a loader
- `success` = Green light — go! show the data
- `error` = Red light — stop, show what went wrong

**File location:** `lib/core/enums/process_state.dart`

## ViewState — The State Container

`ViewState` is the abstract base class that wraps your data with a `ProcessState`:

```dart
abstract class ViewState extends Equatable {
  ProcessState get state;         // loading, success, or error
  String? get errorMessage;       // error text (null if no error)

  bool get isLoading => state == ProcessState.loading;
  bool get hasError => state == ProcessState.error;
  bool get isSuccess => state == ProcessState.success;
  bool get hasData;               // true if data is available
  bool get isEmpty;               // true if success but no data

  void dispose();                 // cleanup (e.g., dispose search controllers)
}
```

You don't use `ViewState` directly — you use `DataState` or `ListState` instead.

**File location:** `lib/core/models/view_states/view_state.dart`

### Generic Type Legend

| Letter | Meaning | Example |
|--------|---------|---------|
| `D` | **D**ata model — the single object fetched via `NormalResponse<D>` | `UserModel` |
| `I` | **I**tem model — one element of a list fetched via `PaginationResponse<I>` | `ProductModel` |
| `F` | **F**ilter model — extends `FilterModel` | `ProductFilter` |

### DataState — For Single Objects

Use `DataState<D>` when your screen shows **one thing** (a profile, a settings page, a detail screen):

```dart
// DataState is a generic class — D is your data type
DataState<UserModel>

// Create an initial state (starts in loading with no data)
DataState<UserModel>.initial()

// Create with search support
DataState<UserModel>.initial(hasSearch: true)
```

**What's inside DataState:**
- `state` — Is it loading? Success? Error? (`ProcessState`)
- `data` — Your actual data (e.g., `UserModel?` — null until loaded)
- `errorMessage` — Error message string (null if no error)
- `searchController` — A `TextEditingController` for search (only if `hasSearch: true`)
- `currentSearch` — The current search text (trimmed, null if empty)
- `copyWith()` — Creates a new state with some values changed

**File location:** `lib/core/models/view_states/data_state.dart`

### ListState — For Lists of Items

Use `ListState<I>` when your screen shows a **list of items** (users list, products, notifications):

```dart
// Create a paginated list with search
ListState<ProductModel>.initial(
  isPaginated: true,      // enables pagination tracking
  hasSearch: true,        // creates a searchController
  pageLimit: 12,          // items per page (default: kPaginationLimit = 12)
)

// Simple list without pagination
ListState<NotificationModel>.initial(isPaginated: false)
```

**What's inside ListState:**
- `items` — The list of data (e.g., `List<ProductModel>`)
- `state` — Loading, success, or error
- `errorMessage` — Error message (null if no error)
- `paginationData` — Tracks `limit`, `offset`, `total`, and `canLoadMore` (only if `isPaginated: true`)
- `isLoadingMore` — True while loading the next page
- `searchController` — A `TextEditingController` for search (only if `hasSearch: true`)
- `currentSearch` — The current search text
- `canLoadMore` — True if there are more pages to load

**File location:** `lib/core/models/view_states/list_state.dart`

### DataStateWithFilter and ListStateWithFilter

When you need filters on top of your data or list:

```dart
// Single item with filters
DataStateWithFilter<DashboardModel, DashboardFilter>

// List with filters
ListStateWithFilter<ProductModel, ProductFilter>
```

These extend `DataState` and `ListState` respectively, adding a `filter` field of type `F extends FilterModel`.

**File locations:**
- `lib/core/models/view_states/data_state_with_filter.dart`
- `lib/core/models/view_states/list_state_with_filter.dart`

## How ViewStates Fit Into BLoC

**Important:** In Max Architecture, your BLoC state does NOT extend DataState or ListState. Instead, your BLoC state extends `BaseState` and **contains** a DataState or ListState as a field.

Here's the pattern:

```dart
// Your BLoC state file (e.g., profile_state.dart)
part of 'profile_bloc.dart';

class ProfileState extends BaseState {
  final DataState<UserModel> profileState;    // ← ViewState is a FIELD, not a parent class

  const ProfileState({
    required this.profileState,
  });

  factory ProfileState.initial() => ProfileState(
    profileState: DataState.initial(),         // ← Starts in loading state
  );

  ProfileState copyWith({
    DataState<UserModel>? profileState,
  }) => ProfileState(
    profileState: profileState ?? this.profileState,
  );

  @override
  List<Object?> get props => [profileState];
}
```

**Why a field instead of extending?** Because one screen might have MULTIPLE ViewStates. For example, a dashboard screen might show a user profile AND a list of recent orders:

```dart
class DashboardState extends BaseState {
  final DataState<UserModel> userState;          // single item
  final ListState<OrderModel> recentOrdersState; // list

  const DashboardState({
    required this.userState,
    required this.recentOrdersState,
  });

  factory DashboardState.initial() => DashboardState(
    userState: DataState.initial(),
    recentOrdersState: ListState.initial(isPaginated: true),
  );

  // copyWith, props...
}
```

## How States Flow Through BLoC

Here's the lifecycle of a state:

```
1. Screen opens
   → BLoC starts with: ProfileState(profileState: DataState(state: loading))
   → Widget shows: Loader

2. API call succeeds
   → Handler updates: profileState with data + state: success
   → BLoC emits new ProfileState
   → Widget shows: Profile content

3. User pulls to refresh
   → Handler calls silentRefresh() — keeps existing data visible
   → API responds → handler updates data
   → Widget shows: Updated profile content (no loader flash)

4. First load fails
   → Handler updates: profileState with errorMessage + state: error
   → Widget shows: Full-screen error with retry button
```

## The copyWith Pattern

**Why copyWith?** Because BLoC states are immutable (can't be changed after creation). To "update" a state, you create a new copy with the changes:

```dart
// WRONG — you can't mutate state directly
state.profileState.state = ProcessState.success;

// RIGHT — the handler creates a new state via copyWith
// (You don't write this — the StateHandler does it for you)
emit(state.copyWith(
  profileState: state.profileState.copyWith(
    data: Wrapped(userData),
    state: ProcessState.success,
  ),
));
```

**Note:** DataState uses the `Wrapped<D?>` pattern in `copyWith` to distinguish between "set data to null" and "don't change data". This is handled by the state handler — you rarely need to call `copyWith` on a DataState directly.

**File location for Wrapped:** `lib/core/models/wrapped_model.dart`

## Decision Tree: Which ViewState Do I Use?

```
Does your screen show a LIST of items?
├── YES → Does it have filters/sorting?
│   ├── YES → ListStateWithFilter<I, F>
│   └── NO  → ListState<I>
│
└── NO (single object/detail) → Does it have filters?
    ├── YES → DataStateWithFilter<D, F>
    └── NO  → DataState<D>
```

## Registering ViewStates for Auto-Disposal

Every ViewState with a `searchController` needs to be disposed when the screen closes. Override `viewStates` in your BLoC to handle this automatically:

```dart
class ProfileBloc extends BaseBloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileState.initial());

  @override
  List<ViewState> get viewStates => [state.profileState];  // ← auto-disposed on close()

  // ... rest of BLoC
}
```

If you skip this, `searchController` will leak memory.

## Next Steps

- [State Handlers](state-handlers.md) — Learn how handlers automate state transitions (the most important doc!)
- [State Widgets](state-widgets.md) — Widgets that auto-switch based on state
- [Reactor](reactor.md) — Lightweight reactive state for simple cases

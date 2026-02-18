# State Widgets

> Widgets that automatically show the right UI (loading, error, empty, content) based on your ViewState.

## 🤔 What Are State Widgets?

State widgets are **smart UI components** that look at your `ProcessState` and automatically decide what to show:

| ProcessState | What the Widget Shows |
|-------------|----------------------|
| `loading` | Full-screen loader (`CommonLoader`) |
| `success` + no data | Empty state illustration (`EmptyView`) |
| `success` + has data | Your custom content widget |
| `error` | Error illustration + retry button (`ErrorView`) |
| `refreshing` | Your content + subtle refresh indicator |

**You never write `if/else` for loading states again.**

## 📋 Available State Widgets

| Widget | Use For |
|--------|---------|
| `ViewStateWidget` | Single object screens (profile, detail, settings) |
| `SliverListStateWidget` | Lists (scrollable, pull-to-refresh ready) |
| `SliverListStateWithFilterWidget` | Lists with filter chips above the list |
| `SliverGridStateWidget` | Grids of items |
| `SliverGridStateWithFilterWidget` | Grids with filter chips |

## 1️⃣ ViewStateWidget

**Use when:** Showing a single object (not a list).

```dart
BlocBuilder<ProfileBloc, ProfileState>(
  builder: (context, state) {
    return ViewStateWidget(
      processState: state.processState,
      error: state.error,
      onRetry: () => context.profileBloc.add(LoadProfile()),
      successWidget: ProfileContent(user: state.data!),
    );
  },
)
```

**What happens:**
- `loading` → Shows `CommonLoader` (centered spinner)
- `error` → Shows `ErrorView` with error message + "Retry" button
- `success` → Shows your `ProfileContent` widget
- `refreshing` → Shows your `ProfileContent` widget (data stays visible)

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `processState` | `ProcessState` | ✅ | Current state |
| `error` | `String` | ✅ | Error message |
| `onRetry` | `VoidCallback` | ✅ | Called when user taps retry |
| `successWidget` | `Widget` | ✅ | Widget to show on success |
| `loadingWidget` | `Widget?` | ❌ | Custom loader (default: `CommonLoader`) |
| `errorWidget` | `Widget?` | ❌ | Custom error widget (default: `ErrorView`) |

## 2️⃣ SliverListStateWidget

**Use when:** Showing a scrollable list of items.

```dart
BlocBuilder<UsersBloc, UsersState>(
  builder: (context, state) {
    return SliverListStateWidget<UserModel>(
      state: state,
      onRetry: () => context.usersBloc.add(LoadUsers()),
      onLoadMore: () => context.usersBloc.add(LoadMoreUsers()),
      itemBuilder: (context, user, index) {
        return UserTile(user: user);
      },
    );
  },
)
```

**What happens:**
- `loading` → Shows `CommonLoader`
- `error` → Shows `ErrorView` with retry
- `success` + empty list → Shows `EmptyView`
- `success` + items → Shows your list items
- Scrolls to bottom → Calls `onLoadMore` automatically (if pagination)

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `state` | `ListState<T>` | ✅ | Your list state |
| `onRetry` | `VoidCallback` | ✅ | Retry on error |
| `itemBuilder` | `Widget Function(context, item, index)` | ✅ | Builds each list item |
| `onLoadMore` | `VoidCallback?` | ❌ | Load next page |
| `separatorBuilder` | `Widget Function(context, index)?` | ❌ | Between items |
| `emptyMessage` | `String?` | ❌ | Custom empty state text |
| `headerWidget` | `Widget?` | ❌ | Widget above the list |

## 3️⃣ SliverListStateWithFilterWidget

**Use when:** List with filter chips (e.g., "All", "Active", "Archived" tabs).

```dart
SliverListStateWithFilterWidget<UserModel, UserFilter>(
  state: state,
  onRetry: () => bloc.add(LoadUsers()),
  onLoadMore: () => bloc.add(LoadMoreUsers()),
  itemBuilder: (context, user, index) => UserTile(user: user),
  filterBuilder: (context) {
    return FilterChips(
      selected: state.filter,
      onChanged: (filter) => bloc.add(ApplyFilter(filter)),
    );
  },
)
```

The filter widget always stays visible at the top, even during loading/error states.

## 4️⃣ SliverGridStateWidget

**Use when:** Showing items in a grid layout.

```dart
SliverGridStateWidget<ProductModel>(
  state: state,
  onRetry: () => bloc.add(LoadProducts()),
  onLoadMore: () => bloc.add(LoadMoreProducts()),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 16,
    crossAxisSpacing: 16,
  ),
  itemBuilder: (context, product, index) {
    return ProductCard(product: product);
  },
)
```

## 5️⃣ SliverGridStateWithFilterWidget

Same as grid but with filters above.

## 🧩 Helper Widgets

### CommonLoader

The default loading widget — a centered circular progress indicator:

```dart
const CommonLoader()
```

### EmptyView

Shows when the list is empty (success state but no items):

```dart
EmptyView(
  message: 'No users found',  // Optional custom message
)
```

Displays a "no data" SVG illustration with a message.

### ErrorView

Shows when there's an error:

```dart
ErrorView(
  error: 'Failed to load data',
  onRetry: () => bloc.add(LoadUsers()),
)
```

Displays an error SVG illustration, the error message, and a "Retry" button.

## 🎯 Complete Example: Full Pipeline

Here's a complete screen from BLoC to Widget:

```dart
// 1. State
class UsersState extends ListState<UserModel> {
  const UsersState({
    super.processState = ProcessState.loading,
    super.items = const [],
    super.error = '',
    super.paginationData,
  });

  @override
  UsersState copyWith({
    ProcessState? processState,
    List<UserModel>? items,
    String? error,
    PaginationDataModel? paginationData,
    String? query,
  }) => UsersState(
    processState: processState ?? this.processState,
    items: items ?? this.items,
    error: error ?? this.error,
    paginationData: paginationData ?? this.paginationData,
  );
}

// 2. Events
abstract class UsersEvent {}
class LoadUsers extends UsersEvent {}
class RefreshUsers extends UsersEvent {}
class LoadMoreUsers extends UsersEvent {}

// 3. BLoC
class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final UserRepository _repo;

  UsersBloc(this._repo) : super(const UsersState()) {
    on<LoadUsers>((event, emit) => _handler.load());
    on<RefreshUsers>((event, emit) => _handler.refresh());
    on<LoadMoreUsers>((event, emit) => _handler.loadMore());
  }

  late final _handler = PaginatedListHandler<UsersState, UserModel>(
    emit: emit,
    getState: () => state,
    apiCall: (page) => _repo.getUsers(page: page),
  );
}

// 4. View
class UsersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: BlocBuilder<UsersBloc, UsersState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.usersBloc.add(RefreshUsers());
            },
            child: CustomScrollView(
              slivers: [
                SliverListStateWidget<UserModel>(
                  state: state,
                  onRetry: () => context.usersBloc.add(LoadUsers()),
                  onLoadMore: () => context.usersBloc.add(LoadMoreUsers()),
                  itemBuilder: (context, user, index) {
                    return ListTile(
                      title: Text(user.name),
                      subtitle: Text(user.email),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

## 📚 Related Docs

- [State Handlers](state-handlers.md) — How handlers manage state transitions
- [State Management](state-management.md) — ViewState and ProcessState
- [Widgets](widgets.md) — Other reusable widgets

# Your First API Call

> You'll fetch data from an API and display it on screen using the state handler pipeline — the core pattern of Max Architecture.

## What You'll Build

By the end of this tutorial, you'll have:
- A repository method that calls an API
- A BLoC that uses `BasicDataHandler` to manage loading/error/success automatically
- A screen that uses `DataStateWidget` to show a loading spinner, error message, or data — without writing any of that logic yourself

## Prerequisites

- You've completed [Your First Screen](02-your-first-screen.md) and understand BLoC + events + state
- You know how to generate a screen with `sg create screen`

## The Big Idea

In Max Architecture, you never write loading/error/success logic by hand. Instead, you use **State Handlers** — helpers that do all of that for you. Here's the pattern:

```
You define WHAT to fetch       →  Repository method
You define WHERE to store it   →  DataState<YourModel> in BLoC state
You connect them               →  BasicDataHandler
You display it                 →  DataStateWidget (auto-shows loading/error/data)
```

Let's build it step by step.

## Step 1: Create a Data Model

Let's say you're fetching a user profile from the API. Create a model file:

**Create file:** `lib/core/models/profile_model.dart`

```dart
class ProfileModel {
  String? id;
  String? name;
  String? email;
  String? avatarUrl;

  ProfileModel({
    this.id,
    this.name,
    this.email,
    this.avatarUrl,
  });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    avatarUrl = json['avatar_url'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
    };
  }
}
```

**Key things to notice about models in this architecture:**
- All fields are **nullable** (`String?` not `String`) — API responses can have missing fields
- No `const`, no `final`, no `required` — models are mutable
- `fromJson` is a **named constructor** (not a `factory`) — it assigns fields directly
- Always include a `toJson()` method for serialization

## Step 2: Add the API Endpoint

Open `lib/core/network/api/api_urls.dart` and add your endpoint:

```dart
class ApiLinks {
  // ... existing URLs ...

  static const String getProfile = '/api/user/profile';  // ← Add this
}
```

## Step 3: Create a Repository Method

Create a new repository file (or add to an existing one):

**Create file:** `lib/core/repositories/profile_repository.dart`

```dart
import 'package:max_arch/core/models/profile_model.dart';
import 'package:max_arch/core/models/response/normal_response_model.dart';
import 'package:max_arch/core/network/api/api_client.dart';
import 'package:max_arch/core/network/api/api_urls.dart';

class ProfileRepository {
  ProfileRepository._();

  static Future<NormalResponse<ProfileModel>> getProfile() async {
    final rawResponse = await ApiClient.instance.get(ApiLinks.getProfile);
    return rawResponse.getNormalResponse<ProfileModel>(
      dataParser: (data) => ProfileModel.fromJson(data['data']),
    );
  }
}
```

**What's happening here:**
1. `ApiClient.instance.get(...)` makes the HTTP GET request and returns a `RawResponse`
2. `.getNormalResponse<ProfileModel>(...)` converts the raw response into a typed `NormalResponse<ProfileModel>`
3. `dataParser` tells it how to parse the JSON into your model
4. The repository method returns a `NormalResponse<ProfileModel>` — which has `isSuccess`, `message`, and `data` (your `ProfileModel`)

## Step 4: Generate a Screen

If you don't already have a screen, generate one:

```bash
sg create screen profile
```

## Step 5: Add DataState to Your BLoC State

Open `lib/presentation/screens/profile/logic/profile_bloc.dart` and update the state to include a `DataState<ProfileModel>`:

```dart
part of 'profile_bloc.dart';

class ProfileState extends BaseState {
  final DataState<ProfileModel> profileState;

  const ProfileState({
    required this.profileState,
  });

  factory ProfileState.initial() => ProfileState(
    profileState: DataState.initial(),
  );

  ProfileState copyWith({
    DataState<ProfileModel>? profileState,
  }) => ProfileState(
    profileState: profileState ?? this.profileState,
  );

  @override
  List<Object?> get props => [profileState];
}
```

**What's happening here:**
- `DataState<ProfileModel>` is a special state model that tracks:
  - `state` — is it loading, success, or error?
  - `data` — the `ProfileModel` (null until loaded)
  - `errorMessage` — error text (null unless there's an error)
- `DataState.initial()` starts in the loading state with no data

**Important:** Add `ProfileModel` import at the top of the bloc file:

```dart
import 'package:max_arch/core/models/profile_model.dart';
import 'package:max_arch/core/models/view_states/data_state.dart';
```

## Step 6: Create the State Handler and Events in the BLoC

Now update the BLoC file (`profile_bloc.dart`):

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:max_arch/core/models/profile_model.dart';
import 'package:max_arch/core/models/view_states/data_state.dart';
import 'package:max_arch/core/repositories/profile_repository.dart';
import 'package:max_arch/core/utils/bloc/base_bloc.dart';
import 'package:max_arch/core/utils/bloc/base_event.dart';
import 'package:max_arch/core/utils/bloc/base_state.dart';
import 'package:max_arch/core/utils/state_handlers/data/basic_data_handler.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends BaseBloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileState.initial());

  late final _profileHandler = BasicDataHandler<ProfileModel>(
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

  @override
  void initState() {
    add(const LoadProfileEvent());  // Auto-load data when the screen opens
  }
}

extension ProfileExtension on BuildContext {
  ProfileBloc get profileBloc => BlocProvider.of<ProfileBloc>(this);
}
```

**What's happening here:**
- `BasicDataHandler<ProfileModel>` is the magic — it handles ALL the loading/error/success logic for you
- `initState()` fires the initial load event — this runs automatically when the BLoC is created, so the screen starts loading data immediately without any code in the widget
- You tell the handler 4 things:
  1. `bloc` — which BLoC to emit states on
  2. `getViewState()` — how to get the current DataState from the BLoC state
  3. `updateViewState()` — how to update the DataState in the BLoC state
  4. `repositoryCall()` — which API to call (your repository method)
- `viewStates` tells the BLoC to auto-dispose this DataState when the screen closes (prevents memory leaks)
- `on<LoadProfileEvent>` wires the event to `_profileHandler.load()` — that's it, one line

### Add the Events (`profile_event.dart`):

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

## Step 7: Show Data on Screen with DataStateWidget

Open `lib/presentation/screens/profile/view/profile_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:max_arch/core/models/profile_model.dart';
import 'package:max_arch/core/models/view_states/data_state.dart';
import 'package:max_arch/presentation/screens/profile/logic/profile_bloc.dart';
import 'package:max_arch/presentation/widgets/appbar.dart';
import 'package:max_arch/presentation/widgets/state_widgets/general/data_state_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends State<ProfileScreen> {
  late final bloc = context.profileBloc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppStrings.profile.tr),
      body: DataStateWidget<ProfileBloc, ProfileState, ProfileModel>(
        viewStateSelector: (state) => state.profileState,
        dataSelector: (state) => state.profileState.data!,
        onRetryError: () => bloc.add(const LoadProfileEvent()),
        child: (profile) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppStrings.name.tr}: ${profile.name ?? AppStrings.notAvailable.tr}', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('${AppStrings.email.tr}: ${profile.email ?? AppStrings.notAvailable.tr}', style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

**What's happening here:**
- `DataStateWidget` watches the `DataState<ProfileModel>` and automatically shows:
  - **Loading spinner** when the API is being called
  - **Error view with retry button** if the API fails
  - **Your `child` widget** when data arrives successfully
  - **Empty view** if the data is null
- You don't write ANY loading/error/empty logic — `DataStateWidget` does it all
- `viewStateSelector` tells it which ViewState to watch in the BLoC state
- `dataSelector` tells it how to extract the data when it's ready
- `onRetryError` is called when the user taps "Retry" on the error screen
- `child` receives the loaded `ProfileModel` and you just build your UI

### How the Load is Triggered

The BLoC's `initState()` method fires `LoadProfileEvent()` automatically when the BLoC is created (which happens when the screen opens). This starts the chain:
1. BLoC receives `LoadProfileEvent`
2. Handler calls `ProfileRepository.getProfile()`
3. Handler emits loading state → `DataStateWidget` shows spinner
4. API responds → handler emits success state → `DataStateWidget` shows your profile UI
5. If API fails → handler emits error state → `DataStateWidget` shows error with retry button

**You wrote zero lines of loading/error/success logic.** The handler and widget did everything.

## The Complete Flow (Visual)

```
Screen opens → BlocRouteProvider creates ProfileBloc
    ↓
ProfileBloc constructor → eventListeners() → initState()
    ↓
initState() fires LoadProfileEvent → _profileHandler.load()
    ↓
BasicDataHandler:
  1. Emits state with ProcessState.loading     → DataStateWidget shows spinner
  2. Calls ProfileRepository.getProfile()      → API request goes out
  3. Response comes back:
     Success → Emits state with data + ProcessState.success → DataStateWidget shows your child
     Error   → Emits state with errorMessage + ProcessState.error → DataStateWidget shows error view
```

## Common Mistakes

**"The screen just shows a spinner forever"**
Your API endpoint is probably wrong or the server is down. Check:
1. Is the API URL correct in `api_urls.dart`?
2. Is the base URL correct in `environments.dart`?
3. Look at the debug console — `ApiInterceptor` logs every request and response

**"I forgot to add the ViewState to the `viewStates` list"**
If you skip this, the DataState's `searchController` won't get disposed when the screen closes, causing a memory leak:

```dart
// DON'T FORGET THIS in your BLoC
@override
List<ViewState> get viewStates => [state.profileState];
```

**"I'm calling the API directly from the screen widget"**
Never do this. Always go through the BLoC → Handler → Repository chain:

```dart
// WRONG — calling API from the screen
final response = await ProfileRepository.getProfile();

// CORRECT — send an event to the BLoC
bloc.add(const LoadProfileEvent());
```

**"The dataParser is not extracting the right data"**
Check the shape of your API response. If the JSON looks like `{"status": 1, "data": {"name": "..."}}`, your parser should be:
```dart
dataParser: (data) => ProfileModel.fromJson(data['data']),
```
If it's `{"status": 1, "user": {"name": "..."}}`, adjust accordingly:
```dart
dataParser: (data) => ProfileModel.fromJson(data['user']),
```

---

## What to Read Next

Go to **[Your First List](04-your-first-list.md)** — you'll build a paginated list with search using `PaginatedListHandler` and `SliverListStateWidget`.

**Related reference docs:**
- [State Handlers](state-handlers.md) — Deep dive into all 5 handler types (the most important reference doc!)
- [State Widgets](state-widgets.md) — All state widget options
- [Networking](networking.md) — ApiClient, interceptors, response models in detail
- [Repositories](repositories.md) — Repository pattern details

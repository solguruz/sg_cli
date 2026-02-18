# Reactor — Cross-Widget Model Sync

> How to keep the same model in sync across multiple widgets and instances without BLoC.

## 🤔 The Problem

Imagine this scenario:

1. You have a `UserModel` displayed in a **profile screen**
2. The same `UserModel` is also shown in a **settings sidebar**
3. User updates their name in **edit profile**
4. Now **both** places need to update — but they hold separate instances of `UserModel`!

Without Reactor, you'd have to:
- Pass callbacks between widgets (messy)
- Use a global event bus (hard to track)
- Manually refresh every widget that shows user data (error-prone)

## ✅ The Solution: Reactive Mixin + Reactor Widget

The Reactor pattern has two parts:

### 1. `Reactive` Mixin — Add to Your Model

Make any model "reactive" by adding the `Reactive` mixin. It requires two things:
- An `id` getter — uniquely identifies this model instance
- A `reactiveCopy(source)` method — copies fields from another instance

```dart
class UserModel with Reactive {
  String? name;
  String? avatar;
  final String? userId;

  UserModel({this.name, this.avatar, this.userId});

  @override
  String? get id => userId;

  @override
  void reactiveCopy(covariant UserModel source) {
    name = source.name;
    avatar = source.avatar;
  }
}
```

### 2. `Reactor<T>` Widget — Listen for Changes

Wrap any widget that displays a `Reactive` model inside a `Reactor`:

```dart
Reactor<UserModel>(
  model: userModel,
  builder: (context) {
    return Text('Hello, ${userModel.name}!');
  },
)
```

**Note:** The `builder` receives only `BuildContext` — you access the model directly since it's already in scope and gets updated in-place via `reactiveCopy`.

## 🔧 How It Works Internally

The system uses two global maps:

```
_models:    { "UserModel:123": { instance1: refCount, instance2: refCount } }
_listeners: { "UserModel:123": { callback1, callback2 } }
```

**Key:** `$runtimeType:$id` — so all `UserModel` instances with `id = "123"` are grouped together.

### When a `Reactor` widget mounts:
1. `_register()` — adds the model instance to `_models` map
2. `_listen(_rebuild)` — registers a rebuild callback in `_listeners` map

### When a `Reactor` widget unmounts:
1. `_unlisten(_rebuild)` — removes the rebuild callback
2. `_unregister()` — removes the model from `_models` (uses ref counting)

### When you call `notifyEveryWhere()`:
1. Finds all other instances with the same key (`runtimeType:id`)
2. Calls `reactiveCopy(this)` on each — **updating their data in-place**
3. Calls every registered listener callback — **rebuilding all `Reactor` widgets**
4. In debug mode, logs: `"Reacted UserModel to 3 instances and 2 widgets. id: 123"`

## 📖 Full Example

### Scenario: User updates profile → Header updates everywhere

**Step 1: Model with Reactive**

```dart
class UserModel with Reactive {
  String? name;
  String? email;
  String? avatar;
  final String? userId;

  UserModel({this.name, this.email, this.avatar, this.userId});

  @override
  String? get id => userId;

  @override
  void reactiveCopy(covariant UserModel source) {
    name = source.name;
    email = source.email;
    avatar = source.avatar;
  }
}
```

**Step 2: Display with Reactor in the header**

```dart
class AppHeader extends StatelessWidget {
  final UserModel user;

  const AppHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Reactor<UserModel>(
      model: user,
      builder: (context) {
        return Row(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(user.avatar ?? '')),
            Text(user.name ?? ''),
          ],
        );
      },
    );
  }
}
```

**Step 3: Update the model and notify**

```dart
// In your BLoC, after a successful profile update:
void _onProfileUpdated(UserModel updatedUser) {
  // This will:
  // 1. Copy updatedUser's fields to ALL other UserModel instances with same id
  // 2. Rebuild ALL Reactor<UserModel> widgets watching those instances
  updatedUser.notifyEveryWhere();
}
```

Now when the profile is updated anywhere in the app, every `Reactor<UserModel>` with a matching `id` automatically rebuilds!

## 🆚 Reactor vs BlocBuilder vs BlocSelector

| Feature | BlocBuilder | BlocSelector | Reactor |
|---------|------------|-------------|---------|
| Watches | BLoC state | Part of BLoC state | A model instance |
| Rebuilds when | Any state change | Selected field changes | `notifyEveryWhere()` called |
| Best for | Same BLoC's UI | Same BLoC, specific field | Cross-widget model sync |
| Data flow | BLoC → Widget | BLoC → Widget | Model → All instances + widgets |
| Requires BLoC? | Yes | Yes | No — works with any model |

### When to use what:

- **BlocBuilder** → Your widget shows data from its own BLoC
- **BlocSelector** → Same screen, but you only need one field
- **Reactor** → Same model appears in multiple places and must stay in sync

## ⚡ Key Concepts

### ID-Based Grouping
Models are grouped by `$runtimeType:$id`. If `id` is `null`, the model is not tracked — `_register`, `_unregister`, `_listen`, `_unlisten`, and `notifyEveryWhere` all no-op when `id == null`.

### Reference Counting
The `_register` / `_unregister` methods use ref counting. If the same model instance is wrapped in multiple `Reactor` widgets, it only gets fully removed when the last one disposes.

### In-Place Mutation
`reactiveCopy()` **mutates** the target instance — it doesn't create a new object. This means the `builder` function can read directly from the model variable it already holds.

## ⚠️ Rules

1. **`id` must be unique per model type** — Two `UserModel`s with the same `id` will sync
2. **`id` must not be null** — If `id` is null, Reactive does nothing
3. **Implement `reactiveCopy` correctly** — Copy ALL mutable fields from source
4. **Call `notifyEveryWhere()` after mutation** — This is what triggers the sync
5. **Don't use Reactor for BLoC state** — Use `BlocBuilder` for that

## 📚 Related Docs

- [State Management](state-management.md) — ViewState and ProcessState
- [State Handlers](state-handlers.md) — How handlers work inside BLoCs
- [Widgets](widgets.md) — Other reusable widgets

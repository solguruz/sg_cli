# Testing

> Widget, unit and Patrol integration tests in Max Architecture.

## 🚀 Running tests

```bash
flutter test
```

`sg init` ships `test/widget_test.dart` — a smoke test that boots the app with mocked storage and checks that the initial route renders. Keep it green; it catches broken routing and initialization early.

```dart
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.initialize();
    AppSettings.init();
    AppState.initializeRoutes();
  });

  testWidgets('App boots into the initial route', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Home Screen!'), findsOneWidget);
  });
}
```

## 🧱 Testing a screen

Wrap the screen in its BLoC the same way `BlocRouteProvider` does:

```dart
testWidgets('Profile screen shows its title', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider(
        create: (_) => ProfileBloc(),
        child: const ProfileScreen(),
      ),
    ),
  );

  expect(find.text('Profile Screen'), findsOneWidget);
});
```

## ⚙️ Testing state handlers

Handlers take the repository call as a closure, so a test can pass a fake response instead of hitting the network:

```dart
test('BasicDataHandler moves to success', () async {
  var state = DataState<String>.initial();
  final handler = BasicDataHandler<String>(
    bloc: bloc, // any BaseBloc instance
    getViewState: () => state,
    updateViewState: (s) => state = s,
    repositoryCall: () async => const NormalResponse(isSuccess: true, message: null, data: 'hello'),
  );

  await handler.load();

  expect(state.isSuccess, isTrue);
  expect(state.data, 'hello');
});
```

## 🧪 Patrol integration tests

Patrol is opt-in. Add it with:

```bash
sg setup_patrol
flutter pub global activate patrol_cli
patrol doctor
patrol test
```

`sg setup_patrol`:
- copies `patrol_test/` and adds `patrol` + a `patrol:` section to `pubspec.yaml`
- **Android:** creates `MainActivityTest.java` and configures `PatrolJUnitRunner`, `clearPackageData` and the Android Test Orchestrator
- **iOS:** creates the `RunnerUITests` target (build phases, schemes with parallel execution off), updates the `Podfile` and runs `pod install`. It uses the `xcodeproj` gem that ships with CocoaPods; without it the Xcode steps are printed instead

```
patrol_test/
├── app_launch_test.dart            # App starts on the initial route
├── examples/auth/
│   ├── login_example.dart          # Rename to login_test.dart once you have a login screen
│   └── login_test_helpers.dart
└── utils/
    ├── base/                       # BasePatrolTest, constants, logger, results
    └── shared/ui_test_helpers.dart
```

Only `*_test.dart` files run. Physical iOS devices also need signing for `RunnerUITests` — see [Patrol docs](https://patrol.leancode.co/documentation/physical-ios-devices-setup).

## 📚 Related Docs

- [State Handlers](state-handlers.md) — what each handler does
- [Architecture Overview](architecture-overview.md) — Project structure

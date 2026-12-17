# Testing

> Widget and unit tests in Max Architecture.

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

## 📚 Related Docs

- [State Handlers](state-handlers.md) — what each handler does
- [Architecture Overview](architecture-overview.md) — Project structure

import 'package:flutter_test/flutter_test.dart';
import 'package:max_arch/app/app.dart';
import 'package:max_arch/app/app_settings.dart';
import 'package:max_arch/app/app_state.dart';
import 'package:max_arch/core/local_storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

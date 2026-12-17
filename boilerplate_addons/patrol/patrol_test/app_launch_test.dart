import 'utils/base/base_patrol_test.dart';

void main() {
  BasePatrolTest.runTest('App launches into the initial route', ($) async {
    BasePatrolTest.verifyTextExists('Welcome to Home Screen!');
  });
}

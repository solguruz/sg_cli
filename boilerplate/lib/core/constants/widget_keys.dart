import 'package:material_ui/material_ui.dart';

/// Centralized widget keys for the entire application
///
/// These keys are used for both UI implementation and testing
///
/// Designed for consistency, maintainability, and sg_cli code generation
class Keys {
  Keys._();

  /// Login Screen Keys
  static const loginEmailFieldKey = Key('login_email_field');
  static const loginPasswordFieldKey = Key('login_password_field');
  static const loginButtonKey = Key('login_button');
  static const loginForgotPasswordKey = Key('login_forgot_password');
  static const loginSignUpKey = Key('login_sign_up');
}

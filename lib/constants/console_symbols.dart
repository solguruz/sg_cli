/// Essential console symbols with consistent spacing for clean CLI output
class ConsoleSymbols {
  ConsoleSymbols._();

  /// Checkmark shown in front of a message when something completed successfully.
  static const String success = ' ✔  ';

  /// "x" shown in front of an error message.
  static const String error = ' x  ';

  /// Warning triangle shown in front of a message that needs attention but isn't an error.
  static const String warning = ' ⚠  ';

  /// "i" icon shown in front of a plain informational message.
  static const String info = ' ℹ  ';

  /// Spinner-style symbol shown in front of a message while a step is in progress.
  static const String loading = ' ↻  ';

  /// Box icon shown in front of messages about packages or dependencies.
  static const String package = ' ❒  ';

  /// Sparkle symbol used to highlight a big action, like scaffolding a new project.
  static const String rocket = ' ✧  ';

  /// Sparkle symbol used in front of tips or suggestions.
  static const String bulb = ' ✧  ';

  /// Bullet used for list-style output, such as documentation links.
  static const String books = ' •  ';

  /// Bullet used for list-style output, such as a summary of created files.
  static const String clipboard = ' •  ';

  /// Question mark shown in front of a prompt that's waiting on user input.
  static const String question = ' ?  ';
  
  /// Helper method for creating custom symbol messages
  static String message(String symbol, String text) {
    return '$symbol$text';
  }
}

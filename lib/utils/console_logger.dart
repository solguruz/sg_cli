import 'package:sg_cli/constants/console_symbols.dart';

/// Simplified console printing utility for consistent formatting
/// 
/// This class provides a unified way to handle console output in the SG CLI,
/// focusing on the essential message types: success, error, warning, info, and loading.
class ConsoleLogger {
  // Prevent instantiation
  ConsoleLogger._();

  // Core message types with consistent formatting
  /// Prints [message] with a success symbol in front of it.
  static void success(String message) => _print(ConsoleSymbols.success, message);

  /// Prints [message] with an error symbol in front of it.
  static void error(String message) => _print(ConsoleSymbols.error, message);

  /// Prints [message] with a warning symbol in front of it.
  static void warning(String message) => _print(ConsoleSymbols.warning, message);

  /// Prints [message] with an info symbol in front of it.
  static void info(String message) => _print(ConsoleSymbols.info, message);

  /// Prints [message] with a loading symbol in front of it.
  static void loading(String message) => _print(ConsoleSymbols.loading, message);

  /// Prints [message] with a package symbol in front of it.
  static void package(String message) => _print(ConsoleSymbols.package, message);

  // Special formatting for decorative content
  /// Prints a horizontal divider line. Pass [title] to print it centered inside a boxed header instead of a plain line.
  static void divider({String title = ''}) {
    if (title.isNotEmpty) {
      print('╔════════════════════════════════════════════════════════════════════════════════╗');
      print('║${title.padLeft(77)}║');
      print('╚════════════════════════════════════════════════════════════════════════════════╝');
    } else {
      print('────────────────────────────────────────────────────────────────────────────────');
    }
  }

  /// Prints [title] (and an optional [subtitle]) centered inside a decorative asterisk banner.
  static void banner(String title, {String? subtitle}) {
    print('************************************************************');
    print('*                                                          *');
    print('*${title.padLeft(57)}*');
    if (subtitle != null) {
      print('*${subtitle.padLeft(57)}*');
    }
    print('*                                                          *');
    print('************************************************************');
  }

  /// Prints each entry in [items] on its own line, prefixed with [bullet].
  static void list(List<String> items, {String bullet = '•'}) {
    for (final item in items) {
      print('   $bullet $item');
    }
  }

  /// Prints an empty line.
  static void blank() => print('');

  /// Prints [message] as-is, with no symbol or formatting.
  static void raw(String message) => print(message);
  
  // Private helper for consistent formatting
  static void _print(String symbol, String message) {
    print('$symbol$message');
  }
}

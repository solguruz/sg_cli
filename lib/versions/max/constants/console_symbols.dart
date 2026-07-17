part of '../max.dart';

/// Console symbols and emojis with proper spacing for clean output
/// Each symbol has 2 spaces on the left and right for better readability
class ConsoleSymbols {
  ConsoleSymbols._();

  // Success and Status
  /// Checkmark shown in front of a success message.
  static const String success = ' ✓  ';

  /// "x" shown in front of an error message.
  static const String error = ' x  ';

  /// Warning icon shown in front of a message that needs attention but isn't an error.
  static const String warning = ' ⚠️   ';

  /// Info icon shown in front of a plain informational message.
  static const String info = ' ℹ️   ';

  /// Standalone checkmark, for marking a single item as done without a full message line.
  static const String checkmark = ' ✓  ';

  /// Standalone cross mark, for marking a single item as failed or skipped.
  static const String cross = ' ✗  ';

  // Actions and Tools
  /// Rocket icon used when kicking off a big action, like scaffolding a project.
  static const String rocket = ' 🚀  ';

  /// Wrench icon used for setup or configuration steps.
  static const String wrench = ' 🔧  ';

  /// Gear icon used for settings or build-configuration steps.
  static const String gear = ' ⚙️   ';

  /// Hammer icon used when building or generating something.
  static const String hammer = ' 🔨  ';

  /// Fire icon used to call out something noteworthy.
  static const String fire = '  🔥 ';

  /// Sparkles icon used to highlight a freshly generated result.
  static const String sparkles = ' ✨  ';

  // Information and Help
  /// Lightbulb icon used in front of tips and suggestions.
  static const String bulb = ' 💡  ';

  /// Question mark icon used in front of prompts or help text.
  static const String question = ' ❓  ';

  /// Exclamation icon used to call out something important.
  static const String exclamation = ' ❗  ';

  /// Notepad icon used in front of a note to the user.
  static const String note = ' 📝  ';

  /// Clipboard icon used in front of a summary or checklist.
  static const String clipboard = ' 📋  ';

  /// Books icon used in front of documentation references.
  static const String books = ' 📚  ';

  /// Document icon used in front of file-related messages.
  static const String document = ' 📄  ';

  /// Tag icon used in front of dialog-related messages.
  static const String dialog = ' 🏷️  ';

  // Search and Navigation
  /// Magnifying glass icon used when looking something up.
  static const String search = ' 🔍  ';

  /// Target icon used to point out the goal of a step.
  static const String target = ' 🎯  ';

  /// Pin icon used to mark a specific location or file path.
  static const String pin = ' 📌  ';

  /// Link icon used in front of URLs or navigation-related messages.
  static const String link = ' 🔗  ';

  // Package and Files
  /// Package icon used in front of dependency-related messages.
  static const String package = ' 📦  ';

  /// Folder icon used in front of directory-related messages.
  static const String folder = ' 📁  ';

  /// Page icon used in front of file-related messages.
  static const String file = ' 📄  ';

  /// Box icon, an alternate package symbol for dependency messages.
  static const String box = ' 📦  ';

  // Progress and Loading
  /// Hourglass icon used while waiting on a slower step.
  static const String hourglass = ' ⏳  ';

  /// Spinner icon used while a step is in progress.
  static const String loading = ' 🔄  ';

  /// Refresh icon, an alternate loading symbol for retried steps.
  static const String refresh = ' 🔄  ';

  // Identification
  /// ID badge icon used in front of identifier-related messages.
  static const String id = ' 🆔  ';

  /// Tag icon used in front of labels or version tags.
  static const String tag = ' 🏷️   ';

  /// Key icon used in front of credential or API-key related messages.
  static const String key = ' 🔑  ';

  // Steps and Numbers
  /// Numbered "1" icon for the first step in a numbered list.
  static const String one = ' 1️⃣   ';

  /// Numbered "2" icon for the second step in a numbered list.
  static const String two = ' 2️⃣   ';

  /// Numbered "3" icon for the third step in a numbered list.
  static const String three = ' 3️⃣   ';

  /// Numbered "4" icon for the fourth step in a numbered list.
  static const String four = ' 4️⃣   ';

  /// Numbered "5" icon for the fifth step in a numbered list.
  static const String five = ' 5️⃣   ';

  // Arrows
  /// Right-pointing arrow used to show direction or a next step.
  static const String arrowRight = ' →  ';

  /// Left-pointing arrow used to show direction or a previous step.
  static const String arrowLeft = ' ←  ';

  /// Up-pointing arrow used to show an increase or upward movement.
  static const String arrowUp = ' ↑  ';

  /// Down-pointing arrow used to show a decrease or downward movement.
  static const String arrowDown = ' ↓  ';

  // Code and Development
  /// Laptop icon used in front of code-related messages.
  static const String code = ' 💻  ';

  /// Keyboard icon used in front of terminal or command-related messages.
  static const String terminal = ' ⌨️   ';

  /// Bug icon used in front of debugging-related messages.
  static const String bug = ' 🐛  ';

  /// Robot icon used in front of automation-related messages.
  static const String robot = ' 🤖  ';

  // Mobile and Devices
  /// Phone icon used in front of mobile-specific messages.
  static const String mobile = ' 📱  ';

  /// Android icon used in front of Android-specific messages.
  static const String android = ' 🤖  ';

  /// Apple icon used in front of iOS-specific messages.
  static const String apple = ' 🍎  ';

  // Network and Cloud
  /// Cloud icon used in front of cloud-service messages, like Firebase.
  static const String cloud = ' ☁️   ';

  /// Globe icon used in front of network or internet-related messages.
  static const String globe = ' 🌐  ';

  /// Satellite icon used in front of remote-connection messages.
  static const String satellite = ' 📡  ';

  // Others
  /// Party popper icon used to celebrate a completed setup.
  static const String party = ' 🎉  ';

  /// Star icon used to highlight a favorite or featured item.
  static const String star = '  ⭐ ';

  /// Trophy icon used to celebrate a milestone.
  static const String trophy = ' 🏆  ';

  /// Medal icon, an alternate way to celebrate a completed step.
  static const String medal = ' 🥇  ';

  /// Helper method to create custom symbol with proper spacing
  static String custom(String emoji) {
    return '  $emoji  ';
  }

  /// Create a formatted message with symbol
  static String message(String symbol, String text) {
    return '$symbol$text';
  }
}

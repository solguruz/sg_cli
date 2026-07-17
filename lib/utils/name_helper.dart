/// Converts `snake_case` text to `PascalCase`, e.g. `user_profile` becomes `UserProfile`.
String toPascalCase(String text) {
  return text.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join('');
}

/// Converts `snake_case` text to `camelCase`, e.g. `user_profile` becomes `userProfile`.
String toCamelCase(String text) {
  var words = text.split('_');
  return words.first + words.skip(1).map((word) => word[0].toUpperCase() + word.substring(1)).join('');
}

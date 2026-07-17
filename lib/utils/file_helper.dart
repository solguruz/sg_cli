import 'dart:io';

import 'package:sg_cli/utils/console_logger.dart';

/// Creates the directory at [path], including any missing parent directories. Does nothing if it already exists.
void createDirectory(String path) {
  final dir = Directory(path);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
}

/// Writes [content] to a new file at [filePath]. If the file already exists, logs a warning and leaves it untouched instead of overwriting it.
void createFile(String filePath, String content) {
  final file = File(filePath);
  if (!file.existsSync()) {
    file.writeAsStringSync(content);
  } else {
    ConsoleLogger.warning('File already exists: $filePath (Skipping)');
  }
}

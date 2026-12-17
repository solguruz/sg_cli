import 'package:max_arch/core/constants/app_strings.dart';
import 'package:max_arch/core/utils/console_print.dart';
import 'package:max_arch/core/utils/extensions.dart';
import 'package:max_arch/core/utils/toast/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

final _picker = ImagePicker();

class Picker {
  Picker._();

  static Future<XFile?> pickImage({ImageSource source = ImageSource.gallery, double? maxWidth, double? maxHeight, bool requestFullMetadata = true}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        requestFullMetadata: requestFullMetadata,
      );
      if (pickedFile == null) return null;
      int sizeInBytes = await pickedFile.length();
      double sizeInMB = sizeInBytes / (1024 * 1024);
      if (sizeInMB > 10) {
        Toast.show(AppStrings.imageSizeShouldBeLessThan10MB.tr, isPositive: false);
        return null;
      }
      return pickedFile;
    } on PlatformException catch (e, s) {
      if (e.code == 'camera_access_denied') rethrow;
      xErrorPrint(e, stackTrace: s);
      return null;
    } catch (e, s) {
      xErrorPrint(e, stackTrace: s);
      return null;
    }
  }

  static Future<List<XFile>> pickImages({ImageSource source = ImageSource.gallery}) async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      for (var pickedFile in pickedFiles) {
        int sizeInBytes = await pickedFile.length();
        double sizeInMB = sizeInBytes / (1024 * 1024);
        if (sizeInMB > 10) {
          Toast.show(AppStrings.imageSizeShouldBeLessThan10MB, isPositive: false);
          return [];
        }
      }
      return pickedFiles;
    } catch (e, s) {
      xErrorPrint(e, stackTrace: s);
      return [];
    }
  }

  static Future<XFile?> pickFile({List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedExtensions);
      return result?.xFile;
    } catch (e, s) {
      xErrorPrint(e, stackTrace: s);
    }
    return null;
  }

  static Future<List<XFile>> pickFiles({List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: allowedExtensions);
      return result.map((e) => e.xFile).toList();
    } catch (e, s) {
      xErrorPrint(e, stackTrace: s);
    }
    return [];
  }
}

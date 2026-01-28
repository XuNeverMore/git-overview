import 'dart:io';
import 'package:file_selector/file_selector.dart';

class FileService {
  /// Select a directory using file_selector
  static Future<String?> selectDirectory() async {
    print('FileService.selectDirectory() called');
    try {
      // Use file_selector to let user pick a directory
      final String? directoryPath = await getDirectoryPath(confirmButtonText: 'Select', initialDirectory: Directory.current.path);

      print('FileService.selectDirectory() returning: $directoryPath');
      return directoryPath;
    } catch (e) {
      print('FileService.selectDirectory() error: $e');
      return null;
    }
  }

  /// Check if a path exists
  static Future<bool> exists(String path) async {
    try {
      return Directory(path).exists();
    } catch (e) {
      return false;
    }
  }
}

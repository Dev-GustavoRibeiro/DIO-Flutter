import 'dart:io';

class ImageHelper {
  static bool imageExists(String? path) {
    if (path == null || path.isEmpty) return false;
    try {
      final file = File(path);
      return file.existsSync();
    } catch (_) {
      return false;
    }
  }
}

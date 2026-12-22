import 'dart:io';
import 'package:path_provider/path_provider.dart';

class IconStorage {
  static const String _iconPrefix = 'app_icon_';

  static Future<String> saveIcon(String packageName, List<int> bytes) async {
    final directory = await getApplicationSupportDirectory();
    final sanitized = _sanitizePackageName(packageName);
    final file = File('${directory.path}/$_iconPrefix$sanitized.png');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  static Future<List<int>?> loadIcon(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> cleanupUnusedIcons(Set<String> activePackages) async {
    try {
      final directory = await getApplicationSupportDirectory();
      final files = await directory
          .list()
          .where((f) => f is File)
          .cast<File>()
          .toList();

      final sanitizedActive = activePackages.map(_sanitizePackageName).toSet();
      for (final file in files) {
        final filename = file.path.split('/').last;
        if (filename.startsWith(_iconPrefix) && filename.endsWith('.png')) {
          final sanitizedName = filename
              .substring(_iconPrefix.length, filename.length - 4);
          if (!sanitizedActive.contains(sanitizedName)) {
            await file.delete();
          }
        }
      }
    } catch (_) {}
  }

  static String _sanitizePackageName(String packageName) {
    return packageName.replaceAll('.', '_').replaceAll('-', '_');
  }
}

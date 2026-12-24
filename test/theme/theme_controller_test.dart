import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeController', () {
    test('loads stored light and dark theme modes', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.dark);

      SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.light);
    });

    test('falls back to ThemeMode.system for missing or invalid value', () async {
      SharedPreferences.setMockInitialValues({});
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.system);

      SharedPreferences.setMockInitialValues({'theme_mode': 'sepia'});
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.system);
    });

    test('setThemeMode updates value and persists preference', () async {
      SharedPreferences.setMockInitialValues({});
      await ThemeController.instance.load();

      await ThemeController.instance.setThemeMode(ThemeMode.dark);
      expect(ThemeController.instance.value, ThemeMode.dark);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_mode'), 'dark');

      await ThemeController.instance.setThemeMode(ThemeMode.system);
      expect(ThemeController.instance.value, ThemeMode.system);
      expect(prefs.getString('theme_mode'), 'system');
    });
  });
}

// FINAL TASK: remembers the Light/Dark choice after the app is closed.
//
// FlutterSecureStorage encrypts the value before it is written to the phone.
// The encryption key is protected by the Android Keystore, so the file on the
// disk never contains the plain text 'dark' or 'light'.
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  static const _key = 'app_theme_mode';
  static const _storage = FlutterSecureStorage();

  /// True = Dark, false = Light. The first time (nothing saved yet) the app
  /// is Dark. If the saved value cannot be read, the app still starts in Dark.
  static Future<bool> loadThemeMode() async {
    try {
      return await _storage.read(key: _key) != 'light';
    } catch (e) {
      debugPrint('Could not read the theme: $e');
      return true;
    }
  }

  /// Saves 'dark' or 'light' as an encrypted key-value pair.
  static Future<void> saveThemeMode(bool isDarkMode) async {
    try {
      await _storage.write(key: _key, value: isDarkMode ? 'dark' : 'light');
    } catch (e) {
      debugPrint('Could not save the theme: $e');
    }
  }
}

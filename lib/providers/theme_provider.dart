import 'package:flutter/foundation.dart';
import 'package:movie_explorer/services/shared_prefs_service.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    // Load theme preference from shared preferences
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    await SharedPrefsService.init();
    _isDarkMode = SharedPrefsService.getThemePreference();
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await SharedPrefsService.saveThemePreference(_isDarkMode);
    notifyListeners();
  }
}

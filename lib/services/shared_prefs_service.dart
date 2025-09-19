import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save watchlist locally
  static Future<void> saveWatchlist(List<String> movieIds) async {
    await _prefs.setStringList('watchlist', movieIds);
  }

  // Get watchlist from local storage
  static List<String> getWatchlist() {
    return _prefs.getStringList('watchlist') ?? [];
  }

  // Save favorites locally
  static Future<void> saveFavorites(List<String> movieIds) async {
    await _prefs.setStringList('favorites', movieIds);
  }

  // Get favorites from local storage
  static List<String> getFavorites() {
    return _prefs.getStringList('favorites') ?? [];
  }

  // Save theme preference
  static Future<void> saveThemePreference(bool isDarkMode) async {
    await _prefs.setBool('isDarkMode', isDarkMode);
  }

  // Get theme preference
  static bool getThemePreference() {
    return _prefs.getBool('isDarkMode') ?? true;
  }
}

// lib/providers/app_settings_provider.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider with ChangeNotifier {
  bool _isAccessibilityMode = false;
  int _greenPoints = 0;

  bool get isAccessibilityMode => _isAccessibilityMode;
  int get greenPoints => _greenPoints;

  AppSettingsProvider() {
    _loadSettings();
  }

  _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isAccessibilityMode = prefs.getBool('isAccessibilityMode') ?? false;
    _greenPoints = prefs.getInt('greenPoints') ?? 0;
    notifyListeners();
  }

  void toggleAccessibility() async {
    _isAccessibilityMode = !_isAccessibilityMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAccessibilityMode', _isAccessibilityMode);
    notifyListeners();
  }

  void addGreenPoints(int points) async {
    _greenPoints += points;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('greenPoints', _greenPoints);
    notifyListeners();
  }
}
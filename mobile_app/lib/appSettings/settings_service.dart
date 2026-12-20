import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _keyDeaszone = 'joystick_deadzone';
  static const String _keyModernMode = 'is_modern_mode';

  Future<void> setDeadzone(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyDeaszone, value);
  }

  Future<double> getDeadZone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyDeaszone) ?? 0.10;
  }

  Future<void> setModernMode(bool isModern) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyModernMode, isModern);
  }

  Future<bool> getModernMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyModernMode) ?? true;
  }
}
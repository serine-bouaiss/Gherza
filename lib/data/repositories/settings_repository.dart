import 'package:shared_preferences/shared_preferences.dart';

/// App settings, saved on the phone with SharedPreferences
/// (small key/value settings, not a database).
class SettingsRepository {
  SettingsRepository(this._prefs);
  final SharedPreferences _prefs;

  bool get isDark => _prefs.getBool('dark') ?? false;
  String get lang => _prefs.getString('lang') ?? 'en'; // 'en' or 'ar'
  bool get onboarded => _prefs.getBool('onboarded') ?? false;
  int get level => _prefs.getInt('level') ?? 0; // 0 beginner .. 2 advanced
  bool get rowReminders => _prefs.getBool('row_reminders') ?? true;
  bool get newPatterns => _prefs.getBool('new_patterns') ?? false;

  Future<void> setDark(bool v) => _prefs.setBool('dark', v);
  Future<void> setLang(String v) => _prefs.setString('lang', v);
  Future<void> setOnboarded(bool v) => _prefs.setBool('onboarded', v);
  Future<void> setLevel(int v) => _prefs.setInt('level', v);
  Future<void> setRowReminders(bool v) => _prefs.setBool('row_reminders', v);
  Future<void> setNewPatterns(bool v) => _prefs.setBool('new_patterns', v);
}

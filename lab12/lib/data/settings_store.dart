import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;
  static const _darkModeKey = 'dark_mode';
  static const _pageSizeKey = 'page_size';
  static const _nationalitiesKey = 'nationalities';
  static const _seedKey = 'seed';

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;
  int get pageSize => _prefs.getInt(_pageSizeKey) ?? 20;
  List<String> get nationalities =>
      _prefs.getStringList(_nationalitiesKey) ?? const <String>[];

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
  }

  Future<void> setPageSize(int value) async {
    await _prefs.setInt(_pageSizeKey, value);
  }

  Future<void> setNationalities(List<String> values) async {
    await _prefs.setStringList(_nationalitiesKey, values);
  }

  Future<void> setSeed(String value) async {
    await _prefs.setString(_seedKey, value);
  }

  Future<String> getOrCreateSeed() async {
    final saved = _prefs.getString(_seedKey);
    if (saved != null) return saved;
    final seed = DateTime.now().microsecondsSinceEpoch.toString();
    await setSeed(seed);
    return seed;
  }

  Future<void> reset() async {
    for (final key in [
      _darkModeKey,
      _pageSizeKey,
      _nationalitiesKey,
      _seedKey,
    ]) {
      await _prefs.remove(key);
    }
  }
}

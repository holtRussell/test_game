import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GamePersistence {
  static const String _saveKey = 'idle_clicker_save';
  static const String _lastSaveTimeKey = 'idle_clicker_last_save';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<Map<String, dynamic>?> loadGame() async {
    if (_prefs == null) return null;
    final jsonString = _prefs!.getString(_saveKey);
    if (jsonString == null) return null;
    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<void> saveGame(Map<String, dynamic> data) async {
    if (_prefs == null) return;
    final jsonString = json.encode(data);
    await _prefs!.setString(_saveKey, jsonString);
    await _prefs!.setInt(
      _lastSaveTimeKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<DateTime?> getLastSaveTime() async {
    if (_prefs == null) return null;
    final timestamp = _prefs!.getInt(_lastSaveTimeKey);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
}

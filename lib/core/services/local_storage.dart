import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/saved_card.dart';

class LocalStorageService {
  static const String _sessionCardsKey = 'session_cards';
  static const String _bannedCountriesKey = 'banned_countries';
  static const String _sessionOnlyKey = 'session_only_mode';
  
  static const List<String> _bannedCountriesDefault = <String>['KP', 'IR'];

  Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  Future<void> saveCards(List<SavedCard> cards) async {
    final prefs = await _prefs;
    final cardsJson = cards.map((card) => card.toJson()).toList();
    await prefs.setString(_sessionCardsKey, jsonEncode(cardsJson));
  }

  Future<List<SavedCard>> loadCards() async {
    final prefs = await _prefs;
    final String? stored = prefs.getString(_sessionCardsKey);
    
    if (stored == null || stored.isEmpty) {
      return [];
    }
    
    try {
      final List<dynamic> list = jsonDecode(stored) as List<dynamic>;
      return list
          .map((e) => SavedCard.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getBannedCountries() async {
    final prefs = await _prefs;
    return prefs.getStringList(_bannedCountriesKey) ?? _bannedCountriesDefault;
  }

  Future<void> saveBannedCountries(List<String> countries) async {
    final prefs = await _prefs;
    await prefs.setStringList(_bannedCountriesKey, countries);
  }

  Future<bool> getSessionOnlyMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_sessionOnlyKey) ?? false;
  }

  Future<void> saveSessionOnlyMode(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_sessionOnlyKey, enabled);
    
    if (enabled) {
      await prefs.remove(_sessionCardsKey);
    }
  }

  Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }

  Future<void> removeKey(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }
}

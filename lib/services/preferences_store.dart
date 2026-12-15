import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/local_store.dart';
import '../models/preferences.dart';

/// Guarda as opções de pesquisa (horário, transportes, raio a pé, prioridade).
class PreferencesStore {
  static const String key = 'planner_prefs';
  final LocalStore _store;
  const PreferencesStore(this._store);

  AppPreferences load() {
    final raw = _store.getString(key);
    if (raw == null) return AppPreferences.defaultPrefs();
    try {
      return AppPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Prefs load error: $e');
      return AppPreferences.defaultPrefs();
    }
  }

  Future<void> save(AppPreferences p) =>
      _store.setString(key, jsonEncode(p.toJson()));
}

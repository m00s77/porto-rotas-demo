import 'package:shared_preferences/shared_preferences.dart';

/// Armazenamento chave/valor do dispositivo (definições, favoritos, tema).
/// Interface própria: os serviços não dependem do pacote concreto e os testes
/// usam [MemoryStore].
abstract interface class LocalStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class SharedPrefsStore implements LocalStore {
  final SharedPreferences _prefs;
  SharedPrefsStore(this._prefs);

  static Future<SharedPrefsStore> create() async =>
      SharedPrefsStore(await SharedPreferences.getInstance());

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

class MemoryStore implements LocalStore {
  final Map<String, String> data;
  MemoryStore([Map<String, String>? initial]) : data = {...?initial};

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}

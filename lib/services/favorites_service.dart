import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/local_store.dart';
import '../models/place.dart';

/// Paragens/locais favoritos, guardados no dispositivo (por ordem escolhida).
class FavoritesService extends ChangeNotifier {
  static const String _storageKey = 'favorite_places';
  final LocalStore _store;

  final List<Place> _items = [];
  List<Place> get items => List.unmodifiable(_items);

  FavoritesService(this._store) {
    final raw = _store.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) _decode(raw);
  }

  void _decode(String raw) {
    try {
      final list = (jsonDecode(raw) as List)
          .whereType<Map<String, dynamic>>()
          .map(Place.fromJson);
      _items
        ..clear()
        ..addAll(list);
    } catch (e) {
      debugPrint('Favorites load error: $e');
    }
  }

  Future<void> _save() => _store.setString(
      _storageKey, jsonEncode(_items.map((p) => p.toJson()).toList()));

  bool isFavorite(Place p) => _items.any((f) => f.key == p.key);

  Future<void> toggle(Place p) async {
    if (isFavorite(p)) {
      _items.removeWhere((f) => f.key == p.key);
    } else {
      _items.insert(0, p);
    }
    notifyListeners();
    await _save();
  }

  Future<void> remove(Place p) async {
    _items.removeWhere((f) => f.key == p.key);
    notifyListeners();
    await _save();
  }

  /// Muda o nome de um ponto no mapa (vazio repõe o original).
  Future<void> rename(Place p, String name) async {
    final i = _items.indexWhere((f) => f.key == p.key);
    if (i < 0 || !_items[i].canRename) return;
    _items[i] = _items[i].renamed(name);
    notifyListeners();
    await _save();
  }

  /// [newIndex] é a posição final (já ajustada, como em onReorderItem).
  Future<void> reorder(int oldIndex, int newIndex) async {
    final p = _items.removeAt(oldIndex);
    _items.insert(newIndex, p);
    notifyListeners();
    await _save();
  }
}

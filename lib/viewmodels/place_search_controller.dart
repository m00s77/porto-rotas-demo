import 'dart:async';
import 'package:flutter/widgets.dart';
import '../core/result.dart';
import '../data/trip_repository.dart';
import '../models/place.dart';

/// Estado de uma caixa de pesquisa (origem ou destino): texto, sugestões e
/// pesquisa em curso. Cada caixa tem o seu: escrever numa não redesenha a outra.
class PlaceSearchController extends ChangeNotifier {
  final TripRepository _repo;
  final Duration debounce;
  final TextEditingController text = TextEditingController();

  List<Place> suggestions = const [];
  bool searching = false;

  /// Ponto tocado no mapa, ou posição atual, que está na caixa (pode guardar-se nos favoritos).
  Place? point;

  Timer? _debounce;

  /// Nº do último pedido: respostas atrasadas de pedidos anteriores são ignoradas
  /// (ex.: a resposta de "ovi" chegar depois da de "ovide").
  int _seq = 0;

  /// Muda sempre que se escreve na caixa ou o texto dela é substituído.
  int get revision => _revision;
  int _revision = 0;

  PlaceSearchController(this._repo,
      {this.debounce = const Duration(milliseconds: 150)});

  void onChanged(String query) {
    _debounce?.cancel();
    _revision++;
    point = null; // o texto deixou de ser o do ponto
    final seq = ++_seq;
    final q = query.trim();
    if (q.length < 2) {
      _set(const [], searching: false);
      return;
    }
    // Resposta imediata: filtrar o que já está na lista.
    final nq = normalize(q);
    _set(suggestions.where((p) => normalize(p.name).contains(nq)).toList(),
        searching: true);

    _debounce = Timer(debounce, () async {
      final res = await _repo.searchPlaces(q);
      if (seq != _seq) return; // já há uma pesquisa mais recente
      _set(switch (res) { Ok(:final value) => value, Err() => suggestions },
          searching: false);
    });
  }

  /// Define o texto mostrado (local escolhido, ponto no mapa…) e fecha a pesquisa.
  void setText(String value, {Place? point}) {
    cancel();
    _revision++;
    this.point = point;
    text.text = value;
    _set(const [], searching: false);
  }

  void clear() => setText('');

  /// Cancela pesquisas em curso.
  void cancel() {
    _debounce?.cancel();
    _seq++;
    if (searching) _set(suggestions, searching: false);
  }

  void _set(List<Place> list, {required bool searching}) {
    suggestions = list;
    this.searching = searching;
    notifyListeners();
  }

  static const _accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'ê': 'e',
    'è': 'e',
    'í': 'i',
    'ì': 'i',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ò': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  /// Minúsculas e sem acentos, para comparar nomes.
  static String normalize(String s) =>
      s.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

  @override
  void dispose() {
    _debounce?.cancel();
    text.dispose();
    super.dispose();
  }
}

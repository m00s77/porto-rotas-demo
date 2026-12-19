import 'package:porto_rotas_demo/config/theme_controller.dart';
import 'package:porto_rotas_demo/core/local_store.dart';
import 'package:porto_rotas_demo/models/place.dart';
import 'package:porto_rotas_demo/models/preferences.dart';
import 'package:porto_rotas_demo/services/favorites_service.dart';
import 'package:porto_rotas_demo/services/preferences_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support.dart';

void main() {
  test('favoritos: adicionar, reordenar e remover ficam guardados', () async {
    final store = MemoryStore();
    final favs = FavoritesService(store);
    final a = place('Aliados', 41.148, -8.611),
        b = place('Trindade', 41.152, -8.609);
    await favs.toggle(a);
    await favs.toggle(b); // entra no topo
    expect(favs.items.map((p) => p.name), ['Trindade', 'Aliados']);
    await favs.reorder(0, 1);
    expect(favs.items.map((p) => p.name), ['Aliados', 'Trindade']);

    // Nova sessão: lê o que ficou gravado.
    final again = FavoritesService(store);
    expect(again.items.map((p) => p.name), ['Aliados', 'Trindade']);
    expect(again.isFavorite(place('Aliados', 41.148, -8.611)), isTrue);

    await again.toggle(a);
    expect(FavoritesService(store).items.map((p) => p.name), ['Trindade']);
  });

  test('favoritos: só os pontos no mapa mudam de nome', () async {
    final store = MemoryStore();
    final favs = FavoritesService(store);
    final stop = place('Aliados', 41.148, -8.611);
    final point = Place(
        id: 'p', name: 'Rua X, Porto', lat: 41.15, lon: -8.6, type: 'address');
    await favs.toggle(stop);
    await favs.toggle(point);
    await favs.rename(stop, 'Outro');
    await favs.rename(point, ' Casa ');

    final again = FavoritesService(store);
    expect(again.items.map((p) => p.displayName), ['Casa', 'Aliados']);
    // Na pesquisa, o mesmo local continua marcado como favorito.
    expect(again.isFavorite(point), isTrue);

    await again.rename(again.items.first, '  ');
    expect(again.items.first.displayName, 'Rua X, Porto');
  });

  test('opções guardadas sobrevivem a nova sessão', () async {
    final store = MemoryStore();
    await PreferencesStore(store).save(
      const AppPreferences(
          arriveBy: true,
          maxWalk: 500,
          modes: {'BUS'},
          optimize: 'fewertransfers'),
    );
    final p = PreferencesStore(store).load();
    expect(p.arriveBy, isTrue);
    expect(p.maxWalk, 500);
    expect(p.modes, {'BUS'});
    expect(p.optimize, 'fewertransfers');
  });

  test('opções corrompidas voltam às de origem', () {
    final store = MemoryStore({PreferencesStore.key: '{nope'});
    expect(PreferencesStore(store).load().modes, const AppPreferences().modes);
  });

  test('tema guardado', () async {
    final store = MemoryStore();
    await ThemeController(store).setMode(ThemeMode.dark);
    expect(ThemeController(store).mode, ThemeMode.dark);
  });
}

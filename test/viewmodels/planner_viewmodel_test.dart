import 'package:porto_rotas_demo/core/local_store.dart';
import 'package:porto_rotas_demo/core/result.dart';
import 'package:porto_rotas_demo/models/preferences.dart';
import 'package:porto_rotas_demo/services/location_provider.dart';
import 'package:porto_rotas_demo/services/preferences_store.dart';
import 'package:porto_rotas_demo/viewmodels/planner_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import '../support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeTripRepository repo;
  late MemoryStore store;
  late PlannerViewModel vm;

  PlannerViewModel make({FakeLocation? location}) => PlannerViewModel(
        repository: repo,
        prefsStore: PreferencesStore(store),
        location: location ?? FakeLocation(),
        now: () => fixtureDate,
      );

  setUp(() {
    repo = FakeTripRepository();
    store = MemoryStore();
    vm = make();
  });
  tearDown(() => vm.dispose());

  test('escolher origem e destino planeia a viagem', () async {
    await vm.selectPlace(place('Praça Central', 41.112, -8.605), true);
    expect(repo.planCalls, isEmpty);
    await vm.selectPlace(place('Gaia', 41.0955, -8.577), false);
    expect(repo.planCalls, hasLength(1));
    expect(vm.trips, hasLength(5));
    expect(vm.originSearch.text.text, 'Praça Central');
    expect(vm.loading, isFalse);
  });

  test('sem "A pé" nas opções, a rota só a pé desaparece', () async {
    store.data[PreferencesStore.key] = '{"modes":["TRANSIT"]}';
    vm = make();
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    expect(vm.trips, hasLength(4));
  });

  test('ponto tocado no mapa pode guardar-se; escolher um local limpa-o', () {
    vm.onMapTap(const LatLng(41.15, -8.61));
    final p = vm.originSearch.point!;
    expect((p.lat, p.lon, p.canRename), (41.15, -8.61, true));
    expect(p.name, vm.originSearch.text.text);

    vm.swap();
    expect(vm.originSearch.point, isNull);
    expect(vm.destSearch.point, same(p));

    vm.selectPlace(place('Gaia', 41.0955, -8.577), false);
    expect(vm.destSearch.point, isNull);
  });

  test('"Chegar às" vai no pedido e "Agora" volta à partida', () async {
    store.data[PreferencesStore.key] = '{"arriveBy":true}';
    vm = make();
    expect(vm.prefs.arriveBy, isFalse); // abre sempre em "Agora"
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    final at = fixtureDate.add(const Duration(hours: 2));
    vm.updateDateTime(at, arriveBy: true);
    expect(repo.planCalls.last.prefs.arriveBy, isTrue);
    expect(repo.planCalls.last.dateTime, at);
    vm.resetToNow();
    expect(repo.planCalls.last.prefs.arriveBy, isFalse);
    expect(repo.planCalls.last.dateTime, fixtureDate);
  });

  test('erro do servidor aparece como mensagem', () async {
    repo.planResult = const Err(Failure(FailureKind.network));
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    expect(vm.trips, isEmpty);
    expect(vm.errorMessage, 'Sem ligação ao servidor de rotas.');
  });

  test('guardar opções grava-as e repete a pesquisa', () async {
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    vm.updatePrefs(const AppPreferences(maxWalk: 500));
    await Future<void>.delayed(Duration.zero);
    expect(repo.planCalls, hasLength(2));
    expect(repo.planCalls.last.prefs.maxWalk, 500);
    expect(PreferencesStore(store).load().maxWalk, 500);
  });

  test('detalhe, paradas expandidas e destaque', () async {
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    vm.selectTrip(2);
    expect(vm.showDetail, isTrue);
    expect(vm.activeTrip!.subTrips[1].lineCode, 'D42');

    final before = vm.expandedStops;
    vm.toggleStops('k');
    expect(vm.expandedStops, {'k'});
    expect(identical(before, vm.expandedStops), isFalse,
        reason: 'conjunto novo para os Selectors');

    final p = vm.activeTrip!.subTrips[1].passings.first.point;
    vm.highlightStop(p);
    expect(vm.highlightedStop, p);
    vm.highlightStop(p); // 2.º toque desliga
    expect(vm.highlightedStop, isNull);

    vm.backToList();
    expect(vm.showDetail, isFalse);
  });

  test('inverter troca pontos e textos', () async {
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    vm.swap();
    expect(vm.originSearch.text.text, 'B');
    expect(vm.destSearch.text.text, 'A');
    expect(vm.origin!.latitude, 41.0955);
  });

  test('limpar origem apaga as rotas', () async {
    await vm.selectPlace(place('A', 41.112, -8.605), true);
    await vm.selectPlace(place('B', 41.0955, -8.577), false);
    vm.clearOrigin();
    expect(vm.trips, isEmpty);
    expect(vm.origin, isNull);
  });

  test('a minha localização define a origem', () async {
    await vm.useMyLocation();
    expect(vm.origin, isNotNull);
    expect(vm.originSearch.text.text, PlannerViewModel.myLocationLabel);
    // Pode guardar-se nos favoritos; o nome por omissão são as coordenadas.
    expect(vm.originSearch.point!.lat, vm.origin!.latitude);
    expect(
        vm.originSearch.point!.name, isNot(PlannerViewModel.myLocationLabel));
  });

  test('a localização não apaga a origem escrita ou escolhida entretanto',
      () async {
    var locating = vm.useMyLocation();
    vm.originSearch.text.text = 'trin';
    vm.originSearch.onChanged('trin');
    await locating;
    expect(vm.originSearch.text.text, 'trin');
    expect(vm.origin, isNull);

    locating = vm.useMyLocation();
    await vm.selectPlace(place('Trindade', 41.152, -8.609), true);
    await locating;
    expect(vm.originSearch.text.text, 'Trindade');
    expect(vm.origin!.latitude, 41.152);
  });

  test('cancelar a pesquisa não impede a localização de chegar', () async {
    final locating = vm.useMyLocation();
    vm.originSearch.cancel();
    await locating;
    expect(vm.originSearch.text.text, PlannerViewModel.myLocationLabel);
  });

  test('sem permissão de localização mostra aviso', () async {
    vm = make(location: FakeLocation(status: LocationStatus.denied));
    await vm.useMyLocation();
    expect(vm.origin, isNull);
    expect(vm.errorMessage, 'Sem permissão de localização.');
  });

  test('pesquisa: ignora respostas atrasadas e mostra resultados', () async {
    repo.searchResult = Ok([place('Aliados', 41.148, -8.611)]);
    vm.originSearch.onChanged('al');
    vm.originSearch.onChanged('ali');
    expect(vm.originSearch.searching, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(repo.searchCalls, ['ali'],
        reason: 'debounce: só o último texto vai ao servidor');
    expect(vm.originSearch.suggestions.single.name, 'Aliados');
    expect(vm.originSearch.searching, isFalse);
  });

  test('tocar numa paragem intermédia no mapa destaca-a e abre a lista',
      () async {
    await vm.selectPlace(place('Praça Central', 41.112, -8.605), true);
    await vm.selectPlace(place('Gaia', 41.0955, -8.577), false);
    vm.selectTrip(2);
    final stops = vm.activeTrip!.subTrips[1].passings;
    final mid = stops[stops.length ~/ 2].point!;
    vm.tapMapStop(mid);
    expect(vm.highlightedStop, mid);
    expect(vm.expandedStops, contains('2-1'));
    vm.tapMapStop(mid);
    expect(vm.highlightedStop, isNull, reason: '2.º toque desliga');
  });
}

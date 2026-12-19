import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';
import '../core/result.dart';
import '../data/trip_repository.dart';
import '../domain/trip_filter.dart';
import '../models/place.dart';
import '../models/preferences.dart';
import '../models/trip.dart';
import '../services/location_provider.dart';
import '../services/preferences_store.dart';
import 'place_search_controller.dart';
import 'route_camera.dart';
import '../l10n/strings.dart';

/// Coordena o planeamento: origem/destino, hora, opções, rotas e seleção.
/// A pesquisa de locais, a câmara do mapa, a localização e a gravação das
/// opções estão em classes próprias (injetadas), uma responsabilidade cada.
class PlannerViewModel extends ChangeNotifier {
  final TripRepository _repo;
  final PreferencesStore _prefsStore;
  final LocationProvider _location;
  final DateTime Function() _now;

  final RouteCamera camera;
  final PlaceSearchController originSearch;
  final PlaceSearchController destSearch;

  PlannerViewModel({
    required TripRepository repository,
    required PreferencesStore prefsStore,
    LocationProvider location = const GeolocatorLocationProvider(),
    RouteCamera? camera,
    DateTime Function()? now,
  })  : _repo = repository,
        _prefsStore = prefsStore,
        _location = location,
        _now = now ?? DateTime.now,
        camera = camera ?? RouteCamera(),
        originSearch = PlaceSearchController(repository),
        destSearch = PlaceSearchController(repository) {
    // A app abre sempre em "Agora" (partida); "Chegar às" não passa de sessão.
    prefs = _prefsStore.load().copyWith(arriveBy: false);
    selectedDateTime = _now();
  }

  static String get myLocationLabel => S.current.myLocation;

  // ---- Estado -------------------------------------------------------------

  LatLng? origin;
  LatLng? destination;

  /// Em modo "Agora" a hora acompanha o relógio; ao escolher uma hora, fica fixa.
  bool followNow = true;
  late DateTime selectedDateTime;

  /// Hora usada nos pedidos: em modo "Agora" é sempre a hora atual.
  DateTime get queryDateTime => followNow ? _now() : selectedDateTime;

  late AppPreferences prefs;

  List<Trip> trips = const [];
  int selectedTripIndex = 0;
  bool showDetail = false;

  /// Imutável: cada alteração cria um conjunto novo (os Selectors detetam-na).
  Set<String> expandedStops = const {};

  /// Paragem destacada no mapa (tocada no detalhe da rota).
  LatLng? highlightedStop;

  bool loading = false;
  bool locating = false;
  String? errorMessage;

  Trip? get activeTrip =>
      (selectedTripIndex < trips.length) ? trips[selectedTripIndex] : null;
  bool get hasEndpoints => origin != null && destination != null;

  /// Nº do último pedido de rotas: respostas atrasadas são ignoradas.
  int _planSeq = 0;

  // ---- Origem e destino ---------------------------------------------------

  static String _coordsLabel(LatLng p) => S.current.mapPoint(
      '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}');

  /// Põe um ponto (tocado no mapa ou a posição atual) na caixa; [text] é o que
  /// se mostra, por omissão as coordenadas.
  static void _setPoint(PlaceSearchController search, LatLng p,
      {String? text}) {
    final label = _coordsLabel(p);
    search.setText(text ?? label,
        point: Place(
            id: '${p.latitude},${p.longitude}',
            name: label,
            lat: p.latitude,
            lon: p.longitude,
            type: 'point'));
  }

  void onMapTap(LatLng point) {
    _cancelSearches();
    if (origin == null) {
      origin = point;
      _setPoint(originSearch, point);
    } else {
      destination = point;
      _setPoint(destSearch, point);
    }
    notifyListeners();
    planTrip();
  }

  Future<void> selectPlace(Place place, bool isOrigin) async {
    _cancelSearches();
    final p = LatLng(place.lat, place.lon);
    if (isOrigin) {
      origin = p;
      originSearch.setText(place.displayName);
    } else {
      destination = p;
      destSearch.setText(place.displayName);
    }
    notifyListeners();
    await planTrip();
  }

  void clearOrigin() {
    _cancelSearches();
    origin = null;
    originSearch.clear();
    _clearTrips();
    notifyListeners();
  }

  void clearDest() {
    _cancelSearches();
    destination = null;
    destSearch.clear();
    _clearTrips();
    notifyListeners();
  }

  void swap() {
    final tmp = origin;
    origin = destination;
    destination = tmp;
    final tmpText = originSearch.text.text, tmpPoint = originSearch.point;
    originSearch.setText(destSearch.text.text, point: destSearch.point);
    destSearch.setText(tmpText, point: tmpPoint);
    notifyListeners();
    planTrip();
  }

  void _cancelSearches() {
    originSearch.cancel();
    destSearch.cancel();
  }

  /// Define a origem com a posição atual do dispositivo.
  Future<void> useMyLocation() async {
    if (locating) return;
    locating = true;
    notifyListeners();
    // Se entretanto se escrever ou escolher outra origem, essa é que fica.
    var revision = originSearch.revision;
    try {
      switch (await _location.ensurePermission()) {
        case LocationStatus.serviceOff:
          errorMessage = S.current.locationOff;
          return;
        case LocationStatus.denied:
          errorMessage = S.current.locationDenied;
          return;
        case LocationStatus.ok:
          break;
      }
      // Posição em cache primeiro (rápida), depois a posição atual.
      final last = await _location.lastKnown();
      if (originSearch.revision != revision) return;
      if (last != null) {
        _setOrigin(last);
        revision = originSearch.revision;
      }
      final current = await _location.current();
      if (originSearch.revision != revision) return;
      _setOrigin(current);
    } catch (e) {
      debugPrint('Location Error: $e');
      if (origin == null) {
        errorMessage = S.current.locationFailed;
      }
    } finally {
      locating = false;
      notifyListeners();
    }
    await planTrip();
  }

  void _setOrigin(LatLng p) {
    origin = p;
    _setPoint(originSearch, p, text: myLocationLabel);
    errorMessage = null;
    if (destination == null) camera.moveTo(p);
    notifyListeners();
  }

  // ---- Rotas --------------------------------------------------------------

  void _clearTrips() {
    _planSeq++;
    trips = const [];
    loading = false;
    showDetail = false;
    highlightedStop = null;
    expandedStops = const {};
    errorMessage = null;
  }

  Future<void> planTrip() async {
    if (!hasEndpoints) return;
    // Origem e destino definidos: esconder o teclado para mostrar as rotas.
    FocusManager.instance.primaryFocus?.unfocus();

    final seq = ++_planSeq;
    loading = true;
    errorMessage = null;
    showDetail = false;
    highlightedStop = null;
    expandedStops = const {};
    notifyListeners();

    final res = await _repo.planTrip(TripQuery(
      origin: origin!,
      destination: destination!,
      dateTime: queryDateTime,
      prefs: prefs,
    ));
    if (seq != _planSeq) return; // entretanto houve outro pedido

    switch (res) {
      case Ok(:final value):
        trips = filterTripsByModes(value, prefs.modes);
        if (value.isNotEmpty && trips.isEmpty) {
          errorMessage = emptyAfterFilterMessage(prefs.modes);
        }
      case Err(:final failure):
        debugPrint('planTrip: $failure');
        errorMessage = failure.message;
    }
    selectedTripIndex = 0;
    loading = false;
    notifyListeners();
    _fitAfterLayout();
  }

  /// Arrastar para baixo: repete a pesquisa (com a hora atual, em modo "Agora").
  Future<void> refresh() => planTrip();

  void selectTrip(int index) {
    selectedTripIndex = index;
    showDetail = true;
    notifyListeners();
    _fitAfterLayout();
  }

  void backToList() {
    showDetail = false;
    highlightedStop = null;
    notifyListeners();
    _fitAfterLayout();
  }

  void toggleStops(String key) {
    expandedStops = expandedStops.contains(key)
        ? ({...expandedStops}..remove(key))
        : {...expandedStops, key};
    notifyListeners();
  }

  void highlightStop(LatLng? point) {
    highlightedStop = (point != null && point == highlightedStop)
        ? null
        : point; // 2.º toque desliga
    notifyListeners();
    if (highlightedStop != null) camera.ensureVisible(highlightedStop!);
  }

  /// Paragem tocada no mapa: destaca-a e, se for intermédia, abre a lista de
  /// paragens desse troço no detalhe, para aparecer destacada também lá.
  void tapMapStop(LatLng point) {
    final trip = activeTrip;
    if (trip != null) {
      for (var s = 0; s < trip.subTrips.length; s++) {
        final ps = trip.subTrips[s].passings;
        final i = ps.indexWhere((p) => p.point == point);
        if (i > 0 && i < ps.length - 1) {
          expandedStops = {...expandedStops, '$selectedTripIndex-$s'};
          break;
        }
      }
    }
    highlightStop(point);
  }

  // ---- Hora e opções (alterações voltam a pesquisar) -----------------------

  /// Hora escolhida: de partida ou, com [arriveBy], de chegada.
  void updateDateTime(DateTime dt, {bool arriveBy = false}) {
    followNow = false;
    prefs = prefs.copyWith(arriveBy: arriveBy);
    selectedDateTime = dt;
    notifyListeners();
    planTrip();
  }

  /// Volta ao modo "Agora" (partida à hora atual).
  void resetToNow() {
    followNow = true;
    prefs = prefs.copyWith(arriveBy: false);
    selectedDateTime = _now();
    notifyListeners();
    planTrip();
  }

  void updatePrefs(AppPreferences p) {
    prefs = p;
    _prefsStore.save(p); // manter entre sessões
    notifyListeners();
    planTrip();
  }

  // ---- Mapa ---------------------------------------------------------------

  /// O painel muda de altura com os resultados: enquadrar só depois do redesenho.
  void _fitAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => fitRoute());

  /// Enquadra no mapa a origem, o destino e o percurso da rota ativa.
  void fitRoute() => camera.fit([
        if (origin != null) origin!,
        if (destination != null) destination!,
        for (final sub in activeTrip?.subTrips ?? const <SubTrip>[])
          ...sub.breakpoints,
      ]);

  @override
  void dispose() {
    originSearch.dispose();
    destSearch.dispose();
    camera.dispose();
    super.dispose();
  }
}

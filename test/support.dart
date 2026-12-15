import 'dart:convert';
import 'dart:io';
import 'package:porto_rotas_demo/core/result.dart';
import 'package:porto_rotas_demo/data/trip_repository.dart';
import 'package:porto_rotas_demo/models/place.dart';
import 'package:porto_rotas_demo/models/trip.dart';
import 'package:porto_rotas_demo/services/location_provider.dart';
import 'package:latlong2/latlong.dart';

/// Exemplo FICTÍCIO no formato da resposta de rotas (1 a pé + 4 de autocarro,
/// uma com tempo real).
Map<String, dynamic> planFixture() =>
    jsonDecode(File('test/fixtures/sample_trips.json').readAsStringSync())
        as Map<String, dynamic>;

final DateTime fixtureDate = DateTime(2026, 12, 14, 18, 7);

List<Trip> fixtureTrips() => (planFixture()['trips'] as List)
    .cast<Map<String, dynamic>>()
    .map((e) => Trip.fromJson(e, fixtureDate))
    .toList();

Place place(String name, double lat, double lon) =>
    Place(id: name, name: name, lat: lat, lon: lon, type: 'stop');

/// Repositório falso: devolve o que o teste definir e regista os pedidos.
class FakeTripRepository implements TripRepository {
  Result<List<Trip>> planResult;
  Result<List<Place>> searchResult;
  final List<TripQuery> planCalls = [];
  final List<String> searchCalls = [];

  FakeTripRepository({Result<List<Trip>>? plan, Result<List<Place>>? search})
      : planResult = plan ?? Ok(fixtureTrips()),
        searchResult = search ?? const Ok([]);

  @override
  Future<Result<List<Trip>>> planTrip(TripQuery query) async {
    planCalls.add(query);
    return planResult;
  }

  @override
  Future<Result<List<Place>>> searchPlaces(String query) async {
    searchCalls.add(query);
    return searchResult;
  }
}

class FakeLocation implements LocationProvider {
  LocationStatus status;
  LatLng position;
  FakeLocation(
      {this.status = LocationStatus.ok,
      this.position = const LatLng(41.15, -8.61)});

  @override
  Future<LocationStatus> ensurePermission() async => status;
  @override
  Future<LatLng?> lastKnown() async => null;
  @override
  Future<LatLng> current() async => position;
}

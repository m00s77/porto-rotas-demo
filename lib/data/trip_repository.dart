import 'package:latlong2/latlong.dart';
import '../core/result.dart';
import '../models/place.dart';
import '../models/preferences.dart';
import '../models/trip.dart';

/// Pedido de rotas: origem, destino, hora e preferências do utilizador.
class TripQuery {
  final LatLng origin;
  final LatLng destination;
  final DateTime dateTime;
  final AppPreferences prefs;

  const TripQuery(
      {required this.origin,
      required this.destination,
      required this.dateTime,
      required this.prefs});
}

/// Fonte de locais e rotas. A app depende só desta interface, o que permite
/// trocar a origem dos dados (aqui: DemoTripRepository, com dados fictícios;
/// numa versão real: um cliente HTTP para a API de transportes) e testar com
/// implementações falsas.
abstract interface class TripRepository {
  Future<Result<List<Place>>> searchPlaces(String query);
  Future<Result<List<Trip>>> planTrip(TripQuery query);
}

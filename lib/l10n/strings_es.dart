import 'strings.dart';

/// Español.
class SEs extends S {
  const SEs();

  @override
  String get code => 'es';

  @override
  String get close => 'Cerrar';
  @override
  String get cancel => 'Cancelar';
  @override
  String get save => 'Guardar';
  @override
  String get apply => 'Aplicar';
  @override
  String get now => 'Ahora';
  @override
  String get share => 'Compartir';
  @override
  String get remove => 'Eliminar';
  @override
  String get rename => 'Cambiar el nombre';
  @override
  String get clear => 'Borrar';
  @override
  String get origin => 'Origen';
  @override
  String get destination => 'Destino';
  @override
  String get stop => 'Parada';
  @override
  String stopsCount(int n) => n == 1 ? '1 parada' : '$n paradas';
  @override
  String line(String code) => 'Línea $code';
  @override
  String get walk => 'A pie';
  @override
  String get favorites => 'Favoritos';
  @override
  String get none => 'Ninguno';

  @override
  String get options => 'Opciones';
  @override
  String get schedule => 'Horario';
  @override
  String get departAt => 'Salir a las';
  @override
  String get arriveBy => 'Llegar antes de';
  @override
  String get transport => 'Transportes';
  @override
  String get walkRadius => 'Máx. a pie';
  @override
  String get theme => 'Tema';
  @override
  String get themeSystem => 'Sistema';
  @override
  String get themeLight => 'Claro';
  @override
  String get themeDark => 'Oscuro';
  @override
  String get language => 'Idioma';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get priority => 'Prioridad';
  @override
  String get optFastest => 'Más rápido';
  @override
  String get optFewerTransfers => 'Menos transbordos';
  @override
  String get optLeastWalking => 'Menos a pie';
  @override
  String get optGreenways => 'Rutas verdes';
  @override
  String get modeTransit => 'Todos los transportes';
  @override
  String get modeBus => 'Autobús';
  @override
  String get modeSubway => 'Metro';
  @override
  String get modeRail => 'Tren';
  @override
  String get modeFerry => 'Barco';
  @override
  String favoritesManage(int n) => n == 0
      ? 'Ninguno · gestionar'
      : '$n ${n == 1 ? 'lugar' : 'lugares'} · gestionar';
  @override
  String get pickAtLeastOne => 'Elija al menos uno';

  @override
  String get departure => 'Salida';
  @override
  String get arrival => 'Llegada';
  @override
  String nowAt(String time) => 'Ahora · $time';
  @override
  String get backToNow => 'Volver a ahora';
  @override
  String get backToRoutes => 'Volver a las rutas';
  @override
  String get noRoutesRetry =>
      'No hay rutas para este trayecto.\nDeslice hacia abajo para volver a intentarlo.';
  @override
  String get searchHint =>
      'Busque o toque el mapa para definir el origen y el destino.';
  @override
  String get reminderStarted =>
      'Recordatorio activado: el móvil sonará 5 min antes de la salida.';
  @override
  String get reminderStopped => 'Recordatorio desactivado.';
  @override
  String get reminderDenied =>
      'Para que suene la alarma, permita las notificaciones de la app en Ajustes.';
  @override
  String get reminderUnavailable => 'Esta salida ya no está disponible.';
  @override
  String get stopReminder => 'Desactivar recordatorio';
  @override
  String get remindMe => 'Avisarme 5 min antes de la salida';
  @override
  String countdown(int minutes) {
    if (minutes <= 0) return 'Sale ahora';
    if (minutes < 60) return 'En $minutes min';
    final h = minutes ~/ 60, r = minutes % 60;
    return 'En $h h${r > 0 ? ' ${r.toString().padLeft(2, '0')} min' : ''}';
  }

  @override
  String get cantOpenMaps => 'No se pudo abrir Google Maps.';
  @override
  String get shareOptDest => 'Destino y hora de llegada';
  @override
  String get shareOptDestDesc =>
      'Ubicación del destino y hora prevista de llegada';
  @override
  String get shareOptFull => 'Ruta completa';
  @override
  String get shareOptFullDesc =>
      'Origen y destino, salida y llegada, líneas y pasos, con imagen del mapa';
  @override
  String shareSubjectArrival(String dest) => 'Llegada a $dest';
  @override
  String shareSubjectRoute(String from, String to) => 'Ruta: $from → $to';
  @override
  String shareFailed(Object e) => 'No se pudo compartir: $e';
  @override
  String get shareToday => 'hoy';
  @override
  String get shareTomorrow => 'mañana';
  @override
  String shareOnDate(String ddmm) => 'el $ddmm';
  @override
  String onMyWayTo(String dest) => 'Voy de camino a $dest';
  @override
  String expectedArrival(String day, String time) =>
      'Llegada prevista $day a las $time';
  @override
  String transitRoute(String day) => 'Ruta en transporte público ($day)';
  @override
  String get departureLabel => 'Salida';
  @override
  String get arrivalLabel => 'Llegada';
  @override
  String get noTransfers => 'sin transbordos';
  @override
  String transfers(int n) => '$n transbordo${n == 1 ? '' : 's'}';
  @override
  String get routeSteps => 'Recorrido:';
  @override
  String toPlace(String name) => ' hasta $name';
  @override
  String direction(String headsign) => ' (dirección $headsign)';
  @override
  String get viewOnMap => 'Ver el trayecto en el mapa:';


  @override
  String get ongoingChannel => 'Recordatorio en curso';
  @override
  String get ongoingChannelDesc =>
      'Cuenta atrás hasta la salida mientras el recordatorio está activo';
  @override
  String get alarmChannel => 'Alarma de salida';
  @override
  String get alarmChannelDesc => 'Suena 5 minutos antes de la salida';
  @override
  String get alarmBefore => 'alarma 5 min antes';
  @override
  String get alarmTitle => '¡Quedan 5 min!';
  @override
  String get alarmTitleLess => '¡Quedan menos de 5 min!';
  @override
  String departsAt(String time, String? stop) =>
      'Sale a las $time${(stop ?? '').isNotEmpty ? ' de $stop' : ''}';

  @override
  String get date => 'Fecha';
  @override
  String get time => 'Hora';
  @override
  String get today => 'Hoy';
  @override
  String get tomorrow => 'Mañana';
  @override
  List<String> get weekdays => const [
        'lunes', 'martes', 'miércoles', 'jueves', 'viernes', //
        'sábado', 'domingo'
      ];
  @override
  List<String> get months => const [
        'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
        'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
      ];

  @override
  String get noFavoritesLong =>
      'Aún no tiene favoritos.\nToque la ☆ de una sugerencia de búsqueda para guardarla aquí.';
  @override
  String get noFavoritesShort =>
      'Aún no tiene favoritos. Toque la ☆ de una sugerencia para guardarla.';
  @override
  String get dragToReorder => 'Arrastre ☰ para cambiar el orden.';
  @override
  String get addFavorite => 'Añadir a favoritos';
  @override
  String get savePoint => 'Guardar este punto';
  @override
  String version(String version) => 'Versión $version';
  @override
  String get removeFavorite => 'Quitar de favoritos';
  @override
  String get useMyLocation => 'Usar mi ubicación';
  @override
  String get myLocation => 'Mi ubicación';
  @override
  String mapPoint(String coords) => 'Punto en el mapa ($coords)';
  @override
  String get swapEnds => 'Intercambiar origen y destino';

  @override
  String get fitRoute => 'Ajustar ruta';
  @override
  String get panelHeight => 'Altura del panel';
  @override
  String get demoBadge => 'Demo · datos ficticios';
  @override
  String fareZones(String codes) => 'Zonas: $codes';
  @override
  String get fareDayPass => 'Pase 24 h';
  @override
  String fareMonthly(int n) => 'Abono mensual: $n zonas';
  @override
  String get fareTitle => 'Título necesario';
  @override
  String get walkNavToStop => 'Ir a pie hasta la parada';
  @override
  String get walkNavToDest => 'Ir a pie hasta el destino';
  @override
  String get realtime => 'Tiempo real';
  @override
  String get departureLower => 'salida';

  @override
  String get locationOff => 'La ubicación está desactivada en el dispositivo.';
  @override
  String get locationDenied => 'Sin permiso de ubicación.';
  @override
  String get locationFailed => 'No se pudo obtener su ubicación.';
  @override
  String get emptyWalkOnly => 'No hay rutas solo a pie para este trayecto.';
  @override
  String get emptyTransit =>
      'No hay rutas en transporte para este trayecto. Active «A pie» en Opciones para ver la ruta a pie.';
  @override
  String get errNetwork => 'Sin conexión con el servidor de rutas.';
  @override
  String get errTimeout => 'El servidor de rutas tardó demasiado en responder.';
  @override
  String errServer(int? status) =>
      'El servidor de rutas devolvió un error${status != null ? ' ($status)' : ''}.';
  @override
  String get errParse => 'Respuesta no válida del servidor de rutas.';

}

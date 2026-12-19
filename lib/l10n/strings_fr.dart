import 'strings.dart';

/// Français.
class SFr extends S {
  const SFr();

  @override
  String get code => 'fr';

  @override
  String get close => 'Fermer';
  @override
  String get cancel => 'Annuler';
  @override
  String get save => 'Enregistrer';
  @override
  String get apply => 'Appliquer';
  @override
  String get now => 'Maintenant';
  @override
  String get share => 'Partager';
  @override
  String get remove => 'Supprimer';
  @override
  String get rename => 'Renommer';
  @override
  String get clear => 'Effacer';
  @override
  String get origin => 'Départ';
  @override
  String get destination => 'Arrivée';
  @override
  String get stop => 'Arrêt';
  @override
  String stopsCount(int n) => n == 1 ? '1 arrêt' : '$n arrêts';
  @override
  String line(String code) => 'Ligne $code';
  @override
  String get walk => 'À pied';
  @override
  String get favorites => 'Favoris';
  @override
  String get none => 'Aucun';

  @override
  String get options => 'Options';
  @override
  String get schedule => 'Horaire';
  @override
  String get departAt => 'Partir à';
  @override
  String get arriveBy => 'Arriver avant';
  @override
  String get transport => 'Transports';
  @override
  String get walkRadius => 'Marche max.';
  @override
  String get theme => 'Thème';
  @override
  String get themeSystem => 'Système';
  @override
  String get themeLight => 'Clair';
  @override
  String get themeDark => 'Sombre';
  @override
  String get language => 'Langue';
  @override
  String get languageSystem => 'Système';
  @override
  String get priority => 'Priorité';
  @override
  String get optFastest => 'Le plus rapide';
  @override
  String get optFewerTransfers => 'Moins de correspondances';
  @override
  String get optLeastWalking => 'Moins de marche';
  @override
  String get optGreenways => 'Itinéraires verts';
  @override
  String get modeTransit => 'Tous les transports';
  @override
  String get modeBus => 'Bus';
  @override
  String get modeSubway => 'Métro';
  @override
  String get modeRail => 'Train';
  @override
  String get modeFerry => 'Bateau';
  @override
  String favoritesManage(int n) =>
      n == 0 ? 'Aucun · gérer' : '$n ${n == 1 ? 'lieu' : 'lieux'} · gérer';
  @override
  String get pickAtLeastOne => 'Choisissez-en au moins un';

  @override
  String get departure => 'Départ';
  @override
  String get arrival => 'Arrivée';
  @override
  String nowAt(String time) => 'Maintenant · $time';
  @override
  String get backToNow => 'Revenir à maintenant';
  @override
  String get backToRoutes => 'Retour aux trajets';
  @override
  String get noRoutesRetry =>
      'Aucun trajet pour ce parcours.\nTirez vers le bas pour réessayer.';
  @override
  String get searchHint =>
      'Recherchez ou touchez la carte pour définir le départ et l\'arrivée.';
  @override
  String get reminderStarted =>
      'Rappel activé : le téléphone sonnera 5 min avant le départ.';
  @override
  String get reminderStopped => 'Rappel désactivé.';
  @override
  String get reminderDenied =>
      'Pour entendre l\'alarme, autorisez les notifications de l\'app dans les Paramètres.';
  @override
  String get reminderUnavailable => 'Ce départ n\'est plus disponible.';
  @override
  String get stopReminder => 'Désactiver le rappel';
  @override
  String get remindMe => 'Me rappeler 5 min avant le départ';
  @override
  String countdown(int minutes) {
    if (minutes <= 0) return 'Départ imminent';
    if (minutes < 60) return 'Dans $minutes min';
    final h = minutes ~/ 60, r = minutes % 60;
    return 'Dans $h h${r > 0 ? ' ${r.toString().padLeft(2, '0')} min' : ''}';
  }

  @override
  String get cantOpenMaps => 'Impossible d\'ouvrir Google Maps.';
  @override
  String get shareOptDest => 'Destination et heure d\'arrivée';
  @override
  String get shareOptDestDesc =>
      'Position de la destination et heure d\'arrivée prévue';
  @override
  String get shareOptFull => 'Trajet complet';
  @override
  String get shareOptFullDesc =>
      'Départ et arrivée, horaires, lignes et étapes, avec une image de la carte';
  @override
  String shareSubjectArrival(String dest) => 'Arrivée à $dest';
  @override
  String shareSubjectRoute(String from, String to) => 'Trajet : $from → $to';
  @override
  String shareFailed(Object e) => 'Impossible de partager : $e';
  @override
  String get shareToday => 'aujourd\'hui';
  @override
  String get shareTomorrow => 'demain';
  @override
  String shareOnDate(String ddmm) => 'le $ddmm';
  @override
  String onMyWayTo(String dest) => 'Je suis en route vers $dest';
  @override
  String expectedArrival(String day, String time) =>
      'Arrivée prévue $day à $time';
  @override
  String transitRoute(String day) => 'Trajet en transports en commun ($day)';
  @override
  String get departureLabel => 'Départ';
  @override
  String get arrivalLabel => 'Arrivée';
  @override
  String get noTransfers => 'sans correspondance';
  @override
  String transfers(int n) => '$n correspondance${n == 1 ? '' : 's'}';
  @override
  String get routeSteps => 'Itinéraire :';
  @override
  String toPlace(String name) => ' jusqu\'à $name';
  @override
  String direction(String headsign) => ' (direction $headsign)';
  @override
  String get viewOnMap => 'Voir le trajet sur la carte :';


  @override
  String get ongoingChannel => 'Rappel en cours';
  @override
  String get ongoingChannelDesc =>
      'Compte à rebours jusqu\'au départ tant que le rappel est actif';
  @override
  String get alarmChannel => 'Alarme de départ';
  @override
  String get alarmChannelDesc => 'Sonne 5 minutes avant le départ';
  @override
  String get alarmBefore => 'alarme 5 min avant';
  @override
  String get alarmTitle => 'Plus que 5 min !';
  @override
  String get alarmTitleLess => 'Moins de 5 min !';
  @override
  String departsAt(String time, String? stop) =>
      'Départ à $time${(stop ?? '').isNotEmpty ? ' de $stop' : ''}';

  @override
  String get date => 'Date';
  @override
  String get time => 'Heure';
  @override
  String get today => 'Aujourd\'hui';
  @override
  String get tomorrow => 'Demain';
  @override
  List<String> get weekdays => const [
        'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', //
        'samedi', 'dimanche'
      ];
  @override
  List<String> get months => const [
        'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', //
        'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'
      ];

  @override
  String get noFavoritesLong =>
      'Pas encore de favoris.\nTouchez l\'☆ d\'une suggestion de recherche pour l\'enregistrer ici.';
  @override
  String get noFavoritesShort =>
      'Pas encore de favoris. Touchez l\'☆ d\'une suggestion pour l\'enregistrer.';
  @override
  String get dragToReorder => 'Faites glisser ☰ pour changer l\'ordre.';
  @override
  String get addFavorite => 'Ajouter aux favoris';
  @override
  String get savePoint => 'Enregistrer ce point';
  @override
  String version(String version) => 'Version $version';
  @override
  String get removeFavorite => 'Retirer des favoris';
  @override
  String get useMyLocation => 'Utiliser ma position';
  @override
  String get myLocation => 'Ma position';
  @override
  String mapPoint(String coords) => 'Point sur la carte ($coords)';
  @override
  String get swapEnds => 'Inverser départ et arrivée';

  @override
  String get fitRoute => 'Recentrer le trajet';
  @override
  String get panelHeight => 'Hauteur du panneau';
  @override
  String get demoBadge => 'Démo · données fictives';
  @override
  String fareZones(String codes) => 'Zones : $codes';
  @override
  String get fareDayPass => 'Pass 24 h';
  @override
  String fareMonthly(int n) => 'Abonnement mensuel : $n zones';
  @override
  String get fareTitle => 'Titre nécessaire';
  @override
  String get walkNavToStop => 'Itinéraire à pied jusqu\'à l\'arrêt';
  @override
  String get walkNavToDest => 'Itinéraire à pied jusqu\'à la destination';
  @override
  String get realtime => 'Temps réel';
  @override
  String get departureLower => 'départ';

  @override
  String get locationOff => 'La localisation est désactivée sur l\'appareil.';
  @override
  String get locationDenied => 'Pas d\'autorisation de localisation.';
  @override
  String get locationFailed => 'Impossible d\'obtenir votre position.';
  @override
  String get emptyWalkOnly =>
      'Aucun trajet uniquement à pied pour ce parcours.';
  @override
  String get emptyTransit =>
      'Aucun trajet en transports pour ce parcours. Activez « À pied » dans les Options pour voir le trajet à pied.';
  @override
  String get errNetwork => 'Pas de connexion au serveur d\'itinéraires.';
  @override
  String get errTimeout =>
      'Le serveur d\'itinéraires a mis trop de temps à répondre.';
  @override
  String errServer(int? status) =>
      'Le serveur d\'itinéraires a renvoyé une erreur${status != null ? ' ($status)' : ''}.';
  @override
  String get errParse => 'Réponse invalide du serveur d\'itinéraires.';

}

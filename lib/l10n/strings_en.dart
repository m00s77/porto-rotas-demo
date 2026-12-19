import 'strings.dart';

/// English (also the fallback for unsupported system languages).
class SEn extends S {
  const SEn();

  @override
  String get code => 'en';

  @override
  String get close => 'Close';
  @override
  String get cancel => 'Cancel';
  @override
  String get save => 'Save';
  @override
  String get apply => 'Apply';
  @override
  String get now => 'Now';
  @override
  String get share => 'Share';
  @override
  String get remove => 'Remove';
  @override
  String get rename => 'Rename';
  @override
  String get clear => 'Clear';
  @override
  String get origin => 'From';
  @override
  String get destination => 'To';
  @override
  String get stop => 'Stop';
  @override
  String stopsCount(int n) => n == 1 ? '1 stop' : '$n stops';
  @override
  String line(String code) => 'Line $code';
  @override
  String get walk => 'Walk';
  @override
  String get favorites => 'Favourites';
  @override
  String get none => 'None';

  @override
  String get options => 'Options';
  @override
  String get schedule => 'When';
  @override
  String get departAt => 'Leave at';
  @override
  String get arriveBy => 'Arrive by';
  @override
  String get transport => 'Transport';
  @override
  String get walkRadius => 'Max walk';
  @override
  String get theme => 'Theme';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get language => 'Language';
  @override
  String get languageSystem => 'System';
  @override
  String get priority => 'Priority';
  @override
  String get optFastest => 'Fastest';
  @override
  String get optFewerTransfers => 'Fewer transfers';
  @override
  String get optLeastWalking => 'Less walking';
  @override
  String get optGreenways => 'Green routes';
  @override
  String get modeTransit => 'All transport';
  @override
  String get modeBus => 'Bus';
  @override
  String get modeSubway => 'Metro';
  @override
  String get modeRail => 'Train';
  @override
  String get modeFerry => 'Boat';
  @override
  String favoritesManage(int n) =>
      n == 0 ? 'None · manage' : '$n ${n == 1 ? 'place' : 'places'} · manage';
  @override
  String get pickAtLeastOne => 'Choose at least one';

  @override
  String get departure => 'Leave';
  @override
  String get arrival => 'Arrive';
  @override
  String nowAt(String time) => 'Now · $time';
  @override
  String get backToNow => 'Back to now';
  @override
  String get backToRoutes => 'Back to routes';
  @override
  String get noRoutesRetry =>
      'No routes for this trip.\nPull down to try again.';
  @override
  String get searchHint =>
      'Search or tap the map to set the start and destination.';
  @override
  String get reminderStarted =>
      'Reminder on: your phone will ring 5 min before departure.';
  @override
  String get reminderStopped => 'Reminder off.';
  @override
  String get reminderDenied =>
      'To hear the alarm, allow notifications for this app in Settings.';
  @override
  String get reminderUnavailable => 'This departure is no longer available.';
  @override
  String get stopReminder => 'Turn off reminder';
  @override
  String get remindMe => 'Remind me 5 min before departure';
  @override
  String countdown(int minutes) {
    if (minutes <= 0) return 'Leaving now';
    if (minutes < 60) return 'In $minutes min';
    final h = minutes ~/ 60, r = minutes % 60;
    return 'In $h h${r > 0 ? ' ${r.toString().padLeft(2, '0')} min' : ''}';
  }

  @override
  String get cantOpenMaps => 'Could not open Google Maps.';
  @override
  String get shareOptDest => 'Destination and arrival time';
  @override
  String get shareOptDestDesc =>
      'Location of the destination and the expected arrival time';
  @override
  String get shareOptFull => 'Full route';
  @override
  String get shareOptFullDesc =>
      'Start and destination, times, lines and steps, with a map image';
  @override
  String shareSubjectArrival(String dest) => 'Arriving at $dest';
  @override
  String shareSubjectRoute(String from, String to) => 'Route: $from → $to';
  @override
  String shareFailed(Object e) => 'Could not share: $e';
  @override
  String get shareToday => 'today';
  @override
  String get shareTomorrow => 'tomorrow';
  @override
  String shareOnDate(String ddmm) => 'on $ddmm';
  @override
  String onMyWayTo(String dest) => 'On my way to $dest';
  @override
  String expectedArrival(String day, String time) =>
      'Expected arrival $day at $time';
  @override
  String transitRoute(String day) => 'Public transport route ($day)';
  @override
  String get departureLabel => 'Departure';
  @override
  String get arrivalLabel => 'Arrival';
  @override
  String get noTransfers => 'no transfers';
  @override
  String transfers(int n) => '$n transfer${n == 1 ? '' : 's'}';
  @override
  String get routeSteps => 'Route:';
  @override
  String toPlace(String name) => ' to $name';
  @override
  String direction(String headsign) => ' (towards $headsign)';
  @override
  String get viewOnMap => 'See the route on the map:';


  @override
  String get ongoingChannel => 'Active reminder';
  @override
  String get ongoingChannelDesc =>
      'Countdown to departure while the reminder is on';
  @override
  String get alarmChannel => 'Departure alarm';
  @override
  String get alarmChannelDesc => 'Rings 5 minutes before departure';
  @override
  String get alarmBefore => 'alarm 5 min before';
  @override
  String get alarmTitle => '5 min to go!';
  @override
  String get alarmTitleLess => 'Less than 5 min to go!';
  @override
  String departsAt(String time, String? stop) =>
      'Leaves at $time${(stop ?? '').isNotEmpty ? ' from $stop' : ''}';

  @override
  String get date => 'Date';
  @override
  String get time => 'Time';
  @override
  String get today => 'Today';
  @override
  String get tomorrow => 'Tomorrow';
  @override
  List<String> get weekdays => const [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', //
        'Saturday', 'Sunday'
      ];
  @override
  List<String> get months => const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];

  @override
  String get noFavoritesLong =>
      'No favourites yet.\nTap the ☆ on a search suggestion to save it here.';
  @override
  String get noFavoritesShort =>
      'No favourites yet. Tap the ☆ on a suggestion to save it.';
  @override
  String get dragToReorder => 'Drag ☰ to reorder.';
  @override
  String get addFavorite => 'Add to favourites';
  @override
  String get savePoint => 'Save this point';
  @override
  String version(String version) => 'Version $version';
  @override
  String get removeFavorite => 'Remove from favourites';
  @override
  String get useMyLocation => 'Use my location';
  @override
  String get myLocation => 'My location';
  @override
  String mapPoint(String coords) => 'Point on map ($coords)';
  @override
  String get swapEnds => 'Swap start and destination';

  @override
  String get fitRoute => 'Fit route';
  @override
  String get panelHeight => 'Panel height';
  @override
  String get demoBadge => 'Demo · sample data';
  @override
  String fareZones(String codes) => 'Zones: $codes';
  @override
  String get fareDayPass => '24 h pass';
  @override
  String fareMonthly(int n) => 'Monthly pass: $n zones';
  @override
  String get fareTitle => 'Ticket needed';
  @override
  String get walkNavToStop => 'Walking directions to the stop';
  @override
  String get walkNavToDest => 'Walking directions to the destination';
  @override
  String get realtime => 'Real time';
  @override
  String get departureLower => 'departs';

  @override
  String get locationOff => 'Location is turned off on this device.';
  @override
  String get locationDenied => 'No location permission.';
  @override
  String get locationFailed => 'Could not get your location.';
  @override
  String get emptyWalkOnly => 'No walking-only routes for this trip.';
  @override
  String get emptyTransit =>
      'No public transport routes for this trip. Turn on "Walk" in Options to see the walking route.';
  @override
  String get errNetwork => 'No connection to the route server.';
  @override
  String get errTimeout => 'The route server took too long to respond.';
  @override
  String errServer(int? status) =>
      'The route server returned an error${status != null ? ' ($status)' : ''}.';
  @override
  String get errParse => 'Invalid response from the route server.';

}

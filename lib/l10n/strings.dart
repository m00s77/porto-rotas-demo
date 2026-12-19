import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_pt.dart';

/// Textos da app num idioma. Nos widgets: `S.of(context)`; fora da árvore de
/// widgets (serviços, viewmodels): `S.current`.
abstract class S {
  const S();

  /// Idiomas suportados (código → nome no próprio idioma).
  static const Map<String, String> nativeNames = {
    'pt': 'Português',
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
  };

  static S forCode(String code) => switch (code) {
        'pt' => const SPt(),
        'fr' => const SFr(),
        'es' => const SEs(),
        _ => const SEn(),
      };

  /// Idioma em uso (atualizado pelo LocaleController).
  static S current = const SPt();

  static S of(BuildContext context) =>
      Localizations.of<S>(context, S) ?? current;

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// Código enviado à API (nomes de paragens, instruções).
  String get code;

  // ── Geral ──
  String get close;
  String get cancel;
  String get save;
  String get apply;
  String get now;
  String get share;
  String get remove;
  String get rename;
  String get clear;
  String get origin;
  String get destination;
  String get stop;
  String stopsCount(int n);
  String line(String code);
  String get walk;
  String get favorites;
  String get none;

  // ── Opções ──
  String get options;
  String get schedule;
  String get departAt;
  String get arriveBy;
  String get transport;
  String get walkRadius;
  String get theme;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get language;
  String get languageSystem;
  String get priority;
  String get optFastest;
  String get optFewerTransfers;
  String get optLeastWalking;
  String get optGreenways;
  String get modeTransit;
  String get modeBus;
  String get modeSubway;
  String get modeRail;
  String get modeFerry;
  String favoritesManage(int n);
  String get pickAtLeastOne;

  // ── Ecrã principal ──
  String get departure;
  String get arrival;
  String nowAt(String time);
  String get backToNow;
  String get backToRoutes;
  String get noRoutesRetry;
  String get searchHint;
  String get reminderStarted;
  String get reminderStopped;
  String get reminderDenied;
  String get reminderUnavailable;
  String get stopReminder;
  String get remindMe;
  String countdown(int minutes);

  // ── Partilha ──
  String get cantOpenMaps;
  String get shareOptDest;
  String get shareOptDestDesc;
  String get shareOptFull;
  String get shareOptFullDesc;
  String shareSubjectArrival(String dest);
  String shareSubjectRoute(String from, String to);
  String shareFailed(Object e);
  String get shareToday;
  String get shareTomorrow;
  String shareOnDate(String ddmm);
  String onMyWayTo(String dest);
  String expectedArrival(String day, String time);
  String transitRoute(String day);
  String get departureLabel;
  String get arrivalLabel;
  String get noTransfers;
  String transfers(int n);
  String get routeSteps;
  String toPlace(String name);
  String direction(String headsign);
  String get viewOnMap;

  // ── Arranque ──

  // ── Lembrete / notificações ──
  String get ongoingChannel;
  String get ongoingChannelDesc;
  String get alarmChannel;
  String get alarmChannelDesc;
  String get alarmBefore;
  String get alarmTitle;
  String get alarmTitleLess;
  String departsAt(String time, String? stop);

  // ── Data e hora ──
  String get date;
  String get time;
  String get today;
  String get tomorrow;
  List<String> get weekdays;
  List<String> get months;

  // ── Favoritos / pesquisa ──
  String get noFavoritesLong;
  String get noFavoritesShort;
  String get dragToReorder;
  String get addFavorite;
  String get savePoint;
  String version(String version);
  String get removeFavorite;
  String get useMyLocation;
  String get myLocation;
  String mapPoint(String coords);
  String get swapEnds;

  // ── Mapa / rotas ──
  String get fitRoute;
  String get panelHeight;
  String get demoBadge;
  String fareZones(String codes);
  String get fareDayPass;
  String fareMonthly(int n);
  String get fareTitle;
  String get walkNavToStop;
  String get walkNavToDest;
  String get realtime;
  String get departureLower;

  // ── Erros ──
  String get locationOff;
  String get locationDenied;
  String get locationFailed;
  String get emptyWalkOnly;
  String get emptyTransit;
  String get errNetwork;
  String get errTimeout;
  String errServer(int? status);
  String get errParse;

  // ── Atualizações ──
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<S> load(Locale locale) {
    final s = S.forCode(locale.languageCode);
    S.current = s;
    return SynchronousFuture(s);
  }

  @override
  bool shouldReload(_SDelegate old) => false;
}

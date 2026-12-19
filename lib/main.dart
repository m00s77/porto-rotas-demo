import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'config/theme_controller.dart';
import 'core/local_store.dart';
import 'data/demo_trip_repository.dart';
import 'data/trip_repository.dart';
import 'l10n/locale_controller.dart';
import 'l10n/strings.dart';
import 'screens/splash_screen.dart';
import 'services/clock_service.dart';
import 'services/favorites_service.dart';
import 'services/preferences_store.dart';
import 'services/ios_reminder_notifier.dart';
import 'services/reminder_notifier.dart';
import 'viewmodels/reminder_controller.dart';
import 'viewmodels/planner_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Na versão final não escrever nada no registo do sistema (logcat).
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
  // Definições do utilizador (opções, favoritos, tema): lidas antes do 1.º ecrã.
  final store = await SharedPrefsStore.create();
  // iPhone: o alarme fica agendado no sistema mesmo com a app fechada; tratar já
  // o botão "Desligar lembrete" que a possa ter aberto.
  ReminderNotifier? reminders;
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    final ios = IosReminderNotifier();
    await ios.handleLaunch();
    reminders = ios;
  }
  // Demonstração: locais e rotas fictícios gerados na app (sem rede nem API).
  runApp(PortoRotasApp(
      store: store, repository: DemoTripRepository(), reminders: reminders));
}

/// Raiz da app: monta as dependências (injeção via Provider) e o tema.
class PortoRotasApp extends StatelessWidget {
  final LocalStore store;
  final TripRepository repository;
  final ReminderNotifier? reminders;

  const PortoRotasApp(
      {super.key,
      required this.store,
      required this.repository,
      this.reminders});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TripRepository>.value(value: repository),
        ChangeNotifierProvider(create: (_) => ThemeController(store)),
        ChangeNotifierProvider(create: (_) => LocaleController(store)),
        ChangeNotifierProvider(create: (_) => FavoritesService(store)),
        ChangeNotifierProvider(create: (_) => ClockService()),
        ChangeNotifierProvider(
          create: (c) => ReminderController(
              repository: repository,
              notifier: reminders ?? LocalReminderNotifier(),
              clock: c.read<ClockService>()),
        ),
        ChangeNotifierProvider(
          create: (_) => PlannerViewModel(
              repository: repository, prefsStore: PreferencesStore(store)),
        ),
      ],
      child: Builder(
        builder: (context) {
          final mode =
              context.select<ThemeController, ThemeMode>((t) => t.mode);
          final locale =
              context.select<LocaleController, Locale>((l) => l.locale);
          return MaterialApp(
            title: 'Porto Rotas Demo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: mode,
            // Idioma escolhido nas Opções (ou o do sistema, se suportado).
            locale: locale,
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

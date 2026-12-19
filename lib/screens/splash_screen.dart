import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'planner_screen.dart';

/// Arranque: fundo preto com o logo (continua o splash nativo) e um
/// loading animado por baixo, enquanto se pede a permissão de localização.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Mesmo tamanho visível do logo no splash do Android 12+ (288dp × 0,6).
  static const double logoSize = 173;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Tempo mínimo para o logo não "piscar" (a demo não depende da rede).
    await Future.wait([
      _askLocationPermission(),
      Future<void>.delayed(const Duration(milliseconds: 700)),
    ]);
    if (mounted) {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const PlannerScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ));
    }
  }

  Future<void> _askLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    // No iOS não se abre as Definições sozinho: a app funciona sem localização.
    if (permission == LocationPermission.deniedForever &&
        defaultTargetPlatform == TargetPlatform.android) {
      await Geolocator.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Logo exatamente ao centro, como no splash nativo (sem "salto").
            Center(
              child: Image.asset(
                'assets/branding/logo_mark.png',
                width: logoSize,
                height: logoSize,
                // Descodificar ao tamanho mostrado (o PNG tem 768 px): arranque mais leve.
                cacheWidth:
                    (logoSize * MediaQuery.devicePixelRatioOf(context)).round(),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.42),
              child: const _LoadingDots(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quatro pontos com as cores do logo, a saltar em onda.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFFF97316),
    Color(0xFFFACC15),
    Color(0xFF14B8A6),
    Color(0xFF3B82F6)
  ];
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(_colors.length, (i) {
            // Cada ponto desfasado; sobe e cresce no seu momento da onda.
            final t = (_c.value - i * 0.15) % 1.0;
            final wave = t < 0.5 ? math.sin(t * 2 * math.pi) : 0.0;
            return Transform.translate(
              offset: Offset(0, -10 * wave),
              child: Container(
                width: 11 + 3 * wave,
                height: 11 + 3 * wave,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration:
                    BoxDecoration(color: _colors[i], shape: BoxShape.circle),
              ),
            );
          }),
        ),
      ),
    );
  }
}

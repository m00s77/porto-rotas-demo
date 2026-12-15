import 'package:material_ui/material_ui.dart';

/// Bandeira desenhada pela app (os emojis de bandeiras não aparecem em todos
/// os sistemas — no Windows, por exemplo, surgem como "PT", "GB"…).
class FlagIcon extends StatelessWidget {
  /// Código do idioma: pt, en, fr ou es.
  final String code;
  final double width;

  const FlagIcon(this.code, {super.key, this.width = 26});

  @override
  Widget build(BuildContext context) {
    final h = width * 2 / 3;
    return Container(
      width: width,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.black26, width: 0.6),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.5),
        child: CustomPaint(painter: _FlagPainter(code)),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final String code;
  const _FlagPainter(this.code);

  @override
  void paint(Canvas canvas, Size s) {
    switch (code) {
      case 'pt':
        _pt(canvas, s);
      case 'fr':
        _fr(canvas, s);
      case 'es':
        _es(canvas, s);
      default:
        _gb(canvas, s);
    }
  }

  static Paint _p(int c) => Paint()..color = Color(c);

  void _pt(Canvas c, Size s) {
    final split = s.width * 0.4;
    c.drawRect(Rect.fromLTWH(0, 0, split, s.height), _p(0xFF006600));
    c.drawRect(
        Rect.fromLTWH(split, 0, s.width - split, s.height), _p(0xFFFF0000));
    final center = Offset(split, s.height / 2);
    final r = s.height * 0.3;
    // Esfera armilar (simplificada).
    c.drawCircle(
        center,
        r,
        _p(0xFFFFE000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.height * 0.09);
    // Escudo: vermelho com interior branco.
    final shield = RRect.fromRectAndCorners(
      Rect.fromCenter(center: center, width: r * 1.15, height: r * 1.3),
      bottomLeft: Radius.circular(r * 0.55),
      bottomRight: Radius.circular(r * 0.55),
    );
    c.drawRRect(shield, _p(0xFFFF0000));
    c.drawRRect(shield.deflate(r * 0.18), _p(0xFFFFFFFF));
    c.drawCircle(center, r * 0.14, _p(0xFF003399));
  }

  void _fr(Canvas c, Size s) {
    final w = s.width / 3;
    c.drawRect(Rect.fromLTWH(0, 0, w, s.height), _p(0xFF0055A4));
    c.drawRect(Rect.fromLTWH(w, 0, w, s.height), _p(0xFFFFFFFF));
    c.drawRect(Rect.fromLTWH(2 * w, 0, w + 1, s.height), _p(0xFFEF4135));
  }

  void _es(Canvas c, Size s) {
    final q = s.height / 4;
    c.drawRect(Offset.zero & s, _p(0xFFAA151B));
    c.drawRect(Rect.fromLTWH(0, q, s.width, 2 * q), _p(0xFFF1BF00));
  }

  void _gb(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(Offset.zero & s, _p(0xFF012169));
    void cross(double thick, int color) {
      final paint = _p(color)
        ..strokeWidth = thick
        ..strokeCap = StrokeCap.square;
      c.drawLine(Offset.zero, Offset(w, h), paint);
      c.drawLine(Offset(w, 0), Offset(0, h), paint);
    }

    cross(h * 0.22, 0xFFFFFFFF);
    cross(h * 0.08, 0xFFC8102E);
    c.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h / 3),
        _p(0xFFFFFFFF));
    c.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: h / 3, height: h),
        _p(0xFFFFFFFF));
    c.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h / 5),
        _p(0xFFC8102E));
    c.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: h / 5, height: h),
        _p(0xFFC8102E));
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.code != code;
}

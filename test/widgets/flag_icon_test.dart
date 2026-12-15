import 'dart:io';
import 'dart:ui' as ui;
import 'package:porto_rotas_demo/widgets/flag_icon.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('desenha as 4 bandeiras', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final c in ['pt', 'en', 'fr', 'es']) ...[
                FlagIcon(c, width: 120),
                const SizedBox(width: 8),
              ],
            ]),
          ),
        ),
      ),
    ));
    expect(find.byType(FlagIcon), findsNWidgets(4));
    final out = Platform.environment['FLAG_PNG'];
    if (out == null) return;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await boundary.toImage();
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}

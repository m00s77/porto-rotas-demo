import 'package:material_ui/material_ui.dart';
import '../l10n/strings.dart';

/// Botão de inverter origem/destino: círculo com o gradiente das duas cores
/// (azul → vermelho) e animação de meia volta a cada toque.
class SwapButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Color top;
  final Color bottom;
  const SwapButton(
      {super.key,
      required this.onPressed,
      required this.top,
      required this.bottom});

  @override
  State<SwapButton> createState() => SwapButtonState();
}

class SwapButtonState extends State<SwapButton> {
  double _turns = 0;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: S.of(context).swapEnds,
      child: Material(
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: Colors.black45,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [widget.top, widget.bottom],
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              setState(() => _turns += 0.5);
              widget.onPressed();
            },
            child: AnimatedRotation(
              turns: _turns,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.swap_vert, color: Colors.white, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}

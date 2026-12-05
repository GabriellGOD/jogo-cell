import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Mãozinha das primeiras partidas. Os testes desligam
/// (test/flutter_test_config.dart), porque ela anima sem parar.
bool tutorialHintsEnabled = true;

/// Uma mão animada que mostra o gesto: toca em cada ponto de [points] ou,
/// com [drag], arrasta passando por eles. Não recebe toques (fica por cima
/// do tabuleiro sem atrapalhar). Use dentro de um `Stack` do tamanho do
/// tabuleiro; os pontos são coordenadas locais dele.
class HintHand extends StatefulWidget {
  const HintHand({super.key, required this.points, this.drag = false, this.size = 56});

  final List<Offset> points;
  final bool drag;
  final double size;

  /// Atalho: a mão por cima de [child], que tem o tamanho do tabuleiro.
  static Widget over(Widget child, List<Offset>? points, {bool drag = false, double size = 56}) {
    if (points == null || points.isEmpty || !tutorialHintsEnabled) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: HintHand(
              key: ValueKey(Object.hashAll([...points, drag])),
              points: points,
              drag: drag,
              size: size,
            ),
          ),
        ),
      ],
    );
  }

  @override
  State<HintHand> createState() => _HintHandState();
}

class _HintHandState extends State<HintHand> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: widget.drag
          ? 1400 + 250 * widget.points.length
          : 1300 * max(1, widget.points.length),
    ),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Ponto ao longo da linha [pts] em [t] (0..1), por comprimento.
  static Offset _along(List<Offset> pts, double t) {
    if (pts.length == 1) return pts.first;
    var total = 0.0;
    for (var i = 1; i < pts.length; i++) {
      total += (pts[i] - pts[i - 1]).distance;
    }
    var want = total * t;
    for (var i = 1; i < pts.length; i++) {
      final d = (pts[i] - pts[i - 1]).distance;
      if (want <= d || i == pts.length - 1) {
        return Offset.lerp(pts[i - 1], pts[i], d == 0 ? 1 : (want / d).clamp(0.0, 1.0))!;
      }
      want -= d;
    }
    return pts.last;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pts = widget.points;
    final s = widget.size;
    if (!tutorialHintsEnabled) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        Offset at;
        double press; // 0 = mão no alto, 1 = encostando
        double ripple; // 0..1, onda do toque
        double opacity = 1;
        if (widget.drag) {
          // Encosta, arrasta pelo caminho, solta e some.
          if (t < 0.15) {
            at = pts.first;
            press = t / 0.15;
            ripple = 0;
          } else if (t < 0.8) {
            at = _along(pts, Curves.easeInOut.transform((t - 0.15) / 0.65));
            press = 1;
            ripple = 0;
          } else {
            at = pts.last;
            press = 1 - (t - 0.8) / 0.2;
            ripple = 0;
            opacity = press;
          }
        } else {
          // Um toque em cada ponto, um depois do outro.
          final k = min(pts.length - 1, (t * pts.length).floor());
          final u = t * pts.length - k;
          at = pts[k];
          press = u < 0.35 ? u / 0.35 : (u < 0.55 ? 1 : 1 - (u - 0.55) / 0.45);
          ripple = u < 0.35 ? 0 : ((u - 0.35) / 0.5).clamp(0.0, 1.0);
          opacity = u > 0.85 ? (1 - u) / 0.15 : 1;
        }
        final lift = lerpDouble(s * 0.35, 0, press)!;
        final scale = lerpDouble(1.15, 1, press)!;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (ripple > 0)
              Positioned(
                left: at.dx - s * 0.5 * ripple,
                top: at.dy - s * 0.5 * ripple,
                child: Container(
                  width: s * ripple,
                  height: s * ripple,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: (1 - ripple) * 0.9),
                      width: 3,
                    ),
                  ),
                ),
              ),
            Positioned(
              // A ponta do dedo do ícone fica perto de (0,42; 0,1) da caixa.
              left: at.dx - s * 0.42,
              top: at.dy - s * 0.08 + lift,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale,
                  alignment: const Alignment(-0.16, -0.84),
                  child: Stack(
                    children: [
                      // Contorno branco para aparecer em qualquer fundo.
                      for (final o in const [
                        Offset(-2, 0),
                        Offset(2, 0),
                        Offset(0, -2),
                        Offset(0, 2),
                      ])
                        Transform.translate(
                          offset: o,
                          child: Icon(Icons.touch_app, size: s, color: Colors.white),
                        ),
                      Icon(Icons.touch_app, size: s, color: scheme.primary),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

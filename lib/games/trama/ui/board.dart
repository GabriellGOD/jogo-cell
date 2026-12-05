import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';

import '../logic/game.dart';

/// Cores das trilhas: Okabe–Ito + 4 extras. Cada cor também tem um símbolo
/// dentro da ponta, para quem não distingue cores.
const tramaColors = <Color>[
  Color(0xFF0072B2), Color(0xFFE69F00), Color(0xFF009E73), Color(0xFFCC79A7),
  Color(0xFF56B4E9), Color(0xFFD55E00), Color(0xFFF0E442), Color(0xFF7B3FA0),
  Color(0xFF00838F), Color(0xFF8D6E63), Color(0xFF9E9D24), Color(0xFF6E6E6E),
  Color(0xFFC62828), Color(0xFF283593), Color(0xFF2E7D32), Color(0xFFAD1457),
];

Color tramaColor(int i) => tramaColors[i % tramaColors.length];

/// Avisa o tabuleiro para redesenhar só quando algo muda.
class TramaController extends ChangeNotifier {
  TramaController(this.game);

  TramaGame game;
  GameFeedback feedback = GameFeedback.none;

  void replace(TramaGame g) {
    game = g;
    notifyListeners();
  }

  void begin(int cell) {
    if (game.beginStroke(cell)) notifyListeners();
  }

  /// Leva a cabeça do caminho até [target], passo a passo, para que um
  /// arrasto rápido não pule casas.
  void reach(int target) {
    final color = game.activeColor;
    if (color == null) return;
    final p = game.puzzle;
    var changed = false;
    if (game.path(color).contains(target)) {
      game.dragTo(target);
      notifyListeners();
      return;
    }
    final wasConnected = game.isConnected(color);
    for (var guard = 0; guard < p.width + p.height; guard++) {
      final path = game.path(color);
      if (path.isEmpty) break;
      final head = path.last;
      if (head == target) break;
      final dx = p.x(target) - p.x(head), dy = p.y(target) - p.y(head);
      final next = dx.abs() >= dy.abs()
          ? head + dx.sign
          : head + dy.sign * p.width;
      game.dragTo(next);
      if (game.path(color).last != next) break; // bloqueado
      changed = true;
    }
    if (changed) {
      // A última ligação fica com o som de vitória da tela da partida.
      if (!wasConnected && game.isConnected(color) && !game.isSolved) {
        feedback(Sfx.link);
      }
      notifyListeners();
    }
  }

  void end() {
    game.endStroke();
    notifyListeners();
  }

  void undo() {
    game.undo();
    notifyListeners();
  }
}

class TramaBoard extends StatelessWidget {
  const TramaBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final TramaController controller;
  final bool enabled;

  /// Caminho que a mãozinha mostra arrastando (primeiras fases).
  final List<int>? hint;

  @override
  Widget build(BuildContext context) {
    final p = controller.game.puzzle;
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: p.width / p.height,
      child: LayoutBuilder(builder: (context, box) {
        final cell = box.maxWidth / p.width;
        int? cellAt(Offset o) {
          final x = (o.dx / cell).floor(), y = (o.dy / cell).floor();
          if (x < 0 || y < 0 || x >= p.width || y >= p.height) return null;
          return y * p.width + x;
        }

        return HintHand.over(GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: enabled
              ? (d) {
                  final c = cellAt(d.localPosition);
                  if (c != null) controller.begin(c);
                }
              : null,
          onPanUpdate: enabled
              ? (d) {
                  final c = cellAt(d.localPosition);
                  if (c != null) controller.reach(c);
                }
              : null,
          onPanEnd: enabled ? (_) => controller.end() : null,
          onPanCancel: enabled ? controller.end : null,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(box.maxWidth, box.maxWidth * p.height / p.width),
              painter: _BoardPainter(controller, scheme.surfaceContainerHigh,
                  scheme.outlineVariant),
            ),
          ),
        ), hint == null
            ? null
            : [
                for (final c in hint!)
                  Offset((c % p.width + 0.5) * cell, (c ~/ p.width + 0.5) * cell),
              ],
            drag: true,
            size: max(40, min(64, cell * 1.1)));
      }),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.c, this.cellColor, this.gridColor) : super(repaint: c);

  final TramaController c;
  final Color cellColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final s = size.width / p.width;
    Offset center(int cell) => Offset((p.x(cell) + 0.5) * s, (p.y(cell) + 0.5) * s);

    // Casas.
    final base = Paint()..color = cellColor;
    final tint = Paint();
    for (var i = 0; i < p.cellCount; i++) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(p.x(i) * s + 1, p.y(i) * s + 1, s - 2, s - 2),
        Radius.circular(s * 0.18),
      );
      final o = g.owner(i);
      canvas.drawRRect(r, base);
      if (o >= 0) {
        tint.color = tramaColor(o).withValues(alpha: g.isConnected(o) ? 0.28 : 0.14);
        canvas.drawRRect(r, tint);
      }
    }

    // Trilhas.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var color = 0; color < p.colorCount; color++) {
      final path = g.path(color);
      if (path.length < 2) continue;
      final pth = Path()..moveTo(center(path.first).dx, center(path.first).dy);
      for (final cell in path.skip(1)) {
        pth.lineTo(center(cell).dx, center(cell).dy);
      }
      line.color = tramaColor(color);
      canvas.drawPath(pth, line);
    }

    // Pontas, com símbolo para daltônicos.
    final dot = Paint();
    final mark = Paint()..color = const Color(0xFFFFFFFF);
    for (var color = 0; color < p.colorCount; color++) {
      dot.color = tramaColor(color);
      for (final cell in [p.pairs[color].a, p.pairs[color].b]) {
        final o = center(cell);
        canvas.drawCircle(o, s * 0.36, dot);
        _glyph(canvas, o, s * 0.12, color % 6, mark);
      }
    }
  }

  void _glyph(Canvas canvas, Offset o, double r, int kind, Paint paint) {
    switch (kind) {
      case 0:
        canvas.drawCircle(o, r, paint);
      case 1:
        canvas.drawRect(Rect.fromCircle(center: o, radius: r * 0.9), paint);
      case 2:
        canvas.drawPath(
            Path()
              ..moveTo(o.dx, o.dy - r * 1.1)
              ..lineTo(o.dx + r, o.dy + r * 0.8)
              ..lineTo(o.dx - r, o.dy + r * 0.8)
              ..close(),
            paint);
      case 3:
        canvas.drawPath(
            Path()
              ..moveTo(o.dx, o.dy - r * 1.2)
              ..lineTo(o.dx + r * 1.2, o.dy)
              ..lineTo(o.dx, o.dy + r * 1.2)
              ..lineTo(o.dx - r * 1.2, o.dy)
              ..close(),
            paint);
      case 4:
        canvas.drawCircle(o, r, paint..style = PaintingStyle.stroke..strokeWidth = r * 0.5);
        paint.style = PaintingStyle.fill;
      default:
        final bar = Paint()
          ..color = paint.color
          ..strokeWidth = r * 0.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(o.translate(-r, -r), o.translate(r, r), bar);
        canvas.drawLine(o.translate(-r, r), o.translate(r, -r), bar);
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.c != c || old.cellColor != cellColor || old.gridColor != gridColor;
}

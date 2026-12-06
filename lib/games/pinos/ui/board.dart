import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/pinos.dart';

const pinosColor = Color(0xFF009E73);

/// Cores dos pinos (Okabe–Ito) e um símbolo por cor, para quem não
/// distingue cores.
const pinosPinColors = <Color>[
  Color(0xFF0072B2),
  Color(0xFFE69F00),
  Color(0xFF009E73),
  Color(0xFFCC79A7),
  Color(0xFF56B4E9),
  Color(0xFFD55E00),
  Color(0xFFF0E442),
];

class PinosController extends ChangeNotifier {
  PinosController(this.game, {this.feedback = GameFeedback.none});

  final PinosGame game;
  final GameFeedback feedback;

  /// Muda a cada jogada, para a animação.
  int serial = 0;
  PinosTap lastResult = PinosTap.none;
  int? blockedCell;

  void tap(int cell) {
    final r = game.tap(cell);
    if (r == PinosTap.none) return;
    lastResult = r;
    blockedCell = r == PinosTap.blocked ? cell : null;
    serial++;
    if (r == PinosTap.blocked) {
      feedback(Sfx.error);
    } else if (!game.isSolved && !game.isFailed) {
      // A tela da partida toca vitória e derrota.
      feedback(
        game.lastCleared.isNotEmpty
            ? Sfx.link
            : game.lastFallen != null
            ? Sfx.exit
            : Sfx.tap,
      );
    }
    notifyListeners();
  }

  void undo() {
    game.undo();
    lastResult = PinosTap.none;
    blockedCell = null;
    notifyListeners();
  }
}

class PinosBoard extends StatefulWidget {
  const PinosBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final PinosController controller;
  final bool enabled;

  /// Casa do pino que a mãozinha mostra (primeiras fases).
  final int? hint;

  @override
  State<PinosBoard> createState() => _PinosBoardState();
}

class _PinosBoardState extends State<PinosBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _anim.dispose();
    super.dispose();
  }

  void _onChange() {
    if (widget.controller.serial != _seen) {
      _seen = widget.controller.serial;
      _anim.forward(from: 0);
    } else {
      _anim.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.game.puzzle;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final maxH = box.maxHeight.isFinite ? box.maxHeight : box.maxWidth * 1.6;
        // A bandeja ocupa uma fileira abaixo do tabuleiro.
        final s = min(box.maxWidth / p.width, (maxH - 64) / p.height);
        final boardW = s * p.width, boardH = s * p.height;
        final trayH = min(s * 0.75, 44.0);
        final h = widget.hint;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HintHand.over(
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: widget.enabled
                    ? (d) {
                        final x = (d.localPosition.dx / s).floor();
                        final y = (d.localPosition.dy / s).floor();
                        if (x >= 0 && y >= 0 && x < p.width && y < p.height) {
                          c.tap(y * p.width + x);
                        }
                      }
                    : null,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(boardW, boardH),
                    painter: _BoardPainter(c, _anim, scheme),
                  ),
                ),
              ),
              h == null ? null : [Offset((h % p.width + 0.5) * s, (h ~/ p.width + 0.5) * s)],
              size: max(40, min(64, s * 1.1)),
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              child: CustomPaint(
                size: Size(min(box.maxWidth, trayH * p.traySize * 1.1 + 16), trayH),
                painter: _TrayPainter(c, _anim, scheme),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Desenha o parafuso [color] com o símbolo da cor.
void _pin(Canvas canvas, Offset o, double r, int color, double opacity, Color ink) {
  final col = pinosPinColors[color % pinosPinColors.length];
  canvas.drawCircle(
    o + Offset(0, r * 0.12),
    r,
    Paint()..color = const Color(0x33000000).withValues(alpha: 0.2 * opacity),
  );
  canvas.drawCircle(o, r, Paint()..color = col.withValues(alpha: opacity));
  // Cabeça de parafuso: aro claro e brilho no alto.
  canvas.drawCircle(
    o,
    r * 0.8,
    Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.12,
  );
  final m = Paint()
    ..color = ink.withValues(alpha: 0.9 * opacity)
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.18
    ..strokeCap = StrokeCap.round;
  final k = r * 0.42;
  switch (color % 7) {
    case 0:
      canvas.drawCircle(o, r * 0.16, m..style = PaintingStyle.fill);
    case 1:
      canvas.drawLine(o - Offset(k, 0), o + Offset(k, 0), m);
    case 2:
      canvas.drawLine(o - Offset(k, 0), o + Offset(k, 0), m);
      canvas.drawLine(o - Offset(0, k), o + Offset(0, k), m);
    case 3:
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - k)
          ..lineTo(o.dx + k, o.dy + k * 0.8)
          ..lineTo(o.dx - k, o.dy + k * 0.8)
          ..close(),
        m,
      );
    case 4:
      canvas.drawRect(Rect.fromCenter(center: o, width: k * 1.5, height: k * 1.5), m);
    case 5:
      canvas.drawCircle(o, k * 0.8, m);
    case 6:
      canvas.drawLine(o - Offset(k, k) * 0.8, o + Offset(k, k) * 0.8, m);
      canvas.drawLine(o + Offset(-k, k) * 0.8, o + Offset(k, -k) * 0.8, m);
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.c, this.anim, this.scheme) : super(repaint: Listenable.merge([c, anim]));

  final PinosController c;
  final Animation<double> anim;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final s = size.width / p.width;
    final t = Curves.easeIn.transform(anim.value);
    Offset center(int cell) => Offset((cell % p.width + 0.5) * s, (cell ~/ p.width + 0.5) * s);

    // Furos do tabuleiro.
    final hole = Paint()..color = scheme.onSurface.withValues(alpha: 0.08);
    for (var i = 0; i < p.cellCount; i++) {
      canvas.drawCircle(center(i), s * 0.1, hole);
    }

    final maxLayer = p.planks.isEmpty ? 1 : p.planks.map((e) => e.layer).reduce(max) + 1;
    final animating = anim.isAnimating;
    for (var k = 0; k < p.planks.length; k++) {
      final plank = p.planks[k];
      final falling = animating && g.lastFallen == k;
      if (!g.plankUp(k) && !falling) continue;
      final shade = Color.lerp(
        scheme.surfaceContainerHighest,
        scheme.outline,
        0.15 + 0.45 * plank.layer / maxLayer,
      )!;
      final opacity = falling ? 1 - t : 0.93;
      canvas.save();
      if (falling) {
        final pivot = center(plank.cells.first);
        canvas.translate(pivot.dx, pivot.dy + t * s * 1.2);
        canvas.rotate(t * 0.5);
        canvas.translate(-pivot.dx, -pivot.dy);
      }
      final a = center(plank.cells.first), b = center(plank.cells.last);
      final rect = Rect.fromPoints(a, b).inflate(s * 0.34);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.3)),
        Paint()..color = shade.withValues(alpha: opacity),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.3)),
        Paint()
          ..color = scheme.onSurface.withValues(alpha: 0.12 * opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      canvas.restore();
      // Pinos desta prancha.
      for (var i = 0; i < p.pins.length; i++) {
        final pin = p.pins[i];
        if (pin.plank != k || !g.pinIn(i)) continue;
        var o = center(pin.cell);
        if (animating && c.blockedCell == pin.cell && c.lastResult == PinosTap.blocked) {
          o += Offset(sin(anim.value * pi * 4) * s * 0.05, 0);
        }
        _pin(canvas, o, s * 0.24, pin.color, 1, scheme.surface);
      }
    }

    // Pino saindo: sobe e some.
    final last = g.lastPin;
    if (animating && last != null && c.lastResult == PinosTap.removed) {
      final pin = p.pins[last];
      _pin(
        canvas,
        center(pin.cell) - Offset(0, t * s * 0.5),
        s * 0.24 * (1 + 0.3 * t),
        pin.color,
        1 - t,
        scheme.surface,
      );
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) => old.c != c || old.scheme != scheme;
}

class _TrayPainter extends CustomPainter {
  _TrayPainter(this.c, this.anim, this.scheme) : super(repaint: Listenable.merge([c, anim]));

  final PinosController c;
  final Animation<double> anim;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final n = g.puzzle.traySize;
    final slot = min(size.height, (size.width - 16) / n);
    final left = (size.width - slot * n) / 2;
    final full = g.tray.length >= n - 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left - 8, 0, slot * n + 16, size.height),
        Radius.circular(size.height / 2),
      ),
      Paint()..color = full ? scheme.errorContainer : scheme.surfaceContainerHigh,
    );
    final tray = g.tray;
    for (var i = 0; i < n; i++) {
      final o = Offset(left + slot * (i + 0.5), size.height / 2);
      canvas.drawCircle(o, slot * 0.12, Paint()..color = scheme.onSurface.withValues(alpha: 0.1));
      if (i < tray.length) {
        _pin(canvas, o, slot * 0.32, g.puzzle.pins[tray[i]].color, 1, scheme.surface);
      }
    }
    // Trinca que acabou de sumir.
    if (anim.isAnimating && g.lastCleared.isNotEmpty) {
      final t = anim.value;
      for (var k = 0; k < g.lastCleared.length; k++) {
        final o = Offset(left + slot * (tray.length + k + 0.5), size.height / 2);
        _pin(
          canvas,
          o,
          slot * 0.32 * (1 + t * 0.5),
          g.puzzle.pins[g.lastCleared[k]].color,
          1 - t,
          scheme.surface,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TrayPainter old) => old.c != c || old.scheme != scheme;
}

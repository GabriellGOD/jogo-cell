import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/soma.dart';

const somaColor = Color(0xFFD55E00);
const _okColor = Color(0xFF009E73);

/// Marca das casas reveladas por dica (azul: não confunde com o laranja de
/// pintada nem com o vermelho de total estourado).
const somaRevealColor = Color(0xFF0072B2);

class SomaController extends ChangeNotifier {
  SomaController(this.game, {this.feedback = GameFeedback.none});

  final SomaGame game;
  final GameFeedback feedback;
  int serial = 0;
  int? lastCell;

  /// Revela uma casa (dica): fica travada e marcada.
  void reveal(int i) {
    final before = game.linesOk;
    if (!game.reveal(i)) return;
    lastCell = i;
    serial++;
    if (!game.isSolved) feedback(game.linesOk > before ? Sfx.link : Sfx.tap);
    notifyListeners();
  }

  void tap(int i) {
    if (game.revealed.containsKey(i)) {
      feedback(Sfx.error);
      return;
    }
    final before = game.linesOk;
    game.toggle(i);
    lastCell = i;
    serial++;
    if (!game.isSolved) feedback(game.linesOk > before ? Sfx.link : Sfx.tap);
    notifyListeners();
  }

  void undo() {
    game.undo();
    lastCell = null;
    notifyListeners();
  }
}

class SomaBoard extends StatefulWidget {
  const SomaBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final SomaController controller;
  final bool enabled;

  /// Casa onde a mãozinha mostra um toque (primeiras fases).
  final int? hint;

  @override
  State<SomaBoard> createState() => _SomaBoardState();
}

class _SomaBoardState extends State<SomaBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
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
    final n = c.game.puzzle.size;
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final maxH = box.maxHeight.isFinite ? box.maxHeight : box.maxWidth;
        // Uma fileira e uma coluna a mais para os totais.
        final s = min(box.maxWidth, maxH) / (n + 1.1);
        final h = widget.hint;
        return HintHand.over(
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: widget.enabled
                ? (d) {
                    final x = (d.localPosition.dx / s).floor();
                    final y = (d.localPosition.dy / s).floor();
                    if (x >= 0 && y >= 0 && x < n && y < n) c.tap(y * n + x);
                  }
                : null,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(s * (n + 1.1), s * (n + 1.1)),
                painter: _SomaPainter(c, _anim, theme.colorScheme, s),
              ),
            ),
          ),
          h == null ? null : [Offset((h % n + 0.5) * s, (h ~/ n + 0.5) * s)],
          size: max(40, min(64, s * 1.1)),
        );
      },
    );
  }
}

class _SomaPainter extends CustomPainter {
  _SomaPainter(this.c, this.anim, this.scheme, this.s)
    : super(repaint: Listenable.merge([c, anim]));

  final SomaController c;
  final Animation<double> anim;
  final ColorScheme scheme;
  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final n = p.size;
    final pad = s * 0.05;
    final radius = Radius.circular(s * 0.18);

    for (var i = 0; i < p.cellCount; i++) {
      var rect = Rect.fromLTWH((i % n) * s + pad, (i ~/ n) * s + pad, s - 2 * pad, s - 2 * pad);
      if (anim.isAnimating && c.lastCell == i) {
        // Pequeno "aperto" no toque.
        final k = 1 - 0.08 * sin(anim.value * pi);
        rect = Rect.fromCenter(center: rect.center, width: rect.width * k, height: rect.height * k);
      }
      final on = g.filled(i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = on ? somaColor : scheme.surfaceContainerHigh,
      );
      // Só as casas reveladas por dica ganham a marca azul: contorno e um
      // pontinho no canto. Em branco revelada = "deixe vazia" (traço).
      final shown = g.revealed[i];
      if (shown != null) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(s * 0.035), radius),
          Paint()
            ..color = somaRevealColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(2, s * 0.07),
        );
        canvas.drawCircle(
          rect.topRight + Offset(-s * 0.17, s * 0.17),
          s * 0.065,
          Paint()..color = on ? const Color(0xFFFFFFFF) : somaRevealColor,
        );
        if (!shown) {
          final y = rect.center.dy + s * 0.27;
          canvas.drawLine(
            Offset(rect.center.dx - s * 0.16, y),
            Offset(rect.center.dx + s * 0.16, y),
            Paint()
              ..color = somaRevealColor
              ..strokeWidth = max(1.5, s * 0.045)
              ..strokeCap = StrokeCap.round,
          );
        }
      }
      _text(
        canvas,
        '${p.values[i]}',
        rect.center,
        s * 0.42,
        on ? const Color(0xFFFFFFFF) : scheme.onSurface,
        FontWeight.w600,
      );
    }

    // Totais: verde quando bate, vermelho quando passa.
    void target(Rect rect, int goal, int now) {
      final ok = now == goal;
      final over = now > goal;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()
          ..color = ok
              ? _okColor.withValues(alpha: 0.18)
              : over
              ? scheme.errorContainer
              : const Color(0x00000000),
      );
      _text(
        canvas,
        '$goal',
        rect.center - Offset(0, s * 0.08),
        s * 0.36,
        ok
            ? _okColor
            : over
            ? scheme.error
            : scheme.onSurfaceVariant,
        FontWeight.w700,
      );
      _text(
        canvas,
        '$now',
        rect.center + Offset(0, s * 0.24),
        s * 0.2,
        scheme.onSurfaceVariant.withValues(alpha: 0.8),
        FontWeight.w400,
      );
    }

    final edge = n * s + s * 0.1;
    for (var r = 0; r < n; r++) {
      target(
        Rect.fromLTWH(edge + pad, r * s + pad, s - 2 * pad, s - 2 * pad),
        p.rowTargets[r],
        g.rowSum(r),
      );
    }
    for (var col = 0; col < n; col++) {
      target(
        Rect.fromLTWH(col * s + pad, edge + pad, s - 2 * pad, s - 2 * pad),
        p.colTargets[col],
        g.colSum(col),
      );
    }
  }

  void _text(Canvas canvas, String t, Offset center, double size, Color color, FontWeight w) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(fontSize: size, color: color, fontWeight: w),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_SomaPainter old) => old.c != c || old.scheme != scheme || old.s != s;
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';

import '../logic/saida.dart';

const saidaColor = Color(0xFFE69F00);
const saidaRotatingColor = Color(0xFF7B3FA0);

/// Cor dos blocos que têm outro embaixo (ao sair, revelam o de baixo).
const saidaStackedColor = Color(0xFF0072B2);

/// Avisa o tabuleiro e a tela da partida quando algo muda.
class SaidaController extends ChangeNotifier {
  SaidaController(this.game, {this.feedback = GameFeedback.none});

  final SaidaGame game;
  final GameFeedback feedback;

  /// Último toque, para a animação (célula, resultado, bloco, direção e,
  /// se travou, o bloco que estava no caminho).
  ({int cell, TapResult result, SaidaBlock block, int dir, int? blocker, bool stacked})? lastTap;
  int tapSerial = 0;

  void tap(int cell) {
    final b = game.blocks.where((e) => e.key == cell).firstOrNull?.value;
    if (b == null) return;
    final dir = game.dirOf(b);
    final blocker = game.blockerOf(cell);
    final stacked = game.stackBelow(cell) > 0;
    final r = game.tap(cell);
    lastTap = (cell: cell, result: r, block: b, dir: dir, blocker: blocker, stacked: stacked);
    tapSerial++;
    if (r == TapResult.blocked) {
      feedback(Sfx.error);
    } else if (!game.isSolved) {
      feedback(Sfx.exit);
    }
    notifyListeners();
  }

  /// Item "Misturar" (setas novas, sempre com saída).
  bool mix() {
    if (!game.mix()) return false;
    lastTap = null;
    notifyListeners();
    return true;
  }

  void forgiveMistake() {
    game.forgiveMistake();
    notifyListeners();
  }

  void undo() {
    game.undo();
    lastTap = null;
    notifyListeners();
  }
}

class SaidaBoard extends StatefulWidget {
  const SaidaBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final SaidaController controller;
  final bool enabled;

  /// Casa onde a mãozinha mostra um toque (primeiras fases).
  final int? hint;

  @override
  State<SaidaBoard> createState() => _SaidaBoardState();
}

class _SaidaBoardState extends State<SaidaBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  int _seenSerial = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTap);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTap);
    _anim.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.controller.tapSerial != _seenSerial) {
      _seenSerial = widget.controller.tapSerial;
      _anim.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.game.puzzle;
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: p.width / p.height,
      child: LayoutBuilder(builder: (context, box) {
        final s = box.maxWidth / p.width;
        final h = widget.hint;
        return HintHand.over(
            GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled
              ? (d) {
                  final x = (d.localPosition.dx / s).floor();
                  final y = (d.localPosition.dy / s).floor();
                  if (x >= 0 && y >= 0 && x < p.width && y < p.height) {
                    widget.controller.tap(y * p.width + x);
                  }
                }
              : null,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(box.maxWidth, box.maxWidth * p.height / p.width),
              painter: _SaidaPainter(widget.controller, _anim, scheme.surfaceContainerHigh,
                  scheme.error),
            ),
          ),
        ),
            h == null ? null : [Offset((h % p.width + 0.5) * s, (h ~/ p.width + 0.5) * s)],
            size: max(40, min(64, s * 1.1)));
      }),
    );
  }
}

class _SaidaPainter extends CustomPainter {
  _SaidaPainter(this.c, this.anim, this.cellColor, this.errorColor)
      : super(repaint: Listenable.merge([c, anim]));

  final SaidaController c;
  final Animation<double> anim;
  final Color cellColor;
  final Color errorColor;

  static const _vec = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final s = size.width / p.width;
    final base = Paint()..color = cellColor;
    for (var i = 0; i < p.cellCount; i++) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH((i % p.width) * s + 1, (i ~/ p.width) * s + 1, s - 2, s - 2),
              Radius.circular(s * 0.18)),
          base);
    }

    final t = anim.value;
    final last = c.lastTap;
    final animating = anim.isAnimating && last != null;

    for (final e in g.blocks) {
      var offset = Offset.zero;
      final below = g.stackBelow(e.key);
      var tint = e.value.rotating
          ? saidaRotatingColor
          : below > 0
          ? saidaStackedColor
          : saidaColor;
      if (below > 0) {
        // Bloco de baixo aparecendo por trás, um pouco deslocado.
        final r = Rect.fromLTWH(
          (e.key % p.width) * s + s * 0.14,
          (e.key ~/ p.width) * s + s * 0.14,
          s * 0.84,
          s * 0.84,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(s * 0.2)),
          Paint()..color = Color.lerp(saidaStackedColor, const Color(0xFF000000), 0.35)!,
        );
      }
      if (animating && last.cell == e.key && last.result == TapResult.blocked) {
        // Tremida curta na direção do bloqueio.
        offset = _vec[last.dir] * (sin(t * pi * 3) * s * 0.08);
        tint = Color.lerp(tint, errorColor, sin(t * pi))!;
      } else if (animating && last.blocker == e.key) {
        // Pisca o bloco que está no caminho, para mostrar o motivo.
        tint = Color.lerp(tint, errorColor, sin(t * pi))!;
      }
      _block(canvas, e.key, g.dirOf(e.value), e.value.rotating, s, p.width, offset, tint, 1);
    }

    // Bloco saindo: desliza até a borda e some.
    if (animating && last.result == TapResult.exited) {
      final travel = _vec[last.dir] * (t * s * 1.6);
      _block(canvas, last.cell, last.dir, last.block.rotating, s, p.width, travel,
          last.block.rotating
              ? saidaRotatingColor
              : last.stacked
              ? saidaStackedColor
              : saidaColor,
          1 - t);
    }
  }

  void _block(Canvas canvas, int cell, int dir, bool rotating, double s, int w, Offset offset,
      Color color, double opacity) {
    final rect = Rect.fromLTWH((cell % w) * s + s * 0.08, (cell ~/ w) * s + s * 0.08,
            s * 0.84, s * 0.84)
        .shift(offset);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * 0.2)),
        Paint()..color = color.withValues(alpha: opacity));
    // Seta branca.
    final o = rect.center;
    final arrow = Path()
      ..moveTo(0, -s * 0.24)
      ..lineTo(s * 0.18, -s * 0.02)
      ..lineTo(s * 0.07, -s * 0.02)
      ..lineTo(s * 0.07, s * 0.22)
      ..lineTo(-s * 0.07, s * 0.22)
      ..lineTo(-s * 0.07, -s * 0.02)
      ..lineTo(-s * 0.18, -s * 0.02)
      ..close();
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(dir * pi / 2);
    canvas.drawPath(arrow, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: opacity));
    canvas.restore();
    if (rotating) {
      // Marca de bloco giratório: anel no canto.
      canvas.drawCircle(rect.topRight + Offset(-s * 0.14, s * 0.14), s * 0.07,
          Paint()
            ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.03);
    }
  }

  @override
  bool shouldRepaint(_SaidaPainter old) =>
      old.c != c || old.cellColor != cellColor || old.errorColor != errorColor;
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/sobe.dart';

const sobeColor = Color(0xFF00838F);

class SobeController extends ChangeNotifier {
  SobeController(this.game, {this.feedback = GameFeedback.none});

  final SobeGame game;
  final GameFeedback feedback;
  int serial = 0;

  /// Redesenha depois de um item ou reviver.
  void refresh() {
    serial++;
    notifyListeners();
  }

  void drop(int c) {
    if (game.isOver) return;
    if (!game.drop(c)) {
      feedback(Sfx.error);
      return;
    }
    serial++;
    feedback(game.lastMerges.isNotEmpty ? Sfx.link : Sfx.tap);
    notifyListeners();
  }
}

/// Texto curto do valor (1024, 2K, 16K…).
String sobeLabel(int v) => v < 10000
    ? '$v'
    : v < 10000000
    ? '${v ~/ 1000}K'
    : '${v ~/ 1000000}M';

/// Cor do bloco: tom muda a cada dobra.
Color sobeTileColor(int v, Brightness b) {
  final rank = v <= 1 ? 0 : (log(v) / ln2).round() - 1;
  final hue = (190 + rank * 37) % 360.0;
  final light = (0.78 - (rank % 6) * 0.06).clamp(0.4, 0.8);
  return HSLColor.fromAHSL(1, hue, b == Brightness.dark ? 0.5 : 0.62, light).toColor();
}

class SobeBoard extends StatefulWidget {
  const SobeBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final SobeController controller;
  final bool enabled;

  /// Coluna onde a mãozinha mostra um toque.
  final int? hint;

  @override
  State<SobeBoard> createState() => _SobeBoardState();
}

class _SobeBoardState extends State<SobeBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _anim.dispose();
    super.dispose();
  }

  void _changed() {
    if (widget.controller.serial != _seen) {
      _seen = widget.controller.serial;
      _anim.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.controller.game;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final maxH = box.maxHeight.isFinite ? box.maxHeight : box.maxWidth * 2;
        // Uma faixa embaixo para o próximo bloco.
        final s = min(box.maxWidth / g.cols, maxH / (g.rows + 1.5));
        final size = Size(s * g.cols, s * (g.rows + 1.5));
        final h = widget.hint;
        return HintHand.over(
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: widget.enabled
                ? (d) {
                    final c = (d.localPosition.dx / s).floor();
                    if (c >= 0 && c < g.cols) widget.controller.drop(c);
                  }
                : null,
            child: RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: _SobePainter(
                  widget.controller,
                  _anim,
                  s: s,
                  empty: scheme.surfaceContainerHigh,
                  lane: scheme.surfaceContainerLow,
                  full: scheme.errorContainer,
                  brightness: Theme.of(context).brightness,
                ),
              ),
            ),
          ),
          h == null
              ? null
              : [
                  Offset((h + 0.5) * s, (g.rows + 0.75) * s),
                  Offset((h + 0.5) * s, (g.columns[h].length + 0.5) * s),
                ],
          drag: true,
          size: max(40, min(64, s * 1.1)),
        );
      },
    );
  }
}

class _SobePainter extends CustomPainter {
  _SobePainter(
    this.c,
    this.anim, {
    required this.s,
    required this.empty,
    required this.lane,
    required this.full,
    required this.brightness,
  }) : super(repaint: Listenable.merge([c, anim]));

  final SobeController c;
  final Animation<double> anim;
  final double s;
  final Color empty, lane, full;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final gap = s * 0.06;
    final r = Radius.circular(s * 0.18);
    final next = g.next.first;
    // Colunas: fundo e aviso quando quase cheia.
    for (var col = 0; col < g.cols; col++) {
      final rect = Rect.fromLTWH(col * s + gap / 2, 0, s - gap, g.rows * s);
      final danger = g.columns[col].length >= g.rows - 1 && !g.accepts(col);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, r), Paint()..color = danger ? full : lane);
    }
    final t = anim.value;
    final pop = {for (final m in g.lastMerges) (m.col, m.row)};
    for (var col = 0; col < g.cols; col++) {
      final list = g.columns[col];
      for (var row = 0; row < list.length; row++) {
        var rc = Rect.fromLTWH(col * s + gap, row * s + gap / 2, s - 2 * gap, s - gap);
        final drop = g.lastDrop;
        if (t < 1 && drop != null && drop.col == col && drop.row == row && pop.isEmpty) {
          // O bloco lançado sobe da faixa de baixo até o lugar.
          final from = (g.rows + 0.25) * s;
          final y = from + (rc.top - from) * Curves.easeOut.transform(t);
          rc = Rect.fromLTWH(rc.left, y, rc.width, rc.height);
        } else if (t < 1 && pop.contains((col, row))) {
          final k = 1 + 0.16 * sin(t * pi);
          rc = Rect.fromCenter(center: rc.center, width: rc.width * k, height: rc.height * k);
        }
        _tile(canvas, rc, list[row], r);
      }
    }
    // Próximo bloco (grande) e o seguinte (pequeno), embaixo.
    final y = g.rows * s + s * 0.25;
    final mid = size.width / 2;
    _tile(canvas, Rect.fromLTWH(mid - s * 0.5, y, s, s), next, r);
    final small = s * 0.62;
    _tile(
      canvas,
      Rect.fromLTWH(mid + s * 0.75, y + (s - small) / 2, small, small),
      g.next[1],
      Radius.circular(small * 0.18),
      opacity: 0.6,
    );
  }

  void _tile(Canvas canvas, Rect rc, int v, Radius r, {double opacity = 1}) {
    final color = sobeTileColor(v, brightness).withValues(alpha: opacity);
    canvas.drawRRect(RRect.fromRectAndRadius(rc, r), Paint()..color = color);
    final text = sobeLabel(v);
    final dark = color.computeLuminance() > 0.45;
    final fs =
        rc.height *
        (text.length <= 2
            ? 0.48
            : text.length == 3
            ? 0.38
            : 0.3);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: (dark ? const Color(0xDD1B1B1F) : const Color(0xFFFFFFFF)).withValues(
            alpha: opacity,
          ),
          fontSize: fs,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rc.center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_SobePainter old) =>
      old.c != c || old.s != s || old.lane != lane || old.brightness != brightness;
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../../../core/play/item_aim.dart';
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

/// Duração de um passo da animação, em ms. O bloco lançado sobe rápido
/// (mais rápido por casa quanto mais longe), como um tiro.
int sobeStepMs(SobeStep step, int rows) => switch (step.kind) {
  SobeStepKind.fly => () {
    final m = step.motions.last;
    final dist = (m.fromRow - m.toRow).abs();
    return (60 + dist * 14).round().clamp(70, 200);
  }(),
  SobeStepKind.merge => 150,
  SobeStepKind.vanish => 200,
  SobeStepKind.mix => 320,
};

int sobeStepsMs(List<SobeStep> steps, int rows) =>
    steps.fold(0, (a, st) => a + sobeStepMs(st, rows));

/// Texto curto do valor (1024, 2K, 16K…).
String sobeLabel(int v) => v == sobeMagnet
    ? '🧲'
    : v < 10000
    ? '$v'
    : v < 10000000
    ? '${v ~/ 1000}K'
    : '${v ~/ 1000000}M';

/// Cor do bloco: tom muda a cada dobra.
Color sobeTileColor(int v, Brightness b) {
  if (v == sobeMagnet) {
    return b == Brightness.dark ? const Color(0xFFB0BEC5) : const Color(0xFFECEFF1);
  }
  // Trio usa potências de 3; as outras regras, de 2.
  final rank = v <= 1 ? 0 : (log(v) / (v % 3 == 0 ? log(3) : ln2)).round() - 1;
  final hue = (190 + rank * 37) % 360.0;
  final light = (0.78 - (rank % 6) * 0.06).clamp(0.4, 0.8);
  return HSLColor.fromAHSL(1, hue, b == Brightness.dark ? 0.5 : 0.62, light).toColor();
}

class SobeBoard extends StatefulWidget {
  const SobeBoard({super.key, required this.controller, this.enabled = true, this.hint, this.aim});

  final SobeController controller;
  final bool enabled;

  /// Mira de item: toques escolhem o bloco em vez de lançar.
  final ItemAim? aim;

  /// Coluna onde a mãozinha mostra um toque.
  final int? hint;

  @override
  State<SobeBoard> createState() => _SobeBoardState();
}

class _SobeBoardState extends State<SobeBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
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
      final steps = widget.controller.game.lastSteps;
      if (steps.isEmpty) {
        _anim.value = 1;
        return;
      }
      _anim.duration = Duration(milliseconds: sobeStepsMs(steps, widget.controller.game.rows));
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
            onTapDown: widget.aim != null
                ? (d) {
                    final c = (d.localPosition.dx / s).floor();
                    final r = (d.localPosition.dy / s).floor();
                    if (c >= 0 && c < g.cols && r >= 0 && r < g.rows) {
                      widget.aim!.pick(r * g.cols + c);
                    }
                  }
                : widget.enabled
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
                  aim: widget.aim,
                  aimColor: aimColor(scheme),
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
    required this.aimColor,
    this.aim,
  }) : super(repaint: Listenable.merge([c, anim, ?aim]));

  final SobeController c;
  final Animation<double> anim;
  final ItemAim? aim;
  final Color aimColor;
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
    Rect at(int col, double row) =>
        Rect.fromLTWH(col * s + gap, row * s + gap / 2, s - 2 * gap, s - gap);
    final steps = g.lastSteps;
    if (anim.value >= 1 || steps.isEmpty) {
      for (var col = 0; col < g.cols; col++) {
        final list = g.columns[col];
        for (var row = 0; row < list.length; row++) {
          _tile(canvas, at(col, row.toDouble()), list[row], r);
        }
      }
    } else {
      // Um passo por vez: o bloco sobe, encosta, os iguais deslizam para
      // dentro dele e ele "pulsa" com o valor novo; a cadeia segue.
      var ms = anim.value * sobeStepsMs(steps, g.rows);
      var i = 0;
      while (i < steps.length - 1 && ms > sobeStepMs(steps[i], g.rows)) {
        ms -= sobeStepMs(steps[i], g.rows);
        i++;
      }
      final step = steps[i];
      final t = (ms / sobeStepMs(step, g.rows)).clamp(0.0, 1.0);
      final move = switch (step.kind) {
        SobeStepKind.fly => Curves.easeOutCubic.transform(t),
        SobeStepKind.merge => Curves.easeInOut.transform((t / 0.6).clamp(0.0, 1.0)),
        SobeStepKind.vanish => Curves.easeOut.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0)),
        SobeStepKind.mix => Curves.easeInOutCubic.transform(t),
      };
      // Os que somem embaixo dos outros.
      for (final m in step.motions.where((m) => m.consumed)) {
        final rc = Rect.lerp(at(m.fromCol, m.fromRow), at(m.toCol, m.toRow), move)!;
        _tile(canvas, rc, m.value, r, opacity: move < 1 ? 1 : 0);
      }
      for (final m in step.motions.where((m) => !m.consumed)) {
        var rc = Rect.lerp(at(m.fromCol, m.fromRow), at(m.toCol, m.toRow), move)!;
        var v = m.value;
        if (m.vanish) {
          final k = 1 - Curves.easeIn.transform((t / 0.45).clamp(0.0, 1.0));
          if (k <= 0) continue;
          rc = Rect.fromCenter(center: rc.center, width: rc.width * k, height: rc.height * k);
        } else if (m.toValue != null && t >= 0.6) {
          v = m.toValue!;
          final k = 1 + 0.2 * sin(((t - 0.6) / 0.4) * pi);
          rc = Rect.fromCenter(center: rc.center, width: rc.width * k, height: rc.height * k);
        }
        _tile(canvas, rc, v, r);
      }
    }
    _paintAim(canvas, at, r);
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

  void _paintAim(Canvas canvas, Rect Function(int, double) at, Radius r) {
    final a = aim;
    if (a == null) return;
    final g = c.game;
    for (final cell in a.reach) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(at(cell % g.cols, (cell ~/ g.cols).toDouble()), r),
        Paint()..color = aimColor.withValues(alpha: 0.18),
      );
    }
    for (final cell in a.area) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          at(cell % g.cols, (cell ~/ g.cols).toDouble()).deflate(s * 0.03),
          r,
        ),
        Paint()
          ..color = aimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(2, s * 0.07),
      );
    }
  }

  void _tile(Canvas canvas, Rect rc, int v, Radius r, {double opacity = 1}) {
    if (opacity <= 0) return;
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
      old.c != c ||
      old.aim != aim ||
      old.s != s ||
      old.lane != lane ||
      old.brightness != brightness;
}

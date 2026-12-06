import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../../../core/play/item_aim.dart';
import '../logic/funde.dart';

const fundeColor = Color(0xFFD55E00);

class FundeController extends ChangeNotifier {
  FundeController(this.game, {this.feedback = GameFeedback.none});

  /// Redesenha depois de um item ou reviver ([animate]: com animação).
  void refresh({bool animate = false}) {
    if (animate) serial++;
    notifyListeners();
  }

  final FundeGame game;
  final GameFeedback feedback;
  int serial = 0;

  void move(FundeDir d) {
    if (game.isOver) return;
    if (!game.move(d)) {
      feedback(Sfx.error);
      return;
    }
    serial++;
    feedback(game.lastMerged.isNotEmpty ? Sfx.link : Sfx.tap);
    notifyListeners();
  }
}

/// "Nível" de uma peça na sua regra (1 → 0, 2 → 1, 4 → 2…), para a cor.
int fundeRank(FundeRule rule, int v) {
  switch (rule) {
    case FundeRule.trio:
      var r = 0;
      while (v >= 3) {
        v ~/= 3;
        r++;
      }
      return r;
    case FundeRule.fibo:
      var a = 1, b = 2, r = 0;
      while (a < v) {
        final c = a + b;
        a = b;
        b = c;
        r++;
      }
      return r;
    case FundeRule.dobro || FundeRule.muralha:
      return v <= 1 ? 0 : (log(v) / ln2).round();
  }
}

/// Cor da peça: começa clara e vai escurecendo e mudando de tom.
Color fundeTileColor(int rank, Brightness b) {
  final hue = (30 + rank * 33) % 360.0;
  final light = (0.86 - rank * 0.045).clamp(0.38, 0.86);
  final c = HSLColor.fromAHSL(1, hue, b == Brightness.dark ? 0.55 : 0.7, light).toColor();
  return c;
}

class FundeBoard extends StatefulWidget {
  const FundeBoard({super.key, required this.controller, this.enabled = true, this.hint, this.aim});

  final FundeController controller;
  final bool enabled;

  /// Mira de item: toques escolhem a casa em vez de deslizar.
  final ItemAim? aim;

  /// Direção (0 cima, 1 direita, 2 baixo, 3 esquerda) que a mãozinha mostra
  /// deslizando (primeira partida).
  final int? hint;

  @override
  State<FundeBoard> createState() => _FundeBoardState();
}

class _FundeBoardState extends State<FundeBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 210),
    value: 1,
  );
  int _seen = 0;
  Offset _drag = Offset.zero;
  bool _fired = false;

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

  void _update(Offset delta) {
    if (_fired || !widget.enabled) return;
    _drag += delta;
    if (_drag.distance < 22) return;
    _fired = true;
    final d = _drag.dx.abs() > _drag.dy.abs() ? (_drag.dx > 0 ? 1 : 3) : (_drag.dy > 0 ? 2 : 0);
    widget.controller.move(d);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) => HintHand.over(_surface(scheme), switch (widget.hint) {
          null => null,
          final d => () {
            final w = box.maxWidth;
            final c = Offset(w / 2, w / 2);
            const v = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
            return [c - v[d] * w * 0.22, c + v[d] * w * 0.22];
          }(),
        }, drag: true),
      ),
    );
  }

  Widget _surface(ColorScheme scheme) {
    final aim = widget.aim;
    return SizedBox.expand(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: aim == null
            ? null
            : (d) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null) return;
                final n = widget.controller.game.size;
                final s = box.size.width / n;
                final x = (d.localPosition.dx / s).floor(), y = (d.localPosition.dy / s).floor();
                if (x >= 0 && y >= 0 && x < n && y < n) aim.pick(y * n + x);
              },
        onPanStart: aim != null
            ? null
            : (_) {
                _drag = Offset.zero;
                _fired = false;
              },
        onPanUpdate: aim != null ? null : (d) => _update(d.delta),
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _FundePainter(
              widget.controller,
              _anim,
              aim: aim,
              aimColor: aimColor(scheme),
              background: scheme.surfaceContainerHighest,
              empty: scheme.surfaceContainerLow,
              wall: scheme.outline,
              brightness: Theme.of(context).brightness,
            ),
          ),
        ),
      ),
    );
  }
}

class _FundePainter extends CustomPainter {
  _FundePainter(
    this.c,
    this.anim, {
    required this.background,
    required this.empty,
    required this.wall,
    required this.brightness,
    required this.aimColor,
    this.aim,
  }) : super(repaint: Listenable.merge([c, anim, ?aim]));

  final FundeController c;
  final Animation<double> anim;
  final ItemAim? aim;
  final Color aimColor;
  final Color background, empty, wall;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final n = g.size;
    final gap = size.width * (n >= 10 ? 0.006 : 0.012);
    final s = (size.width - gap) / n;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.25)),
      Paint()..color = background,
    );
    Rect rect(int cell) =>
        Rect.fromLTWH(gap + (cell % n) * s, gap + (cell ~/ n) * s, s - gap, s - gap);
    final r = Radius.circular(s * 0.16);
    for (var i = 0; i < g.cellCount; i++) {
      final isWall = g.walls.contains(i);
      canvas.drawRRect(RRect.fromRectAndRadius(rect(i), r), Paint()..color = isWall ? wall : empty);
      if (isWall) {
        final p = Paint()
          ..color = empty.withValues(alpha: 0.5)
          ..strokeWidth = max(1, s * 0.04);
        final rc = rect(i).deflate(s * 0.22);
        canvas.drawLine(rc.topLeft, rc.bottomRight, p);
        canvas.drawLine(rc.topRight, rc.bottomLeft, p);
      }
    }

    final t = anim.value;
    final slideT = Curves.easeOutCubic.transform((t / 0.6).clamp(0.0, 1.0));
    final popT = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
    if (t < 0.6 && g.lastSlides.isNotEmpty) {
      // As peças deslizam; as que se juntam somem dentro da outra ao chegar.
      for (final sl in g.lastSlides) {
        final a = rect(sl.from), b = rect(sl.to);
        _tile(canvas, Rect.lerp(a, b, slideT)!, sl.value, s, r, 1);
      }
    } else {
      for (final e in g.tiles) {
        var scale = 1.0;
        if (t < 1) {
          if (g.lastSpawned.contains(e.value.id)) {
            scale = Curves.easeOutBack.transform(popT);
          } else if (g.lastMerged.contains(e.value.id)) {
            scale = 1 + 0.18 * sin(popT * pi);
          }
        }
        if (scale <= 0) continue;
        final rc = rect(e.key);
        _tile(
          canvas,
          Rect.fromCenter(center: rc.center, width: rc.width * scale, height: rc.height * scale),
          e.value.value,
          s,
          r,
          1,
        );
      }
    }
    // Peças quebradas por item: encolhem e somem.
    if (t < 1) {
      final k = 1 - Curves.easeIn.transform(t);
      for (final e in g.lastRemoved.entries) {
        final rc = rect(e.key);
        _tile(
          canvas,
          Rect.fromCenter(center: rc.center, width: rc.width * k, height: rc.height * k),
          e.value,
          s,
          r,
          k,
        );
      }
    }
    _paintAim(canvas, rect, r, s);
  }

  /// Prévia do item: alcance claro e peças atingidas marcadas.
  void _paintAim(Canvas canvas, Rect Function(int) rect, Radius r, double s) {
    final a = aim;
    if (a == null) return;
    for (final cell in a.reach) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect(cell), r),
        Paint()..color = aimColor.withValues(alpha: 0.18),
      );
    }
    for (final cell in a.area) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect(cell).deflate(s * 0.03), r),
        Paint()
          ..color = aimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(2, s * 0.07),
      );
    }
  }

  void _tile(Canvas canvas, Rect rc, int v, double s, Radius r, double opacity) {
    final rank = fundeRank(c.game.rule, v);
    final color = fundeTileColor(rank, brightness).withValues(alpha: opacity);
    canvas.drawRRect(RRect.fromRectAndRadius(rc, r), Paint()..color = color);
    final text = '$v';
    final dark = color.computeLuminance() > 0.45;
    final fs =
        rc.height *
        (text.length <= 2
            ? 0.5
            : text.length == 3
            ? 0.38
            : text.length == 4
            ? 0.3
            : 0.24);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: dark ? const Color(0xDD1B1B1F) : const Color(0xFFFFFFFF),
          fontSize: fs,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rc.center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_FundePainter old) =>
      old.c != c || old.aim != aim || old.background != background || old.brightness != brightness;
}

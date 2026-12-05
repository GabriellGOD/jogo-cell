import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/pilha.dart';

const pilhaColor = Color(0xFFCC79A7);

class PilhaController extends ChangeNotifier {
  PilhaController(this.game, {this.feedback = GameFeedback.none});

  final PilhaGame game;
  final GameFeedback feedback;
  int serial = 0;
  PilhaTap lastResult = PilhaTap.none;
  int? blockedTile;

  void tap(int i) {
    final r = game.tapTile(i);
    if (r == PilhaTap.none) return;
    lastResult = r;
    blockedTile = r == PilhaTap.blocked ? i : null;
    serial++;
    switch (r) {
      case PilhaTap.blocked:
        feedback(Sfx.error);
      case PilhaTap.matched:
        if (!game.isSolved && !game.isStuck) feedback(Sfx.link);
      case PilhaTap.selected || PilhaTap.deselected:
        feedback(Sfx.tap);
      case PilhaTap.none:
        break;
    }
    notifyListeners();
  }

  void undo() {
    game.undo();
    lastResult = PilhaTap.none;
    blockedTile = null;
    notifyListeners();
  }
}

class PilhaBoard extends StatefulWidget {
  const PilhaBoard({super.key, required this.controller, this.enabled = true, this.hint});

  final PilhaController controller;
  final bool enabled;

  /// Peças que a mãozinha mostra, na ordem dos toques (primeiras fases).
  final List<int>? hint;

  @override
  State<PilhaBoard> createState() => _PilhaBoardState();
}

class _PilhaBoardState extends State<PilhaBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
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
        final maxH = box.maxHeight.isFinite ? box.maxHeight : box.maxWidth * 1.4;
        final depth = max(0, p.layers - 1);
        // Cada camada sobe um pouco para cima e para a esquerda.
        final s = min(
          box.maxWidth / (p.width + 0.12 * depth + 0.1),
          maxH / (p.height + 0.12 * depth + 0.1),
        );
        final geo = _Geo(s, s * 0.12, depth);
        final size = Size(geo.x(p.width) + s * 0.1, geo.y(p.height) + s * 0.1);
        final h = widget.hint;
        return HintHand.over(GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled
              ? (d) {
                  final i = _hit(c.game, geo, d.localPosition);
                  if (i != null) c.tap(i);
                }
              : null,
          child: RepaintBoundary(
            child: CustomPaint(size: size, painter: _PilhaPainter(c, _anim, scheme, geo)),
          ),
        ), h == null ? null : [for (final i in h) geo.rect(p.tiles[i]).center],
            size: max(40, min(64, s * 1.1)));
      },
    );
  }

  /// Peça mais alta (e ainda no tabuleiro) sob o dedo.
  static int? _hit(PilhaGame g, _Geo geo, Offset pos) {
    int? best;
    var bestZ = -1;
    for (var i = 0; i < g.puzzle.tiles.length; i++) {
      if (!g.present(i)) continue;
      final t = g.puzzle.tiles[i];
      if (t.z > bestZ && geo.rect(t).contains(pos)) {
        best = i;
        bestZ = t.z;
      }
    }
    return best;
  }
}

class _Geo {
  _Geo(this.s, this.lift, this.depth);
  final double s, lift;
  final int depth;

  double x(int col) => col * s + depth * lift;
  double y(int row) => row * s + depth * lift;

  Rect rect(PilhaTile t) => Rect.fromLTWH(
    x(t.x) - t.z * lift + s * 0.04,
    y(t.y) - t.z * lift + s * 0.04,
    s * 0.92,
    s * 0.92,
  );
}

/// Paleta das peças: a de sempre, com cinza no lugar do amarelo, que some
/// sobre o fundo claro.
final _symbolColors = [for (final i in const [0, 1, 2, 3, 4, 5, 7]) AppPalette.game[i]];

/// Símbolo de uma peça: cor (símbolo % 7) e forma (símbolo % 8) mudam
/// juntas, então símbolos vizinhos nunca se parecem (56 combinações).
void pilhaSymbol(Canvas canvas, Offset o, double r, int symbol, double opacity) {
  final col = _symbolColors[symbol % 7].withValues(alpha: opacity);
  final fill = Paint()..color = col;
  final stroke = Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.32
    ..strokeCap = StrokeCap.round;
  Path poly(int n, double rr, double rot) {
    final p = Path();
    for (var k = 0; k < n; k++) {
      final a = rot + k * 2 * pi / n;
      final q = o + Offset(cos(a), sin(a)) * rr;
      k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    return p..close();
  }

  switch (symbol % 8) {
    case 0:
      canvas.drawCircle(o, r, fill);
    case 1:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: o, width: r * 1.8, height: r * 1.8),
          Radius.circular(r * 0.25),
        ),
        fill,
      );
    case 2:
      canvas.drawPath(poly(3, r * 1.15, -pi / 2), fill);
    case 3:
      canvas.drawPath(poly(4, r * 1.15, 0), fill);
    case 4:
      canvas.drawLine(o - Offset(r, 0), o + Offset(r, 0), stroke);
      canvas.drawLine(o - Offset(0, r), o + Offset(0, r), stroke);
    case 5:
      canvas.drawCircle(o, r * 0.8, stroke);
    case 6:
      final star = Path();
      for (var k = 0; k < 10; k++) {
        final a = -pi / 2 + k * pi / 5;
        final rr = k.isEven ? r * 1.15 : r * 0.5;
        final q = o + Offset(cos(a), sin(a)) * rr;
        k == 0 ? star.moveTo(q.dx, q.dy) : star.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(star..close(), fill);
    case 7:
      canvas.drawPath(poly(6, r * 1.05, 0), fill);
  }
}

class _PilhaPainter extends CustomPainter {
  _PilhaPainter(this.c, this.anim, this.scheme, this.geo)
    : super(repaint: Listenable.merge([c, anim]));

  final PilhaController c;
  final Animation<double> anim;
  final ColorScheme scheme;
  final _Geo geo;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final order = [for (var i = 0; i < p.tiles.length; i++) i]
      ..sort((a, b) {
        final ta = p.tiles[a], tb = p.tiles[b];
        if (ta.z != tb.z) return ta.z - tb.z;
        if (ta.y != tb.y) return ta.y - tb.y;
        return ta.x - tb.x;
      });
    final animating = anim.isAnimating;
    final t = anim.value;
    final last = g.lastPair;
    for (final i in order) {
      final leaving =
          animating &&
          c.lastResult == PilhaTap.matched &&
          last != null &&
          (last.$1 == i || last.$2 == i);
      if (!g.present(i) && !leaving) continue;
      final tile = p.tiles[i];
      var rect = geo.rect(tile);
      var opacity = 1.0;
      if (leaving) {
        opacity = 1 - t;
        rect = Rect.fromCenter(
          center: rect.center - Offset(0, t * geo.s * 0.3),
          width: rect.width * (1 + 0.15 * t),
          height: rect.height * (1 + 0.15 * t),
        );
      }
      if (animating && c.blockedTile == i) {
        rect = rect.shift(Offset(sin(t * pi * 4) * geo.s * 0.04, 0));
      }
      final free = leaving || g.isFree(i);
      final selected = g.selected == i;
      final radius = Radius.circular(geo.s * 0.16);
      // Espessura da peça.
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.shift(Offset(geo.lift * 0.7, geo.lift * 0.7)), radius),
        Paint()..color = scheme.outline.withValues(alpha: 0.45 * opacity),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()
          ..color = (selected ? scheme.primaryContainer : scheme.surface).withValues(
            alpha: opacity,
          ),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()
          ..color = (selected ? scheme.primary : scheme.outlineVariant).withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 3 : 1.2,
      );
      pilhaSymbol(canvas, rect.center, geo.s * 0.2, tile.symbol, opacity);
      if (!free) {
        // Peças presas ficam apagadas, para o jogador ver o que está livre.
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, radius),
          Paint()..color = scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PilhaPainter old) => old.c != c || old.scheme != scheme || old.geo.s != geo.s;
}

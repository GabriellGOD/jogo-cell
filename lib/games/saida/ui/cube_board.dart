import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../logic/saida.dart';
import 'board.dart';

/// Como o jogador está olhando o cubo: a face da frente e os vetores
/// "direita" e "baixo" da tela.
class CubeView {
  const CubeView(this.front, this.right, this.down);
  final V3 front;
  final V3 right;
  final V3 down;

  int get face => CubeGeometry.faceOf(front);

  /// Gira para mostrar a face que está na direção de tela [d].
  CubeView turn(int d) => switch (d) {
    0 => CubeView(CubeGeometry.neg(down), right, front),
    1 => CubeView(right, CubeGeometry.neg(front), down),
    2 => CubeView(down, right, CubeGeometry.neg(front)),
    _ => CubeView(CubeGeometry.neg(right), front, down),
  };

  /// Vetor 3D da direção de tela [d].
  V3 screenVector(int d) => switch (d) {
    0 => CubeGeometry.neg(down),
    1 => right,
    2 => down,
    _ => CubeGeometry.neg(right),
  };

  int screenDir(V3 v) {
    for (var d = 0; d < 4; d++) {
      if (screenVector(d) == v) return d;
    }
    return 0;
  }

  /// Casa do cubo mostrada na posição de tela ([i], [j]).
  int cellAt(CubeGeometry g, int i, int j) {
    final n = g.n;
    final p = CubeGeometry.add(
      CubeGeometry.add(CubeGeometry.mul(front, n), CubeGeometry.mul(right, 2 * i + 1 - n)),
      CubeGeometry.mul(down, 2 * j + 1 - n),
    );
    return g.cellFromPosition(face, p);
  }
}

CubeView initialCubeView() =>
    CubeView(CubeGeometry.normals[0], CubeGeometry.us[0], CubeGeometry.vs[0]);

/// Tabuleiro do Saída em cubo: uma face por vez, com toques nas setas da
/// borda (ou arrastando) para girar e ver as outras.
class SaidaCubeBoard extends StatefulWidget {
  const SaidaCubeBoard({super.key, required this.controller, this.enabled = true});

  final SaidaController controller;
  final bool enabled;

  @override
  State<SaidaCubeBoard> createState() => _SaidaCubeBoardState();
}

class _SaidaCubeBoardState extends State<SaidaCubeBoard> with TickerProviderStateMixin {
  late final AnimationController _tapAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final AnimationController _turnAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final AnimationController _hintAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  CubeView _view = initialCubeView();
  CubeView _from = initialCubeView();
  int _turnDir = 1;
  int _seenSerial = 0;
  int? _hintEdge;
  Offset _drag = Offset.zero;
  bool _turned = false;

  SaidaGame get _g => widget.controller.game;
  CubeGeometry get _geo => CubeGeometry(_g.puzzle.width);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTap);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTap);
    _tapAnim.dispose();
    _turnAnim.dispose();
    _hintAnim.dispose();
    super.dispose();
  }

  void _onTap() {
    final c = widget.controller;
    if (c.tapSerial == _seenSerial) {
      setState(() {});
      return;
    }
    _seenSerial = c.tapSerial;
    _tapAnim.forward(from: 0);
    final last = c.lastTap;
    _hintEdge = null;
    if (last != null && last.result == TapResult.blocked) {
      // Mostra para que lado está o bloqueio, se for em outra face.
      final blocker = _g.blockerOf(last.cell);
      final n = _g.puzzle.width;
      if (blocker != null && blocker ~/ (n * n) != _view.face) {
        final v = CubeGeometry.dirVector(last.cell ~/ (n * n), last.dir);
        _hintEdge = _view.screenDir(v);
        _hintAnim.forward(from: 0);
      }
    }
    setState(() {});
  }

  void _turn(int d) {
    setState(() {
      _from = _view;
      _view = _view.turn(d);
      _turnDir = d;
      _hintEdge = null;
    });
    _turnAnim.forward(from: 0);
    widget.controller.feedback(Sfx.tap);
  }

  int _blocksOn(int face) {
    final n = _g.puzzle.width;
    return _g.blocks.where((e) => e.key ~/ (n * n) == face).length;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        const btn = 44.0;
        final side = max(120.0, min(box.maxWidth - 2 * btn, box.maxHeight - 2 * btn));
        Widget edge(int d) {
          final face = _view.turn(d).face;
          final count = _blocksOn(face);
          final icon = switch (d) {
            0 => Icons.keyboard_arrow_up_rounded,
            1 => Icons.keyboard_arrow_right_rounded,
            2 => Icons.keyboard_arrow_down_rounded,
            _ => Icons.keyboard_arrow_left_rounded,
          };
          final content = AnimatedBuilder(
            animation: _hintAnim,
            builder: (context, _) {
              final hint = _hintEdge == d && _hintAnim.value < 1;
              final pulse = hint ? sin(_hintAnim.value * pi * 3).abs() : 0.0;
              return Container(
                decoration: BoxDecoration(
                  color: Color.lerp(scheme.surfaceContainerHigh, scheme.error, pulse * 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Flex(
                  direction: d.isEven ? Axis.horizontal : Axis.vertical,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: scheme.onSurfaceVariant),
                    Text('$count', style: Theme.of(context).textTheme.labelMedium),
                  ],
                ),
              );
            },
          );
          return SizedBox(
            width: d.isEven ? side : btn - 6,
            height: d.isEven ? btn - 6 : side,
            child: Semantics(
              button: true,
              child: GestureDetector(onTap: widget.enabled ? () => _turn(d) : null, child: content),
            ),
          );
        }

        final face = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: widget.enabled
              ? (d) {
                  final n = _g.puzzle.width;
                  final s = side / n;
                  final i = (d.localPosition.dx / s).floor(), j = (d.localPosition.dy / s).floor();
                  if (i >= 0 && j >= 0 && i < n && j < n) {
                    widget.controller.tap(_view.cellAt(_geo, i, j));
                  }
                }
              : null,
          onPanStart: (_) {
            _drag = Offset.zero;
            _turned = false;
          },
          onPanUpdate: (d) {
            if (_turned || !widget.enabled) return;
            _drag += d.delta;
            if (_drag.distance < 40) return;
            _turned = true;
            // Arrastar para a esquerda traz a face da direita, como girar um cubo.
            _turn(
              _drag.dx.abs() > _drag.dy.abs() ? (_drag.dx < 0 ? 1 : 3) : (_drag.dy < 0 ? 2 : 0),
            );
          },
          child: AnimatedBuilder(
            animation: _turnAnim,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_turnAnim.value);
              final first = t < 0.5;
              final view = first ? _from : _view;
              final angle = first ? t * pi : (t - 1) * pi;
              // Girar para a direita/esquerda = eixo vertical; cima/baixo = horizontal.
              final sign = _turnDir == 1 || _turnDir == 2 ? -1.0 : 1.0;
              final m = Matrix4.identity()..setEntry(3, 2, 0.0018);
              if (_turnDir.isOdd) {
                m.rotateY(sign * angle);
              } else {
                m.rotateX(-sign * angle);
              }
              return Transform(
                alignment: Alignment.center,
                transform: m,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.square(side),
                    painter: _CubeFacePainter(
                      widget.controller,
                      _tapAnim,
                      view,
                      cellColor: scheme.surfaceContainerHigh,
                      errorColor: scheme.error,
                      faceColor: scheme.surfaceContainerLow,
                    ),
                  ),
                ),
              );
            },
          ),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            edge(0),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                edge(3),
                const SizedBox(width: 6),
                SizedBox.square(dimension: side, child: face),
                const SizedBox(width: 6),
                edge(1),
              ],
            ),
            const SizedBox(height: 6),
            edge(2),
          ],
        );
      },
    );
  }
}

class _CubeFacePainter extends CustomPainter {
  _CubeFacePainter(
    this.c,
    this.anim,
    this.view, {
    required this.cellColor,
    required this.errorColor,
    required this.faceColor,
  }) : super(repaint: Listenable.merge([c, anim]));

  final SaidaController c;
  final Animation<double> anim;
  final CubeView view;
  final Color cellColor, errorColor, faceColor;

  static const _vec = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final n = g.puzzle.width;
    final geo = CubeGeometry(n);
    final s = size.width / n;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.25)),
      Paint()..color = faceColor,
    );
    final base = Paint()..color = cellColor;
    final blocks = {for (final e in g.blocks) e.key: e.value};
    final t = anim.value;
    final last = c.lastTap;
    final animating = anim.isAnimating && last != null;

    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final r = Rect.fromLTWH(i * s + 1, j * s + 1, s - 2, s - 2);
        canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(s * 0.18)), base);
        final cell = view.cellAt(geo, i, j);
        final b = blocks[cell];
        final exiting = animating && last.result == TapResult.exited && last.cell == cell;
        if (b == null && !exiting) continue;
        final block = b ?? last!.block;
        final localDir = b == null ? last!.dir : g.dirOf(b);
        final f = cell ~/ (n * n);
        final sd = view.screenDir(CubeGeometry.dirVector(f, localDir));
        var offset = Offset.zero;
        var opacity = 1.0;
        var tint = block.rotating ? saidaRotatingColor : saidaColor;
        if (exiting) {
          offset = _vec[sd] * (t * s * 1.6);
          opacity = 1 - t;
        } else if (animating && last.cell == cell && last.result == TapResult.blocked) {
          offset = _vec[sd] * (sin(t * pi * 3) * s * 0.08);
          tint = Color.lerp(tint, errorColor, sin(t * pi))!;
        }
        _block(canvas, Offset(i * s, j * s) + offset, s, sd, block.rotating, tint, opacity);
      }
    }
  }

  void _block(Canvas canvas, Offset o, double s, int dir, bool rotating, Color color, double a) {
    final rect = Rect.fromLTWH(o.dx + s * 0.08, o.dy + s * 0.08, s * 0.84, s * 0.84);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(s * 0.2)),
      Paint()..color = color.withValues(alpha: a),
    );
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
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(dir * pi / 2);
    canvas.drawPath(arrow, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: a));
    canvas.restore();
    if (rotating) {
      canvas.drawCircle(
        rect.topRight + Offset(-s * 0.14, s * 0.14),
        s * 0.07,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.03,
      );
    }
  }

  @override
  bool shouldRepaint(_CubeFacePainter old) => old.c != c || old.view != view;
}

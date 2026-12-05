import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../../../core/play/rot3.dart';
import '../logic/desmonta.dart';

const desmontaColor = Color(0xFF00838F);

/// Avisa o tabuleiro e a tela quando algo muda.
class DesmontaController extends ChangeNotifier {
  DesmontaController(this.game, {this.feedback = GameFeedback.none});

  final DesmontaGame game;
  final GameFeedback feedback;

  /// Último toque (para animar): peça, resultado, direção e quem travou.
  ({int cell, DesmontaTap result, Dir3 dir, int? blocker})? lastTap;
  int tapSerial = 0;

  /// Item "Pinça" armado: o próximo toque tira a peça escolhida.
  bool pickArmed = false;

  void refresh() => notifyListeners();

  void tap(int cell) {
    final dir = game.dirAt(cell);
    if (dir == null) return;
    if (pickArmed) {
      pickArmed = false;
      game.pick(cell);
      lastTap = (cell: cell, result: DesmontaTap.exited, dir: dir, blocker: null);
      tapSerial++;
      feedback(Sfx.exit);
      notifyListeners();
      return;
    }
    final blocker = game.blockerOf(cell);
    final r = game.tap(cell);
    if (r == DesmontaTap.empty) return;
    lastTap = (cell: cell, result: r, dir: dir, blocker: blocker);
    tapSerial++;
    feedback(r == DesmontaTap.blocked ? Sfx.error : Sfx.exit);
    notifyListeners();
  }
}

/// Vista inicial: um canto do bloco virado para o jogador (três lados).
final Rot3 desmontaInitialRotation = Rot3.aroundX(0.5) * Rot3.aroundY(-0.65);

/// Bloco 3D: arraste para girar (a frente acompanha o dedo), pinça para
/// aproximar e toque num cubinho para tirá-lo.
class DesmontaBoard extends StatefulWidget {
  const DesmontaBoard({
    super.key,
    required this.controller,
    this.enabled = true,
    this.invertRotation = false,
    this.onToggleInvert,
    this.hint,
    this.invertTooltip,
    this.resetTooltip,
    this.pickPrompt,
  });

  /// Aviso mostrado com a Pinça armada.
  final String? pickPrompt;

  final DesmontaController controller;
  final bool enabled;
  final bool invertRotation;
  final VoidCallback? onToggleInvert;

  /// Cubinho que a mãozinha mostra (primeiras fases).
  final int? hint;
  final String? invertTooltip;
  final String? resetTooltip;

  @override
  State<DesmontaBoard> createState() => DesmontaBoardState();
}

class DesmontaBoardState extends State<DesmontaBoard> with TickerProviderStateMixin {
  late final AnimationController _tapAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final AnimationController _resetAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  final _view = ValueNotifier<(Rot3, double, Offset)>((desmontaInitialRotation, 1.0, Offset.zero));
  late final Ticker _fling = createTicker(_onFling);
  Offset _velocity = Offset.zero;
  Duration _lastFling = Duration.zero;
  double _side = 1;
  int _seenSerial = 0;
  double _startZoom = 1;
  int _pointers = 0;
  _Projection? _last;

  /// Rotação atual (para testes).
  Rot3 get rotation => _view.value.$1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTap);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTap);
    _fling.dispose();
    _tapAnim.dispose();
    _resetAnim.dispose();
    _view.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.controller.tapSerial != _seenSerial) {
      _seenSerial = widget.controller.tapSerial;
      _tapAnim.forward(from: 0);
    }
  }

  /// Gira com o arraste do dedo (pixels).
  void rotateBy(Offset delta, double side) {
    final (r, z, o) = _view.value;
    final g = Rot3.fromDrag(delta.dx, delta.dy, 2.6 / side, invert: widget.invertRotation);
    _view.value = (g * r, z, o);
  }

  void _onFling(Duration now) {
    final dt = (now - _lastFling).inMicroseconds / 1e6;
    _lastFling = now;
    if (dt <= 0) return;
    rotateBy(_velocity * dt, _side);
    _velocity *= exp(-6 * dt);
    if (_velocity.distance < 30) _fling.stop();
  }

  void _reset() {
    _fling.stop();
    final from = _view.value;
    void tick() {
      final t = Curves.easeOut.transform(_resetAnim.value);
      _view.value = (
        from.$1.lerp(desmontaInitialRotation, t),
        from.$2 + (1 - from.$2) * t,
        Offset.lerp(from.$3, Offset.zero, t)!,
      );
    }

    _resetAnim
      ..removeListener(tick)
      ..addListener(tick)
      ..forward(from: 0).whenComplete(() => _resetAnim.removeListener(tick));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final side = _side = min(box.maxWidth, box.maxHeight);
        final board = Listener(
          onPointerDown: (_) => _pointers++,
          onPointerUp: (_) => _pointers = max(0, _pointers - 1),
          onPointerCancel: (_) => _pointers = max(0, _pointers - 1),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.enabled
                ? (d) {
                    final cell = _last?.cellAt(d.localPosition);
                    if (cell != null) widget.controller.tap(cell);
                  }
                : null,
            onScaleStart: (_) {
              _fling.stop();
              _startZoom = _view.value.$2;
            },
            onScaleUpdate: (d) {
              if (_pointers >= 2 || d.pointerCount >= 2) {
                final (r, _, o) = _view.value;
                _view.value = (r, (_startZoom * d.scale).clamp(0.6, 3.5), o + d.focalPointDelta);
              } else {
                rotateBy(d.focalPointDelta, side);
              }
            },
            onScaleEnd: (d) {
              final v = d.velocity.pixelsPerSecond;
              if (d.pointerCount == 0 && _pointers == 0 && v.distance >= 200) {
                _velocity = v;
                _lastFling = Duration.zero;
                _fling.start();
              }
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.square(side),
                painter: _DesmontaPainter(
                  widget.controller,
                  _tapAnim,
                  _view,
                  onProjection: (p) => _last = p,
                  face: scheme.surfaceContainerLowest,
                  edge: scheme.outlineVariant,
                  error: scheme.error,
                  ink: desmontaColor,
                ),
              ),
            ),
          ),
        );
        final hint = widget.hint;
        return SizedBox.square(
          dimension: side,
          child: Stack(
            children: [
              if (hint == null)
                board
              else
                ValueListenableBuilder(
                  valueListenable: _view,
                  builder: (context, _, _) {
                    final at = _last?.centerOf(hint);
                    return HintHand.over(board, at == null ? null : [at]);
                  },
                ),
              if (widget.controller.pickArmed && widget.pickPrompt != null)
                Positioned(
                  top: 4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Chip(
                      avatar: const Icon(Icons.back_hand_outlined, size: 18),
                      label: Text(widget.pickPrompt!),
                    ),
                  ),
                ),
              Positioned(
                right: 4,
                bottom: 4,
                child: Column(
                  children: [
                    if (widget.onToggleInvert != null)
                      IconButton.filledTonal(
                        tooltip: widget.invertTooltip,
                        isSelected: widget.invertRotation,
                        icon: const Icon(Icons.swap_vert_rounded),
                        onPressed: widget.onToggleInvert,
                      ),
                    IconButton.filledTonal(
                      tooltip: widget.resetTooltip,
                      icon: const Icon(Icons.center_focus_strong_outlined),
                      onPressed: _reset,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Faces desenhadas no último quadro, para achar a peça tocada.
class _Projection {
  final List<(int, Path)> faces = [];
  final Map<int, Offset> centers = {};

  int? cellAt(Offset p) {
    for (final (cell, path) in faces.reversed) {
      if (path.contains(p)) return cell;
    }
    return null;
  }

  Offset? centerOf(int cell) => centers[cell];
}

/// Um quadrado de face a desenhar (com a profundidade para ordenar).
class _Quad {
  _Quad(this.cell, this.pts, this.depth, this.normal, this.dir, this.shade, this.alpha, this.tint);
  final int cell;
  final List<Offset> pts;
  final double depth;
  final (int, int, int) normal;
  final Dir3 dir;
  final double shade, alpha;
  final double tint; // 0..1: quanto pisca em vermelho
  List<(double, double, double)>? frame; // centro e eixos da face em 3D
}

class _DesmontaPainter extends CustomPainter {
  _DesmontaPainter(
    this.c,
    this.anim,
    this.view, {
    required this.onProjection,
    required this.face,
    required this.edge,
    required this.error,
    required this.ink,
  }) : super(repaint: Listenable.merge([c, anim, view]));

  final DesmontaController c;
  final Animation<double> anim;
  final ValueNotifier<(Rot3, double, Offset)> view;
  final ValueChanged<_Projection> onProjection;
  final Color face, edge, error, ink;

  static const _faceNormals = dir3Vectors;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final (rot, zoom, pan) = view.value;
    final center = size.center(Offset.zero) + pan;
    const camera = 7.0;
    // O bloco cabe numa esfera de raio 1 (meia diagonal).
    final radius = sqrt(p.w * p.w + p.h * p.h + p.d * p.d) / 2;
    final unit = 1 / radius;
    final focal = size.shortestSide * 0.46 * zoom * (camera - 1);
    final ox = (p.w - 1) / 2, oy = (p.h - 1) / 2, oz = (p.d - 1) / 2;

    (double, double, double) world(double x, double y, double z) =>
        rot.apply((x - ox) * unit, (y - oy) * unit, (z - oz) * unit);
    Offset project((double, double, double) v) {
      final s = focal / (camera - v.$3);
      return center + Offset(v.$1 * s, -v.$2 * s);
    }

    final last = c.lastTap;
    final t = anim.value;
    final animating = anim.isAnimating && last != null;
    final quads = <_Quad>[];
    final proj = _Projection();

    void addCube(
      int cell,
      Dir3 dir, {
      double dx = 0,
      double dy = 0,
      double dz = 0,
      double alpha = 1,
      double tint = 0,
      bool all = false,
    }) {
      final (x, y, z) = p.coords(cell);
      final cx = x + dx, cy = y + dy, cz = z + dz;
      for (var f = 0; f < 6; f++) {
        final n = _faceNormals[f];
        if (!all) {
          final nx = x + n.$1, ny = y + n.$2, nz = z + n.$3;
          if (p.inside(nx, ny, nz) && g.has(p.cell(nx, ny, nz))) continue;
        }
        // Centro da face e dois eixos no plano dela.
        final fc = (cx + n.$1 * 0.5, cy + n.$2 * 0.5, cz + n.$3 * 0.5);
        final a = n.$1 != 0 ? (0, 1, 0) : (1, 0, 0);
        final b = (n.$2 * a.$3 - n.$3 * a.$2, n.$3 * a.$1 - n.$1 * a.$3, n.$1 * a.$2 - n.$2 * a.$1);
        final wc = world(fc.$1, fc.$2, fc.$3);
        final rn = rot.apply(n.$1.toDouble(), n.$2.toDouble(), n.$3.toDouble());
        // Visível se a câmera está do lado de fora da face.
        final toCam = (-wc.$1, -wc.$2, camera - wc.$3);
        if (rn.$1 * toCam.$1 + rn.$2 * toCam.$2 + rn.$3 * toCam.$3 <= 0) continue;
        Offset corner(double u, double v) => project(
          world(
            fc.$1 + a.$1 * u + b.$1 * v,
            fc.$2 + a.$2 * u + b.$2 * v,
            fc.$3 + a.$3 * u + b.$3 * v,
          ),
        );
        const h = 0.5;
        final q =
            _Quad(
                cell,
                [corner(-h, -h), corner(h, -h), corner(h, h), corner(-h, h)],
                wc.$3,
                n,
                dir,
                0.7 + 0.3 * rn.$3.clamp(0.0, 1.0),
                alpha,
                tint,
              )
              ..frame = [
                fc,
                (a.$1.toDouble(), a.$2.toDouble(), a.$3.toDouble()),
                (b.$1.toDouble(), b.$2.toDouble(), b.$3.toDouble()),
              ];
        quads.add(q);
      }
    }

    for (final e in g.blocks.entries) {
      var tint = 0.0;
      var (dx, dy, dz) = (0.0, 0.0, 0.0);
      if (animating && last.result == DesmontaTap.blocked) {
        if (e.key == last.cell) {
          // Tremida na direção da seta.
          final v = dir3Vectors[last.dir];
          final k = sin(t * pi * 3) * 0.12;
          (dx, dy, dz) = (v.$1 * k, v.$2 * k, v.$3 * k);
          tint = sin(t * pi);
        } else if (e.key == last.blocker) {
          tint = sin(t * pi);
        }
      }
      addCube(e.key, e.value, dx: dx, dy: dy, dz: dz, tint: tint);
    }
    // Peça saindo: desliza para fora do bloco e some.
    if (animating && last.result == DesmontaTap.exited && !g.has(last.cell)) {
      final v = dir3Vectors[last.dir];
      final dist = Curves.easeIn.transform(t) * (max(p.w, max(p.h, p.d)) + 1.5);
      addCube(
        last.cell,
        last.dir,
        dx: v.$1 * dist,
        dy: v.$2 * dist,
        dz: v.$3 * dist,
        alpha: 1 - t * t,
        all: true,
      );
    }

    quads.sort((a, b) => a.depth.compareTo(b.depth));
    final edgePaint = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final q in quads) {
      final path = Path()..addPolygon(q.pts, true);
      var col = Color.lerp(const Color(0xFF000000), face, q.shade)!;
      if (q.tint > 0) col = Color.lerp(col, error, q.tint * 0.8)!;
      canvas.drawPath(path, Paint()..color = col.withValues(alpha: q.alpha));
      canvas.drawPath(path, edgePaint..color = edge.withValues(alpha: q.alpha));
      _arrow(canvas, q, world, project);
      if (q.alpha == 1) {
        proj.faces.add((q.cell, path));
        // Centro da face mais à frente de cada peça, para a mãozinha.
        proj.centers[q.cell] = q.pts.reduce((a, b) => a + b) / 4;
      }
    }
    onProjection(proj);
  }

  /// Seta na face: no plano, apontando para onde a peça sai; na face de
  /// saída, um círculo com ponto (a peça vem na sua direção).
  void _arrow(
    Canvas canvas,
    _Quad q,
    (double, double, double) Function(double, double, double) world,
    Offset Function((double, double, double)) project,
  ) {
    final v = dir3Vectors[q.dir];
    final n = q.normal;
    final (fc, _, _) = (q.frame![0], q.frame![1], q.frame![2]);
    Offset at(double ax, double ay, double az) =>
        project(world(fc.$1 + ax, fc.$2 + ay, fc.$3 + az));
    final paint = Paint()
      ..color = Color.lerp(ink, const Color(0xFF000000), 1 - q.shade)!.withValues(alpha: q.alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = v.$1 * n.$1 + v.$2 * n.$2 + v.$3 * n.$3;
    if (dot != 0) {
      // Círculo no plano da face: com ponto se sai por aqui; vazio se é a traseira.
      final (_, a, b) = (q.frame![0], q.frame![1], q.frame![2]);
      final ring = Path();
      for (var k = 0; k <= 16; k++) {
        final ang = k / 16 * 2 * pi;
        final r = 0.22;
        final pt = at(
          (a.$1 * cos(ang) + b.$1 * sin(ang)) * r,
          (a.$2 * cos(ang) + b.$2 * sin(ang)) * r,
          (a.$3 * cos(ang) + b.$3 * sin(ang)) * r,
        );
        k == 0 ? ring.moveTo(pt.dx, pt.dy) : ring.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(ring, paint);
      if (dot > 0) {
        final c0 = at(0, 0, 0);
        final c1 = at(a.$1 * 0.07, a.$2 * 0.07, a.$3 * 0.07);
        canvas.drawCircle(c0, max(1.5, (c1 - c0).distance), paint..style = PaintingStyle.fill);
      }
      return;
    }
    // Lado = n × v (no plano da face, perpendicular à seta).
    final side = (n.$2 * v.$3 - n.$3 * v.$2, n.$3 * v.$1 - n.$1 * v.$3, n.$1 * v.$2 - n.$2 * v.$1);
    Offset pt(double f, double s) =>
        at(v.$1 * f + side.$1 * s, v.$2 * f + side.$2 * s, v.$3 * f + side.$3 * s);
    canvas.drawLine(pt(-0.28, 0), pt(0.28, 0), paint);
    final head = Path()
      ..moveTo(pt(0.06, 0.18).dx, pt(0.06, 0.18).dy)
      ..lineTo(pt(0.28, 0).dx, pt(0.28, 0).dy)
      ..lineTo(pt(0.06, -0.18).dx, pt(0.06, -0.18).dy);
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_DesmontaPainter old) => true;
}

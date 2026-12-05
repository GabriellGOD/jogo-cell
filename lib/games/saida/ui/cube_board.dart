import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/saida.dart';
import 'board.dart';

/// Rotação 3D (matriz 3×3, linha por linha).
class Rot3 {
  const Rot3(this.m);
  final List<double> m;

  static const identity = Rot3([1, 0, 0, 0, 1, 0, 0, 0, 1]);

  static Rot3 aroundX(double a) {
    final c = cos(a), s = sin(a);
    return Rot3([1, 0, 0, 0, c, -s, 0, s, c]);
  }

  static Rot3 aroundY(double a) {
    final c = cos(a), s = sin(a);
    return Rot3([c, 0, s, 0, 1, 0, -s, 0, c]);
  }

  Rot3 operator *(Rot3 o) {
    final a = m, b = o.m;
    return Rot3([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c],
    ]);
  }

  (double, double, double) apply(double x, double y, double z) => (
    m[0] * x + m[1] * y + m[2] * z,
    m[3] * x + m[4] * y + m[5] * z,
    m[6] * x + m[7] * y + m[8] * z,
  );
}

/// Vista inicial: um canto do cubo virado para o jogador (três faces).
final Rot3 initialCubeRotation = Rot3.aroundX(0.45) * Rot3.aroundY(-0.6);

/// Tabuleiro do Saída em cubo 3D: arraste para girar, pinça para
/// aproximar e toque num bloco para tirá-lo.
class SaidaCubeBoard extends StatefulWidget {
  const SaidaCubeBoard({super.key, required this.controller, this.enabled = true, this.scale = 1});

  final SaidaController controller;
  final bool enabled;

  /// Tamanho do cubo em relação à camada de fora (encolhe por camada).
  final double scale;

  @override
  State<SaidaCubeBoard> createState() => SaidaCubeBoardState();
}

class SaidaCubeBoardState extends State<SaidaCubeBoard> with TickerProviderStateMixin {
  late final AnimationController _tapAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final AnimationController _resetAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final AnimationController _shrink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late final ValueNotifier<(Rot3, double, Offset)> _view;
  late Ticker _fling;
  Offset _velocity = Offset.zero;
  Duration _lastFling = Duration.zero;
  double _side = 1;
  double _fromScale = 1;

  /// Vista da camada anterior: a de dentro aparece na mesma posição e o
  /// cubo encolhe até o novo tamanho.
  static (Rot3, double, Offset)? _carriedView;
  static double _carriedScale = 1;

  int _seenSerial = 0;
  double _startZoom = 1;
  int _pointers = 0;
  _CubeProjection? _lastProjection;

  /// Rotação atual (para testes).
  Rot3 get rotation => _view.value.$1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTap);
    final carried = _carriedView;
    if (widget.scale < 1 && carried != null && _carriedScale > widget.scale) {
      _view = ValueNotifier(carried);
      _fromScale = _carriedScale;
      _shrink.forward(from: 0);
    } else {
      _view = ValueNotifier((initialCubeRotation, 1.0, Offset.zero));
      _fromScale = widget.scale;
    }
    _fling = createTicker(_onFling);
  }

  /// Tamanho mostrado agora (anima ao trocar de camada).
  double get _scale =>
      _fromScale + (widget.scale - _fromScale) * Curves.easeInOutCubic.transform(_shrink.value);

  /// Continua girando um pouco depois de soltar o dedo, e vai parando.
  void _onFling(Duration now) {
    final dt = (now - _lastFling).inMicroseconds / 1e6;
    _lastFling = now;
    if (dt <= 0) return;
    rotateBy(_velocity * dt, _side);
    _velocity *= exp(-6 * dt);
    if (_velocity.distance < 30) _fling.stop();
  }

  void _startFling(Offset velocity) {
    _fling.stop();
    if (velocity.distance < 200) return;
    _velocity = velocity;
    _lastFling = Duration.zero;
    _fling.start();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTap);
    _carriedView = _view.value;
    _carriedScale = widget.scale;
    _fling.dispose();
    _shrink.dispose();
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

  /// Gira o cubo com o dedo: arrastar para a direita leva a frente para a
  /// direita; arrastar para cima mostra a face de cima (como pediu quem
  /// testou: o vertical "puxando a câmera" ficou mais natural).
  void rotateBy(Offset delta, double side) {
    final k = 2.6 / side;
    final (r, z, o) = _view.value;
    // Um giro só, em torno do eixo perpendicular ao arraste (fica natural
    // em qualquer direção, inclusive na diagonal).
    final len = delta.distance;
    if (len == 0) return;
    _view.value = (_aroundAxis(-delta.dy / len, delta.dx / len, len * k) * r, z, o);
  }

  /// Rotação de [a] radianos em torno do eixo (x, y, 0) da tela.
  static Rot3 _aroundAxis(double x, double y, double a) {
    final c = cos(a), s = sin(a), t = 1 - c;
    return Rot3([
      t * x * x + c,
      t * x * y,
      s * y,
      t * x * y,
      t * y * y + c,
      -s * x,
      -s * y,
      s * x,
      c,
    ]);
  }

  void _reset() {
    _fling.stop();
    final from = _view.value;
    void tick() {
      final t = Curves.easeOut.transform(_resetAnim.value);
      final m = [
        for (var i = 0; i < 9; i++) from.$1.m[i] + (initialCubeRotation.m[i] - from.$1.m[i]) * t,
      ];
      _view.value = (
        _orthonormal(m),
        from.$2 + (1 - from.$2) * t,
        Offset.lerp(from.$3, Offset.zero, t)!,
      );
    }

    _resetAnim
      ..removeListener(tick)
      ..addListener(tick)
      ..forward(from: 0).whenComplete(() => _resetAnim.removeListener(tick));
  }

  /// Corrige pequenos desvios da interpolação (Gram-Schmidt nas linhas).
  static Rot3 _orthonormal(List<double> m) {
    var a = [m[0], m[1], m[2]];
    var b = [m[3], m[4], m[5]];
    double dot(List<double> x, List<double> y) => x[0] * y[0] + x[1] * y[1] + x[2] * y[2];
    List<double> norm(List<double> x) {
      final l = sqrt(dot(x, x));
      return l == 0 ? x : [x[0] / l, x[1] / l, x[2] / l];
    }

    a = norm(a);
    final d = dot(a, b);
    b = norm([b[0] - d * a[0], b[1] - d * a[1], b[2] - d * a[2]]);
    final c = [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
    return Rot3([...a, ...b, ...c]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final side = _side = min(box.maxWidth, box.maxHeight);
        return SizedBox.square(
          dimension: side,
          child: Stack(
            children: [
              Listener(
                onPointerDown: (_) => _pointers++,
                onPointerUp: (_) => _pointers = max(0, _pointers - 1),
                onPointerCancel: (_) => _pointers = max(0, _pointers - 1),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: widget.enabled
                      ? (d) {
                          final cell = _lastProjection?.cellAt(d.localPosition);
                          if (cell != null) widget.controller.tap(cell);
                        }
                      : null,
                  onScaleStart: (_) {
                    _fling.stop();
                    _startZoom = _view.value.$2;
                  },
                  onScaleEnd: (d) {
                    if (d.pointerCount == 0 && _pointers == 0) {
                      _startFling(d.velocity.pixelsPerSecond);
                    }
                  },
                  onScaleUpdate: (d) {
                    if (_pointers >= 2 || d.pointerCount >= 2) {
                      final (r, _, o) = _view.value;
                      _view.value = (
                        r,
                        (_startZoom * d.scale).clamp(0.6, 3.5),
                        o + d.focalPointDelta,
                      );
                    } else {
                      rotateBy(d.focalPointDelta, side);
                    }
                  },
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size.square(side),
                      painter: _CubePainter(
                        widget.controller,
                        _tapAnim,
                        _view,
                        _shrink,
                        () => _scale,
                        onProjection: (p) => _lastProjection = p,
                        cellColor: scheme.surfaceContainerHighest,
                        edgeColor: scheme.outlineVariant,
                        errorColor: scheme.error,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 4,
                bottom: 4,
                child: IconButton.filledTonal(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.center_focus_strong_outlined),
                  onPressed: _reset,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Projeção de um quadro: polígonos das casas visíveis, para o toque.
class _CubeProjection {
  final List<(int, Path)> cells = [];

  int? cellAt(Offset p) {
    // As faces da frente foram desenhadas por último.
    for (final (cell, path) in cells.reversed) {
      if (path.contains(p)) return cell;
    }
    return null;
  }
}

class _CubePainter extends CustomPainter {
  _CubePainter(
    this.c,
    this.anim,
    this.view,
    this.shrink,
    this.scale, {
    required this.onProjection,
    required this.cellColor,
    required this.edgeColor,
    required this.errorColor,
  }) : super(repaint: Listenable.merge([c, anim, view, shrink]));

  final SaidaController c;
  final Animation<double> anim;
  final ValueNotifier<(Rot3, double, Offset)> view;
  final Animation<double> shrink;
  final double Function() scale;
  final ValueChanged<_CubeProjection> onProjection;
  final Color cellColor, edgeColor, errorColor;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final n = g.puzzle.width;
    final (rot, zoom, pan) = view.value;
    final center = size.center(Offset.zero) + pan;
    const camera = 6.0;
    final focal = size.shortestSide * 0.3 * zoom * (camera - 1);
    final sc = scale();

    // Ponto 3D em coordenadas dobradas do cubo (meia aresta = n).
    Offset project(double x, double y, double z) {
      final (rx, ry, rz) = rot.apply(x / n * sc, y / n * sc, z / n * sc);
      final s = focal / (camera - rz);
      return center + Offset(rx * s, -ry * s);
    }

    double depth(double x, double y, double z) => rot.apply(x / n, y / n, z / n).$3;

    final blocks = {for (final e in g.blocks) e.key: e.value};
    final last = c.lastTap;
    final t = anim.value;
    final animating = anim.isAnimating && last != null;
    final proj = _CubeProjection();

    // Faces visíveis, da mais distante para a mais próxima.
    final faces = <(int, double)>[];
    for (var f = 0; f < 6; f++) {
      final nv = CubeGeometry.normals[f];
      final nz = rot.apply(nv.$1.toDouble(), nv.$2.toDouble(), nv.$3.toDouble()).$3;
      // Visível em perspectiva: a câmera fica do lado de fora do plano da face.
      if (nz * camera > sc + 0.0001) faces.add((f, nz));
    }
    faces.sort((a, b) {
      double d(int f) {
        final nv = CubeGeometry.normals[f];
        return depth(nv.$1 * n.toDouble(), nv.$2 * n.toDouble(), nv.$3 * n.toDouble());
      }

      return d(a.$1).compareTo(d(b.$1));
    });

    for (final (f, light) in faces) {
      final nv = CubeGeometry.normals[f], u = CubeGeometry.us[f], v = CubeGeometry.vs[f];
      // Luz suave: faces de frente mais claras.
      final shade = 0.72 + 0.28 * light;
      Offset at(double i, double j, {double lift = 0}) {
        // i, j em unidades de casa a partir do centro da face (-n/2..n/2).
        final h = n + lift;
        return project(
          nv.$1 * h + u.$1 * 2 * i + v.$1 * 2 * j,
          nv.$2 * h + u.$2 * 2 * i + v.$2 * 2 * j,
          nv.$3 * h + u.$3 * 2 * i + v.$3 * 2 * j,
        );
      }

      Path quad(double i0, double j0, double i1, double j1, {double lift = 0}) => Path()
        ..moveTo(at(i0, j0, lift: lift).dx, at(i0, j0, lift: lift).dy)
        ..lineTo(at(i1, j0, lift: lift).dx, at(i1, j0, lift: lift).dy)
        ..lineTo(at(i1, j1, lift: lift).dx, at(i1, j1, lift: lift).dy)
        ..lineTo(at(i0, j1, lift: lift).dx, at(i0, j1, lift: lift).dy)
        ..close();

      final half = n / 2;
      canvas.drawPath(
        quad(-half, -half, half, half),
        Paint()..color = Color.lerp(edgeColor, const Color(0xFF000000), 1 - shade)!,
      );
      final base = Paint()
        ..color = Color.lerp(cellColor, const Color(0xFF000000), (1 - shade) * 0.6)!;
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final i0 = i - half, j0 = j - half;
          final cellPath = quad(i0 + 0.05, j0 + 0.05, i0 + 0.95, j0 + 0.95);
          canvas.drawPath(cellPath, base);
          final cell = f * n * n + j * n + i;
          proj.cells.add((cell, quad(i0, j0, i0 + 1, j0 + 1)));

          final b = blocks[cell];
          final exiting = animating && last.result == TapResult.exited && last.cell == cell;
          if (b == null && !exiting) continue;
          final block = b ?? last!.block;
          final dir = b == null ? last!.dir : g.dirOf(b);
          var color = block.rotating ? saidaRotatingColor : saidaColor;
          var opacity = 1.0;
          var slide = 0.0;
          if (exiting) {
            opacity = 1 - t;
            slide = t * 1.2;
          } else if (animating &&
              last.result == TapResult.blocked &&
              (last.cell == cell || last.blocker == cell)) {
            // O bloco tocado e o que está no caminho piscam juntos.
            color = Color.lerp(color, errorColor, sin(t * pi))!;
          }
          color = Color.lerp(color, const Color(0xFF000000), (1 - shade) * 0.7)!;
          // Deslocamento do bloco saindo, na direção da seta (local da face).
          final (di, dj) = switch (dir) {
            0 => (0.0, -1.0),
            1 => (1.0, 0.0),
            2 => (0.0, 1.0),
            _ => (-1.0, 0.0),
          };
          final ci = i0 + 0.5 + di * slide, cj = j0 + 0.5 + dj * slide;
          canvas.drawPath(
            quad(ci - 0.42, cj - 0.42, ci + 0.42, cj + 0.42, lift: 0.08),
            Paint()..color = color.withValues(alpha: opacity),
          );
          // Seta desenhada no plano da face (acompanha a perspectiva).
          Offset local(double a, double bb) {
            // a = para a frente da seta, bb = para o lado.
            return at(ci + di * a - dj * bb, cj + dj * a + di * bb, lift: 0.1);
          }

          final arrow = Path()
            ..moveTo(local(0.3, 0).dx, local(0.3, 0).dy)
            ..lineTo(local(0.03, 0.22).dx, local(0.03, 0.22).dy)
            ..lineTo(local(0.03, 0.09).dx, local(0.03, 0.09).dy)
            ..lineTo(local(-0.27, 0.09).dx, local(-0.27, 0.09).dy)
            ..lineTo(local(-0.27, -0.09).dx, local(-0.27, -0.09).dy)
            ..lineTo(local(0.03, -0.09).dx, local(0.03, -0.09).dy)
            ..lineTo(local(0.03, -0.22).dx, local(0.03, -0.22).dy)
            ..close();
          canvas.drawPath(
            arrow,
            Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: opacity),
          );
          if (block.rotating) {
            canvas.drawCircle(
              local(0.28, 0.28),
              max(1.5, (local(0.08, 0) - local(0, 0)).distance),
              Paint()
                ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.5,
            );
          }
        }
      }
    }
    onProjection(proj);
  }

  @override
  bool shouldRepaint(_CubePainter old) => true;
}

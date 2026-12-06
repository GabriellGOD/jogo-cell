import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/games/game_module.dart';

/// Ilustração de cada jogo, desenhada em código (sem imagens no APK).
/// Mostra a mecânica em miniatura, com poucas formas e a cor do jogo.
class GameArt extends StatelessWidget {
  const GameArt({super.key, required this.game, this.size = 96});

  final GameModule game;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = game.manifest.color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: CustomPaint(
        painter: _ArtPainter(
          id: game.manifest.id,
          color: color,
          muted: scheme.onSurface.withValues(alpha: 0.14),
          ink: scheme.surface,
          available: game.manifest.available,
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter({
    required this.id,
    required this.color,
    required this.muted,
    required this.ink,
    required this.available,
  });

  final String id;
  final Color color;
  final Color muted;
  final Color ink;
  final bool available;

  static const _blue = Color(0xFF0072B2);
  static const _orange = Color(0xFFE69F00);
  static const _green = Color(0xFF009E73);
  static const _pink = Color(0xFFCC79A7);

  @override
  void paint(Canvas canvas, Size size) {
    // Tudo é desenhado num espaço de 100x100 com margem.
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    switch (id) {
      case 'trama':
        _trama(canvas);
      case 'saida':
        _saida(canvas);
      case 'pinos':
        _pinos(canvas);
      case 'pilha':
        _pilha(canvas);
      case 'soma':
        _soma(canvas);
      case 'quadra':
        _quadra(canvas);
      case 'funde':
        _funde(canvas);
      case 'encaixe':
        _encaixe(canvas);
      case 'desmonta':
        _desmonta(canvas);
      case 'sobe':
        _sobe(canvas);
    }
    canvas.restore();
  }

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Bloco isométrico de cubinhos com setas; um deles saindo.
  void _desmonta(Canvas c) {
    const k = 13.0; // meia largura de um cubinho na vista isométrica
    Offset iso(double x, double y, double z) =>
        Offset(50 + (x - z) * k, 46 + (x + z) * k * 0.5 - y * k);
    void cube(double x, double y, double z, {double alpha = 1, bool arrow = false}) {
      final top = Path()
        ..addPolygon([
          iso(x, y + 1, z),
          iso(x + 1, y + 1, z),
          iso(x + 1, y + 1, z + 1),
          iso(x, y + 1, z + 1),
        ], true);
      final left = Path()
        ..addPolygon([
          iso(x, y, z + 1),
          iso(x + 1, y, z + 1),
          iso(x + 1, y + 1, z + 1),
          iso(x, y + 1, z + 1),
        ], true);
      final right = Path()
        ..addPolygon([
          iso(x + 1, y, z),
          iso(x + 1, y, z + 1),
          iso(x + 1, y + 1, z + 1),
          iso(x + 1, y + 1, z),
        ], true);
      c.drawPath(top, _fill(Color.lerp(ink, color, 0.3)!.withValues(alpha: alpha)));
      c.drawPath(left, _fill(Color.lerp(ink, color, 0.55)!.withValues(alpha: alpha)));
      c.drawPath(right, _fill(Color.lerp(ink, color, 0.8)!.withValues(alpha: alpha)));
      for (final p in [top, left, right]) {
        c.drawPath(p, _stroke(color.withValues(alpha: 0.5 * alpha), 1));
      }
      if (arrow) {
        // Seta na face de cima, apontando para a direita-baixo (+x).
        final a = iso(x + 0.25, y + 1, z + 0.5), b = iso(x + 0.8, y + 1, z + 0.5);
        c.drawLine(a, b, _stroke(color.withValues(alpha: alpha), 2.5));
        c.drawPath(
          Path()
            ..moveTo(iso(x + 0.6, y + 1, z + 0.3).dx, iso(x + 0.6, y + 1, z + 0.3).dy)
            ..lineTo(b.dx, b.dy)
            ..lineTo(iso(x + 0.6, y + 1, z + 0.7).dx, iso(x + 0.6, y + 1, z + 0.7).dy),
          _stroke(color.withValues(alpha: alpha), 2.5),
        );
      }
    }

    // De trás para a frente: 2×2×2 menos um, e o que falta saindo.
    for (final (x, y, z) in const [
      (0.0, 0.0, 0.0),
      (1.0, 0.0, 0.0),
      (0.0, 1.0, 0.0),
      (0.0, 0.0, 1.0),
      (1.0, 0.0, 1.0),
      (0.0, 1.0, 1.0),
      (1.0, 1.0, 1.0),
    ]) {
      cube(x, y, z, arrow: y == 1);
    }
    cube(1.9, 1, 0, alpha: 0.75, arrow: true);
  }

  /// Grade 4x4 com dois caminhos ligando pares de pontos.
  void _trama(Canvas c) {
    const o = 20.0, step = 20.0;
    Offset at(int x, int y) => Offset(o + x * step, o + y * step);
    for (var y = 0; y < 4; y++) {
      for (var x = 0; x < 4; x++) {
        c.drawCircle(at(x, y), 2, _fill(muted));
      }
    }
    void path(List<(int, int)> cells, Color col) {
      final p = Path()..moveTo(at(cells[0].$1, cells[0].$2).dx, at(cells[0].$1, cells[0].$2).dy);
      for (final e in cells.skip(1)) {
        final q = at(e.$1, e.$2);
        p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p, _stroke(col, 7));
      c.drawCircle(at(cells.first.$1, cells.first.$2), 7, _fill(col));
      c.drawCircle(at(cells.last.$1, cells.last.$2), 7, _fill(col));
    }

    path([(0, 0), (0, 1), (0, 2), (1, 2), (2, 2)], color);
    path([(1, 0), (2, 0), (3, 0), (3, 1), (3, 2), (3, 3)], _orange);
    path([(0, 3), (1, 3), (2, 3)], _green);
  }

  /// Blocos com setas; um deles saindo da grade.
  void _saida(Canvas c) {
    const size = 20.0, gap = 4.0, ox = 14.0, oy = 18.0;
    void block(double x, double y, int dir, Color col, {double alpha = 1}) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, size, size), const Radius.circular(5));
      c.drawRRect(r, _fill(col.withValues(alpha: alpha)));
      final center = Offset(x + size / 2, y + size / 2);
      c.save();
      c.translate(center.dx, center.dy);
      c.rotate(dir * pi / 2);
      final a = Path()
        ..moveTo(-5, 3)
        ..lineTo(0, -4)
        ..lineTo(5, 3);
      c.drawPath(a, _stroke(ink.withValues(alpha: alpha), 2.5));
      c.restore();
    }

    double px(int i) => ox + i * (size + gap);
    double py(int i) => oy + i * (size + gap);
    block(px(0), py(0), 1, color);
    block(px(1), py(0), 0, color);
    block(px(0), py(1), 3, color);
    block(px(1), py(1), 2, _pink);
    block(px(0), py(2), 1, color);
    block(px(1), py(2), 1, color);
    // Bloco saindo para a direita, com rastro.
    c.drawLine(
      Offset(px(2) - 1, py(1) + size / 2),
      Offset(px(2) + 6, py(1) + size / 2),
      _stroke(muted, 3),
    );
    block(px(2) + 10, py(1), 1, color, alpha: 0.55);
  }

  /// Pranchas presas por pinos; uma caindo.
  void _pinos(Canvas c) {
    final plank = available ? color : color.withValues(alpha: 0.8);
    void bar(Offset a, Offset b, Color col) => c.drawLine(a, b, _stroke(col, 10));
    void pin(Offset p) {
      c.drawCircle(p, 6, _fill(ink));
      c.drawCircle(p, 6, _stroke(muted.withValues(alpha: 0.6), 2));
      c.drawCircle(p, 2.5, _fill(_pink));
    }

    bar(const Offset(22, 28), const Offset(78, 28), plank);
    pin(const Offset(30, 28));
    pin(const Offset(70, 28));
    bar(const Offset(22, 50), const Offset(64, 50), _orange);
    pin(const Offset(30, 50));
    // Prancha solta, girando para baixo.
    c.save();
    c.translate(54, 72);
    c.rotate(0.45);
    c.drawLine(
      const Offset(-22, 0),
      const Offset(22, 0),
      _stroke(_blue.withValues(alpha: 0.7), 10),
    );
    c.restore();
  }

  /// Peças empilhadas em duas camadas.
  void _pilha(Canvas c) {
    void tile(double x, double y, Color mark, {bool top = false}) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 26, 32), const Radius.circular(5));
      c.drawRRect(r.shift(const Offset(2, 3)), _fill(muted));
      c.drawRRect(r, _fill(ink));
      c.drawRRect(r, _stroke(top ? color : muted.withValues(alpha: 0.5), 2));
      c.drawCircle(Offset(x + 13, y + 16), 7, _fill(mark));
    }

    tile(16, 18, _orange);
    tile(44, 18, _blue);
    tile(16, 50, _green);
    tile(44, 50, _orange);
    tile(30, 34, color, top: true);
    tile(58, 36, _green, top: true);
  }

  /// Grade 3x3 com números e um total.
  void _soma(Canvas c) {
    const ox = 14.0, o = 20.0, cell = 18.0;
    const values = [
      [2, 7, null],
      [null, 5, 1],
      [4, null, 6],
    ];
    for (var y = 0; y < 3; y++) {
      for (var x = 0; x < 3; x++) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(ox + x * (cell + 3), o + y * (cell + 3), cell, cell),
          const Radius.circular(4),
        );
        final v = values[y][x];
        c.drawRRect(r, _fill(v == null ? muted : ink));
        if (v != null) _text(c, '$v', r.center, 11, color);
      }
    }
    // Totais à direita.
    for (var y = 0; y < 3; y++) {
      _text(
        c,
        ['12', '9', '15'][y],
        Offset(ox + 3 * (cell + 3) + 9, o + y * (cell + 3) + cell / 2),
        10,
        _orange,
      );
    }
  }

  /// Grade 4x4 com blocos marcados e alguns símbolos.
  void _quadra(Canvas c) {
    const o = 16.0, cell = 17.0;
    const values = [
      [1, null, 3, null],
      [null, 4, null, 2],
      [2, null, 4, null],
      [null, 3, null, 1],
    ];
    for (var y = 0; y < 4; y++) {
      for (var x = 0; x < 4; x++) {
        final r = Rect.fromLTWH(o + x * cell, o + y * cell, cell, cell);
        final v = values[y][x];
        c.drawRect(r.deflate(1), _fill(v == null ? muted.withValues(alpha: 0.5) : ink));
        if (v != null) _text(c, '$v', r.center, 11, y == 1 && x == 1 ? _orange : color);
      }
    }
    c.drawRect(Rect.fromLTWH(o, o, cell * 4, cell * 4), _stroke(color, 2.5));
    c.drawLine(
      const Offset(o + cell * 2, o),
      const Offset(o + cell * 2, o + cell * 4),
      _stroke(color, 2.5),
    );
    c.drawLine(
      const Offset(o, o + cell * 2),
      const Offset(o + cell * 4, o + cell * 2),
      _stroke(color, 2.5),
    );
  }

  /// Duas peças iguais se juntando numa maior.
  void _funde(Canvas c) {
    void tile(Rect r, String t, Color col, {double alpha = 1}) {
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        _fill(col.withValues(alpha: alpha)),
      );
      _text(c, t, r.center, r.height * 0.5, ink.withValues(alpha: alpha));
    }

    tile(const Rect.fromLTWH(14, 18, 24, 24), '2', _orange, alpha: 0.5);
    tile(const Rect.fromLTWH(40, 18, 24, 24), '2', _orange);
    c.drawLine(const Offset(70, 30), const Offset(84, 30), _stroke(muted, 3));
    tile(const Rect.fromLTWH(24, 50, 34, 34), '4', color);
    tile(const Rect.fromLTWH(62, 58, 22, 22), '1', _blue, alpha: 0.7);
  }

  /// Colunas presas no teto e um bloco subindo para juntar com o igual.
  void _sobe(Canvas c) {
    void tile(double x, double y, String t, Color col, {double alpha = 1}) {
      final r = Rect.fromLTWH(x, y, 20, 20);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        _fill(col.withValues(alpha: alpha)),
      );
      _text(c, t, r.center, 10, ink.withValues(alpha: alpha));
    }

    c.drawLine(const Offset(12, 14), const Offset(88, 14), _stroke(muted, 3));
    tile(16, 18, '8', _blue);
    tile(40, 18, '4', _green);
    tile(64, 18, '2', _orange);
    tile(16, 40, '2', _pink);
    tile(40, 40, '8', color);
    // O bloco 8 subindo para encostar no 8.
    tile(40, 72, '8', color, alpha: 0.55);
    c.drawLine(const Offset(50, 68), const Offset(50, 63), _stroke(color, 3));
  }

  /// Grade com uma linha quase completa e a peça que falta.
  void _encaixe(Canvas c) {
    const o = 16.0, cell = 13.0;
    const filled = {
      (0, 0),
      (1, 0),
      (0, 1),
      (4, 1),
      (5, 1),
      (0, 2),
      (1, 2),
      (2, 2),
      (5, 2),
      (0, 3),
      (1, 3),
      (2, 3),
      (3, 3),
      (4, 3),
      (5, 3),
      (3, 4),
      (4, 4),
    };
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 6; x++) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(o + x * cell, o + y * cell, cell - 2, cell - 2),
          const Radius.circular(3),
        );
        final on = filled.contains((x, y));
        c.drawRRect(
          r,
          _fill(on ? (y == 3 ? color : [_orange, _green, _pink][(x + y) % 3]) : muted),
        );
      }
    }
    // Peça em "L" chegando.
    for (final (x, y) in const [(0, 0), (0, 1), (1, 1)]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(58 + x * cell, 72 + y * 0 + y * cell - 8, cell - 2, cell - 2),
          const Radius.circular(3),
        ),
        _fill(_pink.withValues(alpha: 0.8)),
      );
    }
  }

  void _text(Canvas c, String t, Offset center, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(fontSize: size, color: col, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.id != id || old.color != color || old.muted != muted || old.ink != ink;
}

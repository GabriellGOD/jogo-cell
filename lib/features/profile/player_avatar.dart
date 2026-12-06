import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/rewards/avatars.dart';

/// Símbolos vetoriais da coleção (da fonte de ícones que o app já usa).
const Map<String, IconData> _symbols = {
  'bolt': Icons.bolt_rounded,
  'heart': Icons.favorite_rounded,
  'smile': Icons.sentiment_very_satisfied_rounded,
  'psychology': Icons.psychology_rounded,
  'pets': Icons.pets_rounded,
  'music': Icons.music_note_rounded,
  'spa': Icons.spa_rounded,
  'bug': Icons.bug_report_rounded,
  'science': Icons.science_rounded,
  'auto_awesome': Icons.auto_awesome_rounded,
  'diamond': Icons.diamond_rounded,
  'shield': Icons.shield_rounded,
  'rocket_launch': Icons.rocket_launch_rounded,
  'extension': Icons.extension_rounded,
  'hub': Icons.hub_rounded,
  'all_inclusive': Icons.all_inclusive_rounded,
  'waves': Icons.waves_rounded,
  'flare': Icons.flare_rounded,
  'military_tech': Icons.military_tech_rounded,
  'workspace_premium': Icons.workspace_premium_rounded,
  'local_fire_department': Icons.local_fire_department_rounded,
  'timer': Icons.timer_rounded,
  'calendar': Icons.event_available_rounded,
  'explore': Icons.explore_rounded,
};

/// Ícone de perfil desenhado (círculo com fundo em gradiente).
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.avatar, this.size = 40, this.ring});

  final AvatarDef avatar;
  final double size;

  /// Cor do anel em volta (ex.: destacar "você" no ranking).
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final c = [for (final v in avatar.colors) Color(v)];
    final Widget inner = switch (avatar.kind) {
      AvatarKind.emoji => Center(
        child: Text(
          avatar.glyph,
          style: TextStyle(fontSize: size * 0.56, height: 1.15),
          textScaler: TextScaler.noScaling,
        ),
      ),
      AvatarKind.symbol => Center(
        child: Icon(
          _symbols[avatar.glyph] ?? Icons.star_rounded,
          size: size * 0.6,
          color: Colors.white,
        ),
      ),
      AvatarKind.art => CustomPaint(painter: _ArtPainter(avatar.glyph, c)),
    };
    return Container(
      width: size,
      height: size,
      padding: ring == null ? null : EdgeInsets.all(max(2, size * 0.05)),
      decoration: ring == null ? null : BoxDecoration(shape: BoxShape.circle, color: ring),
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: c,
            ),
          ),
          child: SizedBox.expand(child: inner),
        ),
      ),
    );
  }
}

/// Desenhos geométricos da coleção (sem arquivos de imagem).
class _ArtPainter extends CustomPainter {
  _ArtPainter(this.name, this.colors);
  final String name;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = Offset(w / 2, w / 2);
    final white = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final soft = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round;
    switch (name) {
      case 'rings':
        for (var i = 1; i <= 3; i++) {
          canvas.drawCircle(c, w * 0.12 * i, stroke..strokeWidth = w * 0.05);
        }
      case 'stripes':
        for (var i = -4; i <= 4; i++) {
          final x = w / 2 + i * w * 0.16;
          canvas.drawLine(
            Offset(x - w * 0.5, w),
            Offset(x + w * 0.5, 0),
            i.isEven
                ? stroke
                : (Paint()
                    ..color = soft.color
                    ..strokeWidth = w * 0.07),
          );
        }
      case 'checker':
        final s = w / 5;
        for (var y = 0; y < 5; y++) {
          for (var x = 0; x < 5; x++) {
            if ((x + y).isEven) canvas.drawRect(Rect.fromLTWH(x * s, y * s, s, s), soft);
          }
        }
        canvas.drawRect(Rect.fromCenter(center: c, width: s, height: s), white);
      case 'dots':
        for (var y = 0; y < 4; y++) {
          for (var x = 0; x < 4; x++) {
            canvas.drawCircle(
              Offset((x + 0.5) * w / 4, (y + 0.5) * w / 4),
              w * (0.04 + 0.015 * ((x + y) % 3)),
              (x + y).isEven ? white : soft,
            );
          }
        }
      case 'waves':
        for (var k = 0; k < 4; k++) {
          final path = Path();
          final y0 = w * (0.25 + 0.17 * k);
          path.moveTo(0, y0);
          for (var x = 0.0; x <= w; x += w / 24) {
            path.lineTo(x, y0 + sin(x / w * pi * 4) * w * 0.05);
          }
          canvas.drawPath(
            path,
            (k.isEven
                  ? stroke
                  : (Paint()
                      ..color = soft.color
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = w * 0.06))
              ..strokeWidth = w * 0.05,
          );
        }
      case 'triangles':
        for (var i = 0; i < 3; i++) {
          final s = w * (0.62 - 0.18 * i);
          final p = Path()
            ..moveTo(c.dx, c.dy - s * 0.58)
            ..lineTo(c.dx + s * 0.5, c.dy + s * 0.29)
            ..lineTo(c.dx - s * 0.5, c.dy + s * 0.29)
            ..close();
          canvas.drawPath(p, i.isEven ? soft : white);
        }
      case 'sunburst':
        for (var i = 0; i < 12; i++) {
          final a = i * pi / 6;
          canvas.drawLine(
            c + Offset(cos(a), sin(a)) * w * 0.2,
            c + Offset(cos(a), sin(a)) * w * 0.45,
            i.isEven
                ? stroke
                : (Paint()
                    ..color = soft.color
                    ..strokeWidth = w * 0.05),
          );
        }
        canvas.drawCircle(c, w * 0.15, white);
      case 'diamond':
        for (var i = 0; i < 3; i++) {
          final r = w * (0.4 - 0.12 * i);
          final p = Path()
            ..moveTo(c.dx, c.dy - r)
            ..lineTo(c.dx + r, c.dy)
            ..lineTo(c.dx, c.dy + r)
            ..lineTo(c.dx - r, c.dy)
            ..close();
          canvas.drawPath(
            p,
            i.isOdd ? soft : white
              ..color = Colors.white.withValues(alpha: 0.9 - 0.25 * i),
          );
        }
      case 'maze':
        final s = w / 6;
        final segs = [
          [1, 1, 5, 1],
          [1, 1, 1, 5],
          [1, 5, 4, 5],
          [5, 1, 5, 4],
          [2, 2, 4, 2],
          [2, 2, 2, 4],
          [4, 2, 4, 4],
          [3, 3, 3, 5],
          [2, 4, 3, 4],
        ];
        final p = stroke..strokeWidth = w * 0.05;
        for (final g in segs) {
          canvas.drawLine(Offset(g[0] * s, g[1] * s), Offset(g[2] * s, g[3] * s), p);
        }
      case 'cube':
        final r = w * 0.32;
        Offset pt(double a) => c + Offset(cos(a), sin(a)) * r;
        final top = Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(pt(-5 * pi / 6).dx, pt(-5 * pi / 6).dy)
          ..lineTo(pt(-pi / 2).dx, pt(-pi / 2).dy)
          ..lineTo(pt(-pi / 6).dx, pt(-pi / 6).dy)
          ..close();
        final left = Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(pt(-5 * pi / 6).dx, pt(-5 * pi / 6).dy)
          ..lineTo(pt(5 * pi / 6).dx, pt(5 * pi / 6).dy)
          ..lineTo(pt(pi / 2).dx, pt(pi / 2).dy)
          ..close();
        canvas.drawPath(top, white);
        canvas.drawPath(left, soft);
      case 'spiral':
        final path = Path()..moveTo(c.dx, c.dy);
        for (var t = 0.0; t < pi * 6; t += 0.15) {
          final r = w * 0.022 * t;
          path.lineTo(c.dx + cos(t) * r, c.dy + sin(t) * r);
        }
        canvas.drawPath(path, stroke..strokeWidth = w * 0.05);
      case 'pixel':
        // Carinha em pixels 7×7.
        const rows = ['0011100', '0111110', '1101011', '1111111', '1011101', '0100010', '0011100'];
        final s = w * 0.7 / 7;
        final o = w * 0.15;
        for (var y = 0; y < 7; y++) {
          for (var x = 0; x < 7; x++) {
            if (rows[y][x] == '1') {
              canvas.drawRect(Rect.fromLTWH(o + x * s, o + y * s, s * 0.92, s * 0.92), white);
            }
          }
        }
      default:
        canvas.drawCircle(c, w * 0.25, white);
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.name != name;
}

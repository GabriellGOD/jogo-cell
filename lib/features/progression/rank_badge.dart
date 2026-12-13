import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../profile/reward_texts.dart';
import 'progression_texts.dart';
import 'ranks_screen.dart';

/// Cores dos grupos de patente: bronze, prata, ouro, esmeralda, safira, massivo.
const rankFamilyColors = [
  Color(0xFFB0794A),
  Color(0xFF8E9AA6),
  Color(0xFFD4A62A),
  Color(0xFF2E9E7A),
  Color(0xFF3B6FD8),
  Color(0xFF8E5BD8),
];

/// Insígnia da patente: escudo na cor do grupo, pontos para o nome dentro
/// do grupo e divisas para o grau (I, II, III). A final tem uma estrela.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 40, this.locked = false});

  final RankDef rank;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rankLabel(context, rank),
      child: CustomPaint(size: Size(size, size * 1.15), painter: _BadgePainter(rank, locked)),
    );
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.rank, this.locked);
  final RankDef rank;
  final bool locked;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final base = locked ? const Color(0xFFB8BCC2) : rankFamilyColors[rank.family];
    final shield = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.16)
      ..lineTo(w * 0.92, h * 0.62)
      ..quadraticBezierTo(w * 0.8, h * 0.86, w * 0.5, h)
      ..quadraticBezierTo(w * 0.2, h * 0.86, w * 0.08, h * 0.62)
      ..lineTo(0, h * 0.16)
      ..close();
    canvas.drawPath(
      shield,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(base, Colors.white, 0.25)!, base],
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1, w * 0.05)
        ..color = Color.lerp(base, Colors.black, 0.25)!,
    );
    final ink = Paint()
      ..color = Colors.white.withValues(alpha: locked ? 0.7 : 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, w * 0.08)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (rank.isFinal) {
      final star = Path();
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? w * 0.3 : w * 0.13;
        final a = -pi / 2 + i * pi / 5;
        final p = Offset(w * 0.5 + r * cos(a), h * 0.5 + r * sin(a));
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(star..close(), Paint()..color = ink.color);
      return;
    }
    // Pontos: posição do nome dentro do grupo (1 a 5).
    final dots = rank.nameIndex % 5 + 1;
    final dr = w * 0.045;
    for (var i = 0; i < dots; i++) {
      final x = w * 0.5 + (i - (dots - 1) / 2) * dr * 3;
      canvas.drawCircle(Offset(x, h * 0.25), dr, Paint()..color = ink.color);
    }
    // Divisas: grau I, II ou III.
    for (var i = 0; i <= rank.grade; i++) {
      final y = h * (0.45 + i * 0.14);
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.28, y)
          ..lineTo(w * 0.5, y + h * 0.1)
          ..lineTo(w * 0.72, y),
        ink,
      );
    }
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.rank.index != rank.index || old.locked != locked;
}

/// Insígnia, nome da patente, nível e barra de XP. Toque abre as patentes.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = ServicesScope.of(context).progression;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final lv = p.level;
        final prog = p.levelProgress;
        final max = lv >= maxLevel;
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const RanksScreen())),
            child: Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Row(
                children: [
                  RankBadge(rank: p.rank, size: compact ? 36 : 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rankLabel(context, p.rank), style: theme.textTheme.titleMedium),
                        Text(max ? l.levelMax : l.levelLabel(lv), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: prog.needed == 0 ? 1 : prog.into / prog.needed,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          max
                              ? groupedNumber(context, p.xp)
                              : l.xpProgress(
                                  groupedNumber(context, prog.into),
                                  groupedNumber(context, prog.needed),
                                ),
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import 'progression_texts.dart';
import 'rank_badge.dart';

/// Todas as patentes, com o nível de cada uma, e como ganhar XP.
class RanksScreen extends StatelessWidget {
  const RanksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = ServicesScope.of(context).progression;
    final current = p.rank;
    final next = nextRank(current);
    return Scaffold(
      appBar: AppBar(title: Text(l.ranksTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const LevelCard(),
          if (next != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(
                l.nextRankAt(rankLabel(context, next), next.minLevel),
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          Text(l.xpHowTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final t in [
            l.xpHowStages,
            l.xpHowDaily,
            l.xpHowPlays,
            l.xpHowAchievements,
            l.xpHowCalendar,
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('• $t', style: theme.textTheme.bodyMedium),
            ),
          const SizedBox(height: 16),
          for (final r in allRanks)
            ListTile(
              dense: true,
              selected: r.index == current.index,
              leading: RankBadge(rank: r, size: 28, locked: r.index > current.index),
              title: Text(rankLabel(context, r)),
              subtitle: Text(l.levelLabel(r.minLevel)),
              trailing: r.index == 0 ? null : Text(l.rankPrize(r.diamonds)),
            ),
        ],
      ),
    );
  }
}

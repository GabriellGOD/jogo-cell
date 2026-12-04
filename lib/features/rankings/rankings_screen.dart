import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../../games/catalog.dart';
import '../common.dart';

class RankingsScreen extends StatefulWidget {
  const RankingsScreen({super.key});

  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  LeaderboardPeriod _period = LeaderboardPeriod.weekly;
  String? _gameId;

  String _periodLabel(AppLocalizations l, LeaderboardPeriod p) => switch (p) {
        LeaderboardPeriod.daily => l.periodDaily,
        LeaderboardPeriod.weekly => l.periodWeekly,
        LeaderboardPeriod.monthly => l.periodMonthly,
        LeaderboardPeriod.allTime => l.periodAllTime,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final boards = ServicesScope.of(context).leaderboards;
    return Scaffold(
      appBar: AppBar(title: Text(l.rankingsTitle)),
      body: ListenableBuilder(
        listenable: boards,
        builder: (context, _) {
          final entries = boards.query(LeaderboardQuery(period: _period, gameId: _gameId));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!boards.isOnline) ...[
                InfoBanner(text: l.rankingsOfflineBanner, icon: Icons.cloud_off_outlined),
                const SizedBox(height: 16),
              ],
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in LeaderboardPeriod.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(_periodLabel(l, p)),
                          selected: _period == p,
                          onSelected: (_) => setState(() => _period = p),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              DropdownButton<String?>(
                value: _gameId,
                isExpanded: true,
                onChanged: (v) => setState(() => _gameId = v),
                items: [
                  DropdownMenuItem(value: null, child: Text(l.rankingsAllGames)),
                  for (final g in gameCatalog)
                    DropdownMenuItem(value: g.manifest.id, child: Text(g.name(context))),
                ],
              ),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                EmptyState(icon: Icons.emoji_events_outlined, text: l.rankingsEmpty)
              else
                for (final e in entries)
                  ListTile(
                    leading: CircleAvatar(child: Text('${e.rank}')),
                    title: Text(e.nickname),
                    subtitle: Text(
                        '${gameById(e.result.gameId)?.name(context) ?? e.result.gameId}'
                        ' · ${l.movesCount(e.result.moves)}'),
                    trailing: Text(l.pointsCount(e.result.score),
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
            ],
          );
        },
      ),
    );
  }
}

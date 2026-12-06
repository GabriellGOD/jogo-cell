import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/demo/demo_rankings.dart';
import '../../core/games/game_module.dart';
import '../../core/rewards/pars.dart';
import '../../core/scoring/race_time.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../../games/catalog.dart';
import '../common.dart';
import '../profile/player_avatar.dart';
import '../profile/reward_texts.dart';
import 'competition.dart';

/// Rankings: demonstração (jogadores fictícios, provisório) e os
/// resultados reais deste aparelho, sempre em abas separadas.
class RankingsScreen extends StatelessWidget {
  const RankingsScreen({super.key, this.initialGameId});

  /// Jogo já selecionado ao abrir (vindo da página de um jogo).
  final String? initialGameId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.rankingsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l.rankingsTabDemo),
              Tab(text: l.rankingsTabMine),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _DemoTab(initialGameId: initialGameId),
            const _MineTab(),
          ],
        ),
      ),
    );
  }
}

class _DemoTab extends StatefulWidget {
  const _DemoTab({this.initialGameId});
  final String? initialGameId;

  @override
  State<_DemoTab> createState() => _DemoTabState();
}

class _DemoTabState extends State<_DemoTab> with AutomaticKeepAliveClientMixin {
  late String _gameId = widget.initialGameId ?? gameCatalog.first.manifest.id;
  DemoBoardKind _kind = DemoBoardKind.daily;
  String? _size;

  @override
  bool get wantKeepAlive => true;

  GameModule get _game => gameById(_gameId) ?? gameCatalog.first;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ServicesScope.of(context);
    final scoreGame = _game is ScoreGameModule ? _game as ScoreGameModule : null;
    final size = scoreGame == null ? null : (_size ?? scoreGame.defaultSize);
    return ListenableBuilder(
      listenable: Listenable.merge([s.leaderboards, s.rewards]),
      builder: (context, _) {
        final st = standingFor(s, _gameId, _kind, size: size);
        final me = s.identity.profile.nickname ?? l.rankingsYou;
        final rows = <Widget>[];
        var placed = st.mine == null;
        const shown = 50;
        for (var i = 0; i < st.board.entries.length && i < shown; i++) {
          if (!placed && st.rank == i + 1) {
            rows.add(_MeRow(rank: i + 1, name: me, value: st.mine!, byTime: st.byTime));
            placed = true;
          }
          final e = st.board.entries[i];
          rows.add(
            _DemoRow(rank: placed && st.mine != null ? i + 2 : i + 1, entry: e, byTime: st.byTime),
          );
        }
        if (!placed) {
          if (st.rank! > shown + 1) rows.add(const Center(child: Text('⋯')));
          rows.add(_MeRow(rank: st.rank!, name: me, value: st.mine!, byTime: st.byTime));
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            InfoBanner(text: l.rankingsDemoBanner, icon: Icons.groups_outlined),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: _gameId,
              isExpanded: true,
              onChanged: (v) => setState(() {
                _gameId = v!;
                _size = null;
              }),
              items: [
                for (final g in gameCatalog)
                  DropdownMenuItem(value: g.manifest.id, child: Text(g.name(context))),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<DemoBoardKind>(
              segments: [
                ButtonSegment(
                  value: DemoBoardKind.daily,
                  icon: const Icon(Icons.today_rounded),
                  label: Text(l.rankingsDailyBoard),
                ),
                ButtonSegment(
                  value: DemoBoardKind.records,
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: Text(l.rankingsRecordsBoard),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (v) => setState(() => _kind = v.first),
            ),
            if (scoreGame != null && _kind == DemoBoardKind.records) ...[
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final o in scoreGame.sizes)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(o.label(context)),
                          selected: size == o.id,
                          onSelected: (_) => setState(() => _size = o.id),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              st.byTime ? l.rankingsByTime : l.rankingsByScore,
              style: theme.textTheme.titleMedium,
            ),
            if (_kind == DemoBoardKind.records && !scoreGameIds.contains(_gameId))
              Text(l.rankingsEndlessNote, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    PlayerAvatar(avatar: avatarById(s.rewards.avatarId), size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (st.mine == null)
                            Text(l.rankingsNotPlayed, style: theme.textTheme.bodyMedium),
                          StandingLines(standing: st),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...rows,
          ],
        );
      },
    );
  }
}

class _DemoRow extends StatelessWidget {
  const _DemoRow({required this.rank, required this.entry, required this.byTime});
  final int rank;
  final DemoEntry entry;
  final bool byTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medal = rank <= 3
        ? [const Color(0xFFE0A100), const Color(0xFF8E9AA6), const Color(0xFFB0703C)][rank - 1]
        : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: medal,
                fontWeight: medal == null ? null : FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PlayerAvatar(avatar: avatarById(entry.player.avatarId), size: 36),
        ],
      ),
      title: Text(entry.player.nickname),
      trailing: Text(
        formatBoardValue(context, entry.value, byTime),
        style: theme.textTheme.titleSmall,
      ),
    );
  }
}

class _MeRow extends StatelessWidget {
  const _MeRow({required this.rank, required this.name, required this.value, required this.byTime});
  final int rank;
  final String name;
  final int value;
  final bool byTime;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ServicesScope.of(context);
    final title = s.rewards.titleId;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(end: 12),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              child: Text('$rank', textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
            ),
            const SizedBox(width: 8),
            PlayerAvatar(
              avatar: avatarById(s.rewards.avatarId),
              size: 36,
              ring: theme.colorScheme.primary,
            ),
          ],
        ),
        title: Text(
          '$name (${l.rankingsYou})',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: title == null ? null : Text(titleText(context, title)),
        trailing: Text(formatBoardValue(context, value, byTime), style: theme.textTheme.titleSmall),
      ),
    );
  }
}

/// Resultados reais deste aparelho (como antes, com tempo em ms).
class _MineTab extends StatefulWidget {
  const _MineTab();

  @override
  State<_MineTab> createState() => _MineTabState();
}

class _MineTabState extends State<_MineTab> with AutomaticKeepAliveClientMixin {
  LeaderboardPeriod _period = LeaderboardPeriod.weekly;
  LeaderboardMetric _metric = LeaderboardMetric.score;
  String? _gameId;

  @override
  bool get wantKeepAlive => true;

  String _periodLabel(AppLocalizations l, LeaderboardPeriod p) => switch (p) {
    LeaderboardPeriod.daily => l.periodDaily,
    LeaderboardPeriod.weekly => l.periodWeekly,
    LeaderboardPeriod.monthly => l.periodMonthly,
    LeaderboardPeriod.allTime => l.periodAllTime,
  };

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final boards = ServicesScope.of(context).leaderboards;
    return ListenableBuilder(
      listenable: boards,
      builder: (context, _) {
        final entries = boards.query(
          LeaderboardQuery(period: _period, gameId: _gameId, metric: _metric),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
            SegmentedButton<LeaderboardMetric>(
              segments: [
                ButtonSegment(value: LeaderboardMetric.score, label: Text(l.rankingsByScore)),
                ButtonSegment(value: LeaderboardMetric.time, label: Text(l.rankingsByTime)),
              ],
              selected: {_metric},
              onSelectionChanged: (v) => setState(() => _metric = v.first),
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
                  title: Text(gameById(e.result.gameId)?.name(context) ?? e.result.gameId),
                  subtitle: Text(
                    '${e.result.mode.label(l)} · ${l.movesCount(e.result.moves)}'
                    ' · ${formatRaceTime(e.result.duration)}',
                  ),
                  trailing: Text(
                    _metric == LeaderboardMetric.time
                        ? formatRaceTime(e.result.duration)
                        : l.pointsCount(e.result.score),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
          ],
        );
      },
    );
  }
}

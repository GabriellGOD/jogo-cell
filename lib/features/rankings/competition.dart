import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/demo/demo_rankings.dart';
import '../../core/games/game_types.dart';
import '../../core/rewards/pars.dart';
import '../../core/scoring/race_time.dart';
import '../../core/scoring/score.dart';
import '../../core/services/leaderboard_service.dart';
import '../../core/services/services.dart';
import '../profile/reward_texts.dart';
import '../progression/progression_texts.dart';

/// Onde o melhor resultado REAL do jogador ficaria num quadro de
/// demonstração. Só compara: nada é misturado nem salvo.
class Standing {
  const Standing({required this.board, required this.mine, required this.byTime});

  final DemoBoard board;

  /// Melhor resultado real do jogador neste quadro (pontos ou ms).
  final int? mine;
  final bool byTime;

  int? get rank => mine == null ? null : board.rankOf(mine!);
  int get total => board.entries.length + (mine == null ? 0 : 1);
  DemoEntry? get target => board.nextTarget(mine);
}

/// Tamanho do quadro de recordes de um jogo de pontuação.
String? sizeOf(String? variant) => variant?.split(':').last;

/// Melhor resultado real do jogador para um quadro.
int? myBest(LeaderboardService boards, String gameId, DemoBoardKind kind, {String? size}) {
  final byTime = kind == DemoBoardKind.daily && hasTimeBoard(gameId);
  final List<GameResult> list;
  if (kind == DemoBoardKind.daily) {
    list = [
      for (final e in boards.query(
        LeaderboardQuery(
          period: LeaderboardPeriod.daily,
          gameId: gameId,
          mode: GameMode.daily,
          metric: byTime ? LeaderboardMetric.time : LeaderboardMetric.score,
        ),
        limit: 1,
      ))
        e.result,
    ];
  } else if (scoreGameIds.contains(gameId)) {
    list = [
      for (final e in boards.query(
        LeaderboardQuery(period: LeaderboardPeriod.allTime, gameId: gameId),
        limit: 500,
      ))
        if (e.result.mode != GameMode.daily && sizeOf(e.result.variant) == size) e.result,
    ];
  } else {
    list = [
      for (final e in boards.query(
        LeaderboardQuery(period: LeaderboardPeriod.allTime, gameId: gameId, mode: GameMode.endless),
        limit: 500,
      ))
        if (e.result.variant == null) e.result,
    ];
  }
  if (list.isEmpty) return null;
  return byTime ? list.first.durationMs : list.first.score;
}

Standing standingFor(Services s, String gameId, DemoBoardKind kind, {String? size, DateTime? now}) {
  final when = now ?? DateTime.now();
  final variant = kind == DemoBoardKind.daily
      ? (scoreGameIds.contains(gameId) ? '${dailySizes[gameId]}' : null)
      : size;
  final board = demoBoard(gameId: gameId, kind: kind, variant: variant, now: when);
  final mine = myBest(s.leaderboards, gameId, kind, size: size);
  return Standing(board: board, mine: (mine ?? 0) > 0 ? mine : null, byTime: board.byTime);
}

String formatBoardValue(BuildContext context, int v, bool byTime) => byTime
    ? formatRaceMs(v)
    : context.l10n.pointsCount(v).replaceFirst('$v', groupedNumber(context, v));

/// "Sua posição: #12 de 87" e "Próxima meta: passar Fulano (1:23.456)".
class StandingLines extends StatelessWidget {
  const StandingLines({super.key, required this.standing, this.compact = false});

  final Standing standing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final st = standing;
    final t = st.target;
    final goal = st.mine == null
        ? (t == null ? null : l.goalEnter(formatBoardValue(context, t.value, st.byTime)))
        : t == null
        ? l.goalTop
        : l.goalNext(t.player.nickname, formatBoardValue(context, t.value, st.byTime));
    return Column(
      crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (st.mine != null)
          Text(
            compact ? l.demoRankShort(st.rank!) : l.rankingsPosition(st.rank!, st.total),
            style: theme.textTheme.titleSmall,
            textAlign: compact ? TextAlign.center : TextAlign.start,
          ),
        if (goal != null)
          Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(Icons.flag_rounded, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(goal, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ),
            ],
          ),
      ],
    );
  }
}

/// Cartão "Competição" na página de um jogo: recorde, posição no ranking
/// de demonstração e a próxima meta, para o desafio de hoje e os recordes.
class CompeteCard extends StatelessWidget {
  const CompeteCard({super.key, required this.gameId, this.size, required this.onOpen});

  final String gameId;

  /// Tamanho escolhido (jogos de pontuação).
  final String? size;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ServicesScope.of(context);
    return ListenableBuilder(
      listenable: s.leaderboards,
      builder: (context, _) {
        Widget row(DemoBoardKind kind, IconData icon, String label) {
          final st = standingFor(s, gameId, kind, size: size);
          final mine = st.mine;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.labelLarge),
                      if (mine != null)
                        Text(
                          st.byTime
                              ? l.yourBestTime(formatBoardValue(context, mine, true))
                              : l.yourRecord(formatBoardValue(context, mine, false)),
                          style: theme.textTheme.bodyMedium,
                        ),
                      StandingLines(standing: st),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(l.competeTitle, style: theme.textTheme.titleMedium)),
                      Text(l.rankingsTabDemo, style: theme.textTheme.labelSmall),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  row(DemoBoardKind.daily, Icons.today_rounded, l.rankingsDailyBoard),
                  row(
                    DemoBoardKind.records,
                    Icons.emoji_events_outlined,
                    scoreGameIds.contains(gameId) ? l.rankingsRecordsBoard : l.rankingsEndlessNote,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Faixa extra no resultado de uma partida: prêmios, conquistas novas e
/// a próxima meta no ranking de demonstração.
class ResultExtras extends StatelessWidget {
  const ResultExtras({super.key, required this.result, this.rewards});

  final GameResult result;
  final ResultRewards? rewards;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final s = ServicesScope.of(context);
    final r = rewards;
    final kind = switch (result.mode) {
      GameMode.daily => DemoBoardKind.daily,
      GameMode.endless when result.variant == null => DemoBoardKind.records,
      GameMode.endless when scoreGameIds.contains(result.gameId) => DemoBoardKind.records,
      _ => null,
    };
    final st = kind == null
        ? null
        : standingFor(s, result.gameId, kind, size: sizeOf(result.variant));
    final gain = r?.gain;
    final lines = <Widget>[
      if (gain != null && gain.xp > 0)
        Text(
          l.xpGained(gain.xp),
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
        ),
      if (gain != null)
        for (final t in gainLines(context, gain))
          Text(t, style: theme.textTheme.titleSmall, textAlign: TextAlign.center),
      if (r != null && r.recordDiamonds > 0) Text(l.bonusRecord(r.recordDiamonds)),
      if (r != null && r.milestoneDiamonds > 0)
        Text(l.bonusMilestone(r.milestoneDiamonds, r.milestoneStage ?? 0)),
      if (r != null)
        for (final a in r.unlocked.take(3))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.military_tech_rounded, size: 18, color: tierColor(a.tier)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l.achUnlocked(achievementName(context, a, s.rewards.context)),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
      if (r != null && r.unlocked.isNotEmpty)
        Text(l.achClaimInProfile, style: theme.textTheme.bodySmall),
      if (st != null && st.mine != null) StandingLines(standing: st, compact: true),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          for (final w in lines) Padding(padding: const EdgeInsets.only(top: 4), child: w),
        ],
      ),
    );
  }
}

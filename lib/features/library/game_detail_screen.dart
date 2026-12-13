import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../common.dart';
import '../game_art.dart';
import '../rankings/competition.dart';
import '../rankings/rankings_screen.dart';
import '../shop/daily_reward.dart';
import 'level_select_screen.dart';
import 'score_options.dart';

/// Página de um jogo: a trilha de fases e os modos infinito e diário.
/// Não há escolha de dificuldade: a trilha fica mais difícil conforme o
/// jogador avança, e o infinito sobe sozinho durante a corrida.
class GameDetailScreen extends StatelessWidget {
  const GameDetailScreen({super.key, required this.game});

  final GameModule game;

  void _play(BuildContext context, GameSession session) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (c) => game.buildPlay(c, session)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final progress = ServicesScope.of(context).progress;
    final id = game.manifest.id;
    final available = game.manifest.available;
    final modes = game.manifest.modes;
    return Scaffold(
      appBar: AppBar(title: Text(game.name(context))),
      body: ListenableBuilder(
        listenable: Listenable.merge([progress, ServicesScope.of(context).wallet]),
        builder: (context, _) {
          final done = progress.completedStages(id);
          final open = min(progress.highestOpenStage(id), game.manifest.levels);
          final color = game.manifest.color;
          final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
              ? Colors.white
              : Colors.black;
          final campaign = game is! ScoreGameModule && modes.contains(GameMode.campaign);
          // Prêmio do desafio diário deste jogo.
          final wallet = ServicesScope.read(context).wallet;
          final today = gameNow();
          final dailyNote = dailyRewardClaimed(wallet, id, today)
              ? l.dailyRewardDone
              : l.dailyRewardHint(dailyRewardAmount(wallet, id, today));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // Cabeçalho: desenho grande do jogo, nome e uma frase.
              Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    GameArt(game: game, size: 132),
                    const SizedBox(height: 12),
                    Text(
                      game.tagline(context),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              if (!available) ...[
                const SizedBox(height: 16),
                InfoBanner(text: l.gameInDevelopment, icon: Icons.construction),
              ],
              const SizedBox(height: 20),
              if (game case final ScoreGameModule sg)
                ScoreGameDetail(
                  game: sg,
                  dailyTile: _ModeTile(
                    icon: GameMode.daily.icon,
                    title: GameMode.daily.label(l),
                    subtitle: '${l.modeDailyHardDesc}\n$dailyNote',
                    color: color,
                    wide: true,
                    onTap: () => _play(
                      context,
                      const GameSession(mode: GameMode.daily, difficulty: dailyDifficulty),
                    ),
                  ),
                ),
              if (campaign) ...[
                // Botão principal, grande: continua de onde parou.
                SizedBox(
                  height: 64,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: onColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      textStyle: theme.textTheme.titleLarge,
                    ),
                    onPressed: available
                        ? () => _play(
                            context,
                            GameSession(
                              mode: GameMode.campaign,
                              difficulty: stageDifficulty(open),
                              level: stageLevel(open),
                            ),
                          )
                        : null,
                    icon: const Icon(Icons.play_arrow_rounded, size: 32),
                    label: Text(l.continueStage(open)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: done / game.manifest.levels,
                          minHeight: 6,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      l.trailProgress(done, game.manifest.levels),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                Align(
                  child: TextButton.icon(
                    onPressed: available
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => LevelSelectScreen(game: game)),
                          )
                        : null,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(l.allLevels),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // Outros modos: dois cartões grandes lado a lado.
              if (game is! ScoreGameModule)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, (mode, difficulty)) in [
                      (GameMode.endless, Difficulty.easy),
                      (GameMode.daily, dailyDifficulty),
                    ].indexed)
                      if (modes.contains(mode)) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(
                          child: _ModeTile(
                            icon: mode.icon,
                            title: mode.label(l),
                            subtitle: mode == GameMode.daily
                                ? '${mode.description(l)}\n$dailyNote'
                                : mode.description(l),
                            color: color,
                            onTap: available
                                ? () => _play(
                                    context,
                                    GameSession(mode: mode, difficulty: difficulty),
                                  )
                                : null,
                          ),
                        ),
                      ],
                  ],
                ),
              if (game case final HasExtraModes x)
                for (final m in x.extraModes) ...[
                  const SizedBox(height: 8),
                  ExtraModeCard(game: game, mode: m),
                ],
              const SizedBox(height: 12),
              CompeteCard(
                gameId: id,
                size: switch (game) {
                  final ScoreGameModule sg =>
                    sizeOf(ServicesScope.read(context).settings.gameVariant(id)) ?? sg.defaultSize,
                  _ => null,
                },
                onOpen: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => RankingsScreen(initialGameId: id))),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Cartão grande de um modo (ícone, nome e uma frase), fácil de tocar.
class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.wide = false,
    this.onTap,
  });

  /// Cartão largo: ícone ao lado do texto.
  final bool wide;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: wide
              ? Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Icon(icon, color: color, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(subtitle, style: theme.textTheme.bodySmall, maxLines: 3),
                        ],
                      ),
                    ),
                    Icon(Icons.play_circle_fill_rounded, size: 36, color: color),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Icon(icon, color: color, size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle, style: theme.textTheme.bodySmall, maxLines: 3),
                  ],
                ),
        ),
      ),
    );
  }
}

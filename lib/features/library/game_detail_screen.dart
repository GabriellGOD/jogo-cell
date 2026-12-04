import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';
import '../common.dart';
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
        listenable: progress,
        builder: (context, _) {
          final done = progress.completedStages(id);
          final open = progress.highestOpenStage(id);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  GameBadge(game: game, size: 64),
                  const SizedBox(width: 16),
                  Expanded(child: Text(game.tagline(context), style: theme.textTheme.bodyLarge)),
                ],
              ),
              if (!available) ...[
                const SizedBox(height: 16),
                InfoBanner(text: l.gameInDevelopment, icon: Icons.construction),
              ],
              const SizedBox(height: 24),
              if (game case final ScoreGameModule sg) ScoreGameDetail(game: sg),
              if (game is! ScoreGameModule && modes.contains(GameMode.campaign))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(GameMode.campaign.icon, color: theme.colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                GameMode.campaign.label(l),
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(GameMode.campaign.description(l), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: done / trailLength, minHeight: 6),
                        ),
                        const SizedBox(height: 6),
                        Text(l.trailProgress(done, trailLength), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 12),
                        FilledButton(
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
                          child: Text(l.continueStage(open)),
                        ),
                        TextButton(
                          onPressed: available
                              ? () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => LevelSelectScreen(game: game),
                                  ),
                                )
                              : null,
                          child: Text(l.allLevels),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final (mode, difficulty) in [
                (GameMode.endless, Difficulty.easy),
                (GameMode.daily, dailyDifficulty),
              ])
                if (game is! ScoreGameModule && modes.contains(mode)) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      enabled: available,
                      leading: Icon(mode.icon, color: theme.colorScheme.primary),
                      title: Text(mode.label(l)),
                      subtitle: Text(mode.description(l)),
                      trailing: const Icon(Icons.play_arrow_rounded),
                      onTap: () => _play(context, GameSession(mode: mode, difficulty: difficulty)),
                    ),
                  ),
                ],
              if (game case final HasExtraModes x)
                for (final m in x.extraModes) ...[
                  const SizedBox(height: 8),
                  ExtraModeCard(game: game, mode: m),
                ],
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';

/// Grade com as 50 fases de uma dificuldade.
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key, required this.game, required this.difficulty});

  final GameModule game;
  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final progress = ServicesScope.of(context).progress;
    final id = game.manifest.id;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('${game.name(context)} · ${difficulty.label(l)}')),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final open = progress.highestOpenLevel(id, difficulty);
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 72, mainAxisSpacing: 12, crossAxisSpacing: 12),
            itemCount: levelsPerDifficulty,
            itemBuilder: (context, i) {
              final n = i + 1;
              final record = progress.level(id, difficulty, n);
              final locked = n > open;
              return Semantics(
                button: true,
                label: locked ? '$n · ${l.levelLocked}' : '$n',
                child: Material(
                  color: record != null
                      ? scheme.primaryContainer
                      : locked ? scheme.surfaceContainerHighest : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: locked
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (c) => game.buildPlay(c, GameSession(
                                  mode: GameMode.campaign, difficulty: difficulty, level: n)),
                            )),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        locked
                            ? Icon(Icons.lock_outline, size: 18, color: scheme.outline)
                            : Text('$n', style: Theme.of(context).textTheme.titleMedium),
                        if (record != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var s = 0; s < 3; s++)
                                Icon(s < record.stars ? Icons.star : Icons.star_border,
                                    size: 12, color: scheme.primary),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

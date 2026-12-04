import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';

/// Grade com as 250 fases da trilha, separadas por um traço discreto a cada
/// mudança de dificuldade (sem nomes: a trilha é uma só).
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key, required this.game});

  final GameModule game;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final progress = ServicesScope.of(context).progress;
    final id = game.manifest.id;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(game.name(context))),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final open = progress.highestOpenStage(id);
          return CustomScrollView(
            slivers: [
              for (final d in Difficulty.values) ...[
                if (d.index > 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Divider(color: scheme.outlineVariant),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 72,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: levelsPerDifficulty,
                    itemBuilder: (context, i) {
                      final n = stageOf(d, i + 1);
                      final record = progress.level(id, d, i + 1);
                      final locked = n > open;
                      return _StageTile(
                        number: n,
                        stars: record?.stars,
                        locked: locked,
                        lockedLabel: l.levelLocked,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (c) => game.buildPlay(
                              c,
                              GameSession(mode: GameMode.campaign, difficulty: d, level: i + 1),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.number,
    required this.stars,
    required this.locked,
    required this.lockedLabel,
    required this.onTap,
  });

  final int number;
  final int? stars;
  final bool locked;
  final String lockedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: locked ? '$number · $lockedLabel' : '$number',
      child: Material(
        color: stars != null
            ? scheme.primaryContainer
            : locked
            ? scheme.surfaceContainerHighest
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: locked ? null : onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              locked
                  ? Icon(Icons.lock_outline, size: 18, color: scheme.outline)
                  : Text('$number', style: Theme.of(context).textTheme.titleMedium),
              if (stars != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var s = 0; s < 3; s++)
                      Icon(
                        s < stars! ? Icons.star : Icons.star_border,
                        size: 12,
                        color: scheme.primary,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

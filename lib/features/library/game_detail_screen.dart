import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/local/local_progress_service.dart';
import '../../core/services/services.dart';
import '../common.dart';
import 'level_select_screen.dart';

/// Escolha de modo e dificuldade de um jogo.
class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({super.key, required this.game, this.initialMode = GameMode.campaign});

  final GameModule game;
  final GameMode initialMode;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late GameMode _mode = widget.initialMode;

  void _open(Difficulty d) {
    final game = widget.game;
    if (_mode == GameMode.campaign) {
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => LevelSelectScreen(game: game, difficulty: d)));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (c) => game.buildPlay(c, GameSession(mode: _mode, difficulty: d)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final progress = ServicesScope.of(context).progress;
    final game = widget.game;
    final id = game.manifest.id;
    return Scaffold(
      appBar: AppBar(title: Text(game.name(context))),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                GameBadge(game: game, size: 64),
                const SizedBox(width: 16),
                Expanded(child: Text(game.tagline(context), style: theme.textTheme.bodyLarge)),
              ],
            ),
            if (!game.manifest.available) ...[
              const SizedBox(height: 16),
              InfoBanner(text: l.gameInDevelopment, icon: Icons.construction),
            ],
            const SizedBox(height: 24),
            SegmentedButton<GameMode>(
              segments: [
                for (final m in game.manifest.modes)
                  ButtonSegment(value: m, label: Text(m.label(l))),
              ],
              selected: {_mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 8),
            Text(_mode.description(l), style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            for (final d in game.manifest.difficulties) ...[
              _DifficultyTile(
                difficulty: d,
                unlocked: progress.isUnlocked(id, d),
                showProgress: _mode == GameMode.campaign,
                done: progress.completedCount(id, d),
                onTap: () => _open(d),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _DifficultyTile extends StatelessWidget {
  const _DifficultyTile({
    required this.difficulty,
    required this.unlocked,
    required this.showProgress,
    required this.done,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool unlocked;
  final bool showProgress;
  final int done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final level = difficulty.index + 1;
    return Card(
      child: ListTile(
        enabled: unlocked,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              Icon(Icons.circle, size: 8,
                  color: i < level
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant),
          ],
        ),
        title: Text(difficulty.label(l)),
        subtitle: !unlocked
            ? Text(l.difficultyLocked(LocalProgressService.unlockThreshold))
            : showProgress
                ? Text(l.levelsCompleted(done, levelsPerDifficulty))
                : null,
        trailing: Icon(unlocked ? Icons.play_arrow_rounded : Icons.lock_outline),
        onTap: unlocked ? onTap : null,
      ),
    );
  }
}

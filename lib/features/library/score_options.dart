import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';
import '../play/score_play_screen.dart';

/// Fileira de chips para escolher uma opção (tamanho ou regra).
class OptionChips extends StatelessWidget {
  const OptionChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<ScoreOption> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final o in options)
          ChoiceChip(
            showCheckmark: !o.massive,
            avatar: o.massive
                ? Icon(Icons.local_fire_department_rounded, size: 18, color: scheme.tertiary)
                : null,
            label: Text(o.label(context)),
            selected: o.id == selected,
            onSelected: (_) => onSelected(o.id),
          ),
      ],
    );
  }
}

/// Página de um jogo de pontuação: escolhe regra e tamanho e joga.
class ScoreGameDetail extends StatefulWidget {
  const ScoreGameDetail({super.key, required this.game});

  final ScoreGameModule game;

  @override
  State<ScoreGameDetail> createState() => _ScoreGameDetailState();
}

class _ScoreGameDetailState extends State<ScoreGameDetail> {
  late String _size = widget.game.defaultSize;
  late String? _rule = widget.game.rules.isEmpty ? null : widget.game.rules.first.id;

  String get _variant => scoreVariant(_rule, _size);

  void _play(GameSession s) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (c) => widget.game.buildPlay(c, s)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final g = widget.game;
    final boards = ServicesScope.of(context).leaderboards;
    final rule = g.rules.where((r) => r.id == _rule).firstOrNull;
    return ListenableBuilder(
      listenable: boards,
      builder: (context, _) {
        final best = bestScoreFor(boards, g.manifest.id, _variant, GameMode.endless);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.emoji_events_outlined, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l.scoreModeTitle, style: theme.textTheme.titleMedium)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(l.scoreModeDesc, style: theme.textTheme.bodySmall),
                    if (g.rules.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(l.ruleLabel, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 6),
                      OptionChips(
                        options: g.rules,
                        selected: _rule!,
                        onSelected: (v) => setState(() => _rule = v),
                      ),
                      if (rule?.description != null) ...[
                        const SizedBox(height: 4),
                        Text(rule!.description!(context), style: theme.textTheme.bodySmall),
                      ],
                    ],
                    const SizedBox(height: 16),
                    Text(l.boardSizeLabel, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    OptionChips(
                      options: g.sizes,
                      selected: _size,
                      onSelected: (v) => setState(() => _size = v),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l.bestLabel}: ${l.pointsCount(best)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _play(
                        GameSession(
                          mode: GameMode.endless,
                          difficulty: Difficulty.medium,
                          variant: _variant,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l.play),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(GameMode.daily.icon, color: theme.colorScheme.primary),
                title: Text(l.modeDaily),
                subtitle: Text(l.modeDailyDesc),
                trailing: const Icon(Icons.play_arrow_rounded),
                onTap: () =>
                    _play(const GameSession(mode: GameMode.daily, difficulty: dailyDifficulty)),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Cartão de um modo extra (ex.: cubo do Saída) com escolha de tamanho.
class ExtraModeCard extends StatefulWidget {
  const ExtraModeCard({super.key, required this.game, required this.mode});

  final GameModule game;
  final ExtraMode mode;

  @override
  State<ExtraModeCard> createState() => _ExtraModeCardState();
}

class _ExtraModeCardState extends State<ExtraModeCard> {
  late String _size = widget.mode.defaultSize;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final m = widget.mode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(m.icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(m.label(context), style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 4),
            Text(m.description(context), style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Text(l.boardSizeLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            OptionChips(
              options: m.sizes,
              selected: _size,
              onSelected: (v) => setState(() => _size = v),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (c) => widget.game.buildPlay(
                    c,
                    GameSession(
                      mode: GameMode.endless,
                      difficulty: Difficulty.easy,
                      variant: '${m.id}:$_size',
                    ),
                  ),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l.play),
            ),
          ],
        ),
      ),
    );
  }
}

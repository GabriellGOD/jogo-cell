import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';
import '../../core/play/score_variant.dart';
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

/// Parte de baixo da página de um jogo de pontuação, no mesmo estilo dos
/// jogos de fases: botão grande "Jogar" com a última configuração, recorde,
/// troca de regra e tamanho, e o cartão do desafio diário.
class ScoreGameDetail extends StatefulWidget {
  const ScoreGameDetail({super.key, required this.game, required this.dailyTile});

  final ScoreGameModule game;

  /// Cartão do desafio diário (o mesmo dos jogos de fases).
  final Widget dailyTile;

  @override
  State<ScoreGameDetail> createState() => _ScoreGameDetailState();
}

class _ScoreGameDetailState extends State<ScoreGameDetail> {
  late final Services _services = ServicesScope.read(context);
  late String _size;
  String? _rule;
  bool _showOptions = false;

  @override
  void initState() {
    super.initState();
    _loadVariant();
  }

  /// Última configuração usada (ou a padrão do jogo).
  void _loadVariant() {
    final g = widget.game;
    final saved = _services.settings.gameVariant(g.manifest.id);
    final v = saved == null ? null : parseScoreVariant(saved);
    _size = g.sizes.any((o) => o.id == '${v?.size}') ? '${v!.size}' : g.defaultSize;
    _rule = g.rules.isEmpty
        ? null
        : (g.rules.any((r) => r.id == v?.rule) ? v!.rule : g.rules.first.id);
  }

  String get _variant => scoreVariant(_rule, _size);

  String _label(BuildContext c) {
    final g = widget.game;
    final size = g.sizes.firstWhere((o) => o.id == _size).label(c);
    final rule = g.rules.where((r) => r.id == _rule).firstOrNull?.label(c);
    return rule == null ? size : '$rule · $size';
  }

  Future<void> _play() async {
    await _services.settings.setGameVariant(widget.game.manifest.id, _variant);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (c) => widget.game.buildPlay(
          c,
          GameSession(mode: GameMode.endless, difficulty: Difficulty.medium, variant: _variant),
        ),
      ),
    );
    if (!mounted) return;
    // A partida pode ter trocado a configuração.
    setState(_loadVariant);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final g = widget.game;
    final color = g.manifest.color;
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final boards = ServicesScope.of(context).leaderboards;
    final rule = g.rules.where((r) => r.id == _rule).firstOrNull;
    return ListenableBuilder(
      listenable: boards,
      builder: (context, _) {
        final best = bestScoreFor(boards, g.manifest.id, _variant, GameMode.endless);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Botão principal, grande, com a configuração atual.
            SizedBox(
              height: 64,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: onColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  textStyle: theme.textTheme.titleLarge,
                ),
                onPressed: _play,
                icon: const Icon(Icons.play_arrow_rounded, size: 32),
                label: Text(l.play),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _label(context),
                    style: theme.textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.emoji_events_outlined, size: 18, color: color),
                const SizedBox(width: 4),
                Text(l.pointsCount(best), style: theme.textTheme.bodyMedium),
              ],
            ),
            Align(
              child: TextButton.icon(
                onPressed: () => setState(() => _showOptions = !_showOptions),
                icon: Icon(_showOptions ? Icons.expand_less_rounded : Icons.tune_rounded, size: 18),
                label: Text(l.gameSettings),
              ),
            ),
            if (_showOptions)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (g.rules.isNotEmpty) ...[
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
                        const SizedBox(height: 16),
                      ],
                      Text(l.boardSizeLabel, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 6),
                      OptionChips(
                        options: g.sizes,
                        selected: _size,
                        onSelected: (v) => setState(() => _size = v),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            widget.dailyTile,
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

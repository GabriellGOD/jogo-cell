import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/services/services.dart';

/// Grade com as fases da trilha (até 1000), já rolada até a fase atual.
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key, required this.game});

  final GameModule game;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final progress = ServicesScope.of(context).progress;
    final id = game.manifest.id;
    return Scaffold(
      appBar: AppBar(title: Text(game.name(context))),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final total = game.manifest.levels;
          final open = progress.highestOpenStage(id).clamp(1, total);
          return LayoutBuilder(
            builder: (context, box) => _Grid(
              // Abre já rolada até a fase atual (a trilha tem até 1000).
              key: ValueKey(box.maxWidth),
              width: box.maxWidth,
              open: open,
              total: total,
              itemBuilder: (context, i) {
                final n = i + 1;
                final d = stageDifficulty(n), lv = stageLevel(n);
                final record = progress.level(id, d, lv);
                return _StageTile(
                  number: n,
                  stars: record?.stars,
                  locked: n > open,
                  current: n == open,
                  lockedLabel: l.levelLocked,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (c) => game.buildPlay(
                        c,
                        GameSession(mode: GameMode.campaign, difficulty: d, level: lv),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _Grid extends StatefulWidget {
  const _Grid({
    super.key,
    required this.width,
    required this.open,
    required this.total,
    required this.itemBuilder,
  });

  final double width;
  final int open, total;
  final NullableIndexedWidgetBuilder itemBuilder;

  @override
  State<_Grid> createState() => _GridState();
}

class _GridState extends State<_Grid> {
  static const _pad = 16.0, _gap = 12.0, _max = 72.0;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    final inner = widget.width - 2 * _pad;
    final cols = ((inner + _gap) / (_max + _gap)).ceil().clamp(1, 100);
    final tile = (inner - (cols - 1) * _gap) / cols;
    final row = (widget.open - 1) ~/ cols;
    _scroll = ScrollController(initialScrollOffset: max(0, row * (tile + _gap) - 2 * tile));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GridView.builder(
    controller: _scroll,
    padding: const EdgeInsets.all(_pad),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: _max,
      mainAxisSpacing: _gap,
      crossAxisSpacing: _gap,
    ),
    itemCount: widget.total,
    itemBuilder: widget.itemBuilder,
  );
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.number,
    required this.stars,
    required this.locked,
    this.current = false,
    required this.lockedLabel,
    required this.onTap,
  });

  final int number;
  final int? stars;
  final bool locked;
  final bool current;
  final String lockedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: locked ? '$number · $lockedLabel' : '$number',
      child: Material(
        shape: current
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: scheme.primary, width: 2),
              )
            : null,
        color: stars != null
            ? scheme.primaryContainer
            : locked
            ? scheme.surfaceContainerHighest
            : scheme.surfaceContainerHigh,
        borderRadius: current ? null : BorderRadius.circular(14),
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

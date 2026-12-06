import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import '../shop/items.dart';

/// Itens especiais da partida, com quantos o jogador tem.
class ItemBar extends StatelessWidget {
  const ItemBar({super.key, required this.itemIds, required this.enabled, required this.onUse});

  final List<String> itemIds;
  final bool enabled;
  final ValueChanged<GameItem> onUse;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final wallet = ServicesScope.of(context).wallet;
    final items = [for (final id in itemIds) allItems.firstWhere((i) => i.id == id)];
    // Muitos itens: botões compactos (ícone e nome pequeno embaixo).
    final compact = items.length > 3;
    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: compact ? 2 : 8,
          runSpacing: 4,
          children: [
            for (final item in items)
              Padding(
                padding: EdgeInsets.zero,
                child: Tooltip(
                  message: item.description(l),
                  child: compact
                      ? _Compact(
                          item: item,
                          count: wallet.items(item.id),
                          label: item.label(l),
                          onPressed: enabled ? () => onUse(item) : null,
                        )
                      : FilledButton.tonalIcon(
                          onPressed: enabled ? () => onUse(item) : null,
                          icon: Badge(
                            label: Text('${wallet.items(item.id)}'),
                            backgroundColor: wallet.items(item.id) > 0 ? null : Colors.grey,
                            child: Icon(item.icon),
                          ),
                          label: Text(item.label(l)),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Compact extends StatelessWidget {
  const _Compact({
    required this.item,
    required this.count,
    required this.label,
    required this.onPressed,
  });

  final GameItem item;
  final int count;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 62,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            onPressed: onPressed,
            icon: Badge(
              label: Text('$count'),
              backgroundColor: count > 0 ? null : Colors.grey,
              child: Icon(item.icon),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

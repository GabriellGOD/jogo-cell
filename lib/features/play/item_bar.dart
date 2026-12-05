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
    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final item in items)
              Padding(
                padding: EdgeInsets.zero,
                child: Tooltip(
                  message: item.description(l),
                  child: FilledButton.tonalIcon(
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

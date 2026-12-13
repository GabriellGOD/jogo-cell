import 'package:material_ui/material_ui.dart';

import '../../core/services/services.dart';
import 'shop_screen.dart';

/// Contador de diamantes; abre a loja.
class WalletChip extends StatelessWidget {
  const WalletChip({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = ServicesScope.of(context).wallet;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ListenableBuilder(
        listenable: wallet,
        builder: (context, _) => ActionChip(
          avatar: Icon(Icons.diamond_outlined, size: 18, color: scheme.tertiary),
          label: Text('${wallet.diamonds}'),
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const ShopScreen())),
        ),
      ),
    );
  }
}

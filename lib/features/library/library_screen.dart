import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../games/catalog.dart';
import '../shop/wallet_chip.dart';
import 'open_game.dart';

/// Todos os jogos, um embaixo do outro, com ilustrações grandes.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.navGames), actions: const [WalletChip()]),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: gameCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, i) => GameCard(game: gameCatalog[i]),
      ),
    );
  }
}

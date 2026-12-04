import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../games/catalog.dart';
import '../common.dart';
import 'game_detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navGames)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: gameCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final g = gameCatalog[i];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: GameBadge(game: g),
              title: Text(g.name(context), style: theme.textTheme.titleMedium),
              subtitle: Text(g.tagline(context)),
              trailing: g.manifest.available
                  ? const Icon(Icons.chevron_right)
                  : Chip(label: Text(l.comingSoon)),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => GameDetailScreen(game: g))),
            ),
          );
        },
      ),
    );
  }
}

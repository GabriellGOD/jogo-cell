import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_types.dart';
import '../../core/games/game_module.dart';
import '../../core/services/services.dart';
import '../../games/catalog.dart';
import '../common.dart';
import '../library/game_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenLibrary});

  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final profile = ServicesScope.of(context).identity.profile;
    // O jogo do desafio diário muda a cada dia (UTC), em rodízio.
    final day = DateTime.now().toUtc().difference(DateTime.utc(2026)).inDays;
    final daily = gameCatalog[day % gameCatalog.length];
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            profile.nickname != null ? l.homeGreeting(profile.nickname!) : l.homeWelcome,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          // Desafio diário em destaque: principal motivo para voltar todo dia.
          Card(
            color: theme.colorScheme.primaryContainer,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (c) => daily.buildPlay(
                    c,
                    const GameSession(mode: GameMode.daily, difficulty: dailyDifficulty),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.today, size: 40, color: theme.colorScheme.onPrimaryContainer),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.homeDailyTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${daily.name(context)} · ${l.homeDailySubtitle}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text(l.homeAllGames, style: theme.textTheme.titleMedium)),
              IconButton(
                onPressed: onOpenLibrary,
                icon: const Icon(Icons.arrow_forward),
                tooltip: l.homeAllGames,
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: gameCatalog.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final g = gameCatalog[i];
                return SizedBox(
                  width: 132,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => GameDetailScreen(game: g))),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GameBadge(game: g, size: 112),
                            const Spacer(),
                            Text(
                              g.name(context),
                              style: theme.textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (!g.manifest.available)
                              Text(
                                l.comingSoon,
                                style: theme.textTheme.labelSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

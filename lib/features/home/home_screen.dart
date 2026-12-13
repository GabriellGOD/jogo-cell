import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_types.dart';
import '../../core/games/game_module.dart';
import '../../core/services/services.dart';
import '../../core/time/game_day.dart';
import '../../games/catalog.dart';
import '../library/open_game.dart';
import '../progression/calendar_screen.dart';
import '../shop/daily_reward.dart';
import '../shop/wallet_chip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenLibrary});

  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final profile = ServicesScope.of(context).identity.profile;
    // O jogo do desafio diário muda a cada dia (meia-noite de Brasília), em rodízio.
    final day = gameNow().difference(DateTime.utc(2026)).inDays;
    final daily = gameCatalog[day % gameCatalog.length];
    final wallet = ServicesScope.of(context).wallet;
    final today = gameNow();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/app_icon.png', width: 32, height: 32),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    l.appSubtitle,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [CalendarButton(), WalletChip()],
      ),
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
                          const SizedBox(height: 6),
                          ListenableBuilder(
                            listenable: wallet,
                            builder: (context, _) => Text(
                              dailyRewardClaimed(wallet, daily.manifest.id, today)
                                  ? l.dailyRewardDone
                                  : l.dailyRewardHint(
                                      dailyRewardAmount(wallet, daily.manifest.id, today),
                                    ),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.play_circle_fill_rounded,
                      size: 48,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l.homeAllGames, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final g in gameCatalog) ...[GameCard(game: g), const SizedBox(height: 16)],
        ],
      ),
    );
  }
}

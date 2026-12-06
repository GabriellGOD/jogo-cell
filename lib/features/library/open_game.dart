import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../game_art.dart';
import 'game_detail_screen.dart';

/// Abre a página do jogo (todos no mesmo estilo: desenho grande e botão
/// Jogar destacado).
void openGame(BuildContext context, GameModule g) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GameDetailScreen(game: g)));

/// Cartão grande de um jogo, para listas verticais: ilustração em
/// destaque, nome e descrição.
class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game});

  final GameModule game;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = game.manifest.color;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openGame(context, game),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 168,
              color: color.withValues(alpha: 0.10),
              alignment: Alignment.center,
              child: GameArt(game: game, size: 148),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.name(context), style: theme.textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(game.tagline(context), style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  if (!game.manifest.available)
                    Chip(label: Text(context.l10n.comingSoon))
                  else
                    Icon(Icons.play_circle_fill_rounded, size: 40, color: color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

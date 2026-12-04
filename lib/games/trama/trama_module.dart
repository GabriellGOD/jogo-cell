import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../features/play/puzzle_play_screen.dart';
import 'trama_round.dart';

/// Trama: ligar pares de pontos da mesma cor preenchendo o tabuleiro.
class TramaModule implements GameModule {
  const TramaModule();

  @override
  GameManifest get manifest => const GameManifest(
      id: tramaGameId, icon: Icons.timeline, color: Color(0xFF0072B2));

  @override
  String name(BuildContext context) => context.l10n.gameTramaName;

  @override
  String tagline(BuildContext context) => context.l10n.gameTramaTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) => PuzzlePlayScreen(
      definition: const TramaDefinition(), session: session, title: name(context));
}

import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/theme.dart';
import '../core/games/game_module.dart';

/// Registro de jogos do hub. Para adicionar um jogo: criar o módulo e
/// incluí-lo nesta lista. Nada mais na plataforma muda.
///
/// Na Etapa 2 todos os jogos são "em breve"; o Trama chega na Etapa 3.
final List<GameModule> gameCatalog = [
  _PlannedGame(
    manifest: const GameManifest(
      id: 'trama', icon: Icons.timeline, color: Color(0xFF0072B2), available: false),
    nameOf: (l) => l.gameTramaName,
    taglineOf: (l) => l.gameTramaTagline,
  ),
  _PlannedGame(
    manifest: const GameManifest(
      id: 'saida', icon: Icons.open_in_full, color: Color(0xFFE69F00), available: false),
    nameOf: (l) => l.gameSaidaName,
    taglineOf: (l) => l.gameSaidaTagline,
  ),
  _PlannedGame(
    manifest: const GameManifest(
      id: 'pinos', icon: Icons.push_pin_outlined, color: Color(0xFF009E73), available: false),
    nameOf: (l) => l.gamePinosName,
    taglineOf: (l) => l.gamePinosTagline,
  ),
  _PlannedGame(
    manifest: const GameManifest(
      id: 'pilha', icon: Icons.layers_outlined, color: Color(0xFFCC79A7), available: false),
    nameOf: (l) => l.gamePilhaName,
    taglineOf: (l) => l.gamePilhaTagline,
  ),
  _PlannedGame(
    manifest: GameManifest(
      id: 'soma', icon: Icons.calculate_outlined, color: AppPalette.game[5], available: false),
    nameOf: (l) => l.gameSomaName,
    taglineOf: (l) => l.gameSomaTagline,
  ),
];

GameModule? gameById(String id) {
  for (final g in gameCatalog) {
    if (g.manifest.id == id) return g;
  }
  return null;
}

/// Jogo anunciado mas ainda não implementado.
class _PlannedGame implements GameModule {
  _PlannedGame({required this.manifest, required this.nameOf, required this.taglineOf});

  @override
  final GameManifest manifest;
  final String Function(AppLocalizations) nameOf;
  final String Function(AppLocalizations) taglineOf;

  @override
  String name(BuildContext context) => nameOf(context.l10n);

  @override
  String tagline(BuildContext context) => taglineOf(context.l10n);

  @override
  Widget buildPlay(BuildContext context, GameSession session) =>
      _ComingSoon(text: context.l10n.gameInDevelopment);
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(text, textAlign: TextAlign.center),
          ),
        ),
      );
}


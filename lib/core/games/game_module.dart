import 'package:material_ui/material_ui.dart';

import 'game_types.dart';

/// Dados de apresentação de um jogo. A plataforma só conhece isto e o
/// contrato [GameModule]; nunca as regras internas de um jogo.
class GameManifest {
  const GameManifest({
    required this.id,
    required this.icon,
    required this.color,
    this.difficulties = Difficulty.values,
    this.modes = GameMode.values,
    this.available = true,
  });

  /// Identificador estável (usado em progresso, rankings e seeds).
  final String id;
  final IconData icon;
  final Color color;
  final List<Difficulty> difficulties;
  final List<GameMode> modes;

  /// `false` enquanto o jogo ainda está em desenvolvimento.
  final bool available;
}

/// Textos de um jogo vêm do próprio módulo, já traduzidos.
abstract interface class GameTexts {
  String name(BuildContext context);
  String tagline(BuildContext context);
}

/// Contrato que todo jogo implementa para entrar no hub.
///
/// Adicionar um jogo = criar um módulo que implementa esta interface e
/// registrá-lo em `game_registry.dart`. Nenhum outro jogo muda.
abstract interface class GameModule implements GameTexts {
  GameManifest get manifest;

  /// Abre uma partida. A tela é criada só quando o jogador entra e é
  /// descartada ao sair, liberando a memória do jogo.
  Widget buildPlay(BuildContext context, GameSession session);
}

/// Parâmetros de uma partida, passados pela plataforma ao jogo.
class GameSession {
  const GameSession({
    required this.mode,
    required this.difficulty,
    this.level,
    this.seed,
  });

  final GameMode mode;
  final Difficulty difficulty;

  /// Número da fase (1..50) no modo campanha.
  final int? level;

  /// Seed no modo infinito e no desafio diário.
  final int? seed;
}

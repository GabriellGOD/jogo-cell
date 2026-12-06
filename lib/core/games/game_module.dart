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
    this.levels = trailLength,
  });

  /// Identificador estável (usado em progresso, rankings e seeds).
  final String id;
  final IconData icon;
  final Color color;
  final List<Difficulty> difficulties;
  final List<GameMode> modes;

  /// `false` enquanto o jogo ainda está em desenvolvimento.
  final bool available;

  /// Fases da trilha deste jogo (a Soma tem menos).
  final int levels;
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
    this.variant,
  });

  final GameMode mode;
  final Difficulty difficulty;

  /// Número da fase (1..50) no modo campanha.
  final int? level;

  /// Seed no modo infinito e no desafio diário.
  final int? seed;

  /// Opções próprias do jogo (ex.: tamanho do tabuleiro, regra, cubo).
  final String? variant;
}

/// Uma opção de partida de um jogo de pontuação (tamanho ou regra).
class ScoreOption {
  const ScoreOption(this.id, this.label, {this.massive = false, this.description});

  final String id;
  final String Function(BuildContext) label;
  final String Function(BuildContext)? description;

  /// Marca o tamanho "massivo" (destaque na tela do jogo).
  final bool massive;
}

/// Jogo de pontuação: sem fases. O jogador escolhe o tamanho do tabuleiro
/// (e a regra, quando houver) e joga até não haver mais jogadas.
abstract interface class ScoreGameModule implements GameModule {
  List<ScoreOption> get sizes;

  /// Regras alternativas; vazio quando o jogo tem uma só.
  List<ScoreOption> get rules;

  /// Tamanho sugerido ao abrir o jogo pela primeira vez.
  String get defaultSize;
}

/// Monta o texto de variante "regra:tamanho" usado em sessões e resultados.
String scoreVariant(String? rule, String size) => rule == null ? size : '$rule:$size';

/// Modo extra de um jogo de fases, jogado como corrida de pontos no
/// infinito (ex.: o cubo do Saída). O jogador escolhe o tamanho.
class ExtraMode {
  const ExtraMode({
    required this.id,
    required this.icon,
    required this.label,
    required this.description,
    required this.sizes,
    required this.defaultSize,
  });

  final String id;
  final IconData icon;
  final String Function(BuildContext) label;
  final String Function(BuildContext) description;
  final List<ScoreOption> sizes;
  final String defaultSize;
}

/// Jogo de fases com modos extras na sua página.
abstract interface class HasExtraModes {
  List<ExtraMode> get extraModes;
}

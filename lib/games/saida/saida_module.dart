import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../features/play/puzzle_play_screen.dart';
import 'logic/levels.dart';
import 'logic/saida.dart';
import '../../core/play/score_variant.dart';
import 'ui/board.dart';
import 'ui/cube_board.dart';

const saidaGameId = 'saida';

/// Pontuação: mesma fórmula da plataforma, com base por dificuldade.
/// Erros contam como jogadas a mais, o que reduz a eficiência.
class SaidaScoring implements ScoringRule {
  const SaidaScoring();

  static const _base = {
    Difficulty.easy: 100,
    Difficulty.medium: 200,
    Difficulty.hard: 400,
    Difficulty.extreme: 700,
    Difficulty.competitive: 1000,
  };

  @override
  int score({
    required Difficulty difficulty,
    required int moves,
    required int optimalMoves,
    required Duration duration,
    required Duration referenceTime,
    int hintsUsed = 0,
    double comboMultiplier = 1,
  }) {
    final eff = moves <= 0 ? 0.0 : (optimalMoves / moves).clamp(0.0, 1.0);
    final ms = duration.inMilliseconds;
    final speed = ms <= 0 ? 1.0 : (referenceTime.inMilliseconds / ms).clamp(0.0, 1.0);
    final raw = _base[difficulty]! * (0.5 + 0.3 * eff + 0.2 * speed) * comboMultiplier;
    return (raw - 150 * hintsUsed).round().clamp(0, 1 << 30);
  }
}

class SaidaDefinition implements PuzzleDefinition {
  const SaidaDefinition();

  @override
  String get gameId => saidaGameId;
  @override
  String get seedPrefix => 'SA$saidaGeneratorVersion';
  @override
  ScoringRule get scoring => const SaidaScoring();
  @override
  int campaignSeed(Difficulty d, int level) => saidaCampaignSeed(d, level);
  @override
  int dailySeed(DateTime day, Difficulty d) => saidaDailySeed(day, d);
  @override
  String howTo(AppLocalizations l) => l.saidaHowTo;

  @override
  PuzzleRound createRound({
    required GameMode mode,
    required Difficulty difficulty,
    required int seed,
    int level = 1,
    int index = 0,
    String? variant,
    List<int>? replay,
    required GameFeedback feedback,
  }) {
    if (variant != null && variant.startsWith('cube:')) {
      final n = parseScoreVariant(variant).size;
      final (layer, layers) = cubeLayerOf(index, n);
      return SaidaRound(
        saidaCube(seed, index, n),
        maxLives: 3,
        cubeOuter: n,
        layer: (layer + 1, layers),
        replay: replay,
        feedback: feedback,
      );
    }
    if (mode == GameMode.daily) {
      return SaidaRound(
        saidaDailyMassive(seed),
        maxLives: saidaDailyLives,
        replay: replay,
        feedback: feedback,
      );
    }
    final puzzle = mode == GameMode.campaign
        ? saidaCampaignLevel(difficulty, level)
        : saidaEndless(seed, index);
    return SaidaRound(puzzle, maxLives: saidaLives(difficulty), replay: replay, feedback: feedback);
  }
}

class SaidaRound extends PuzzleRound {
  SaidaRound(
    SaidaPuzzle puzzle, {
    required this.maxLives,
    this.cubeOuter,
    this.layer,
    List<int>? replay,
    GameFeedback feedback = GameFeedback.none,
  }) : controller = SaidaController(
         (replay == null ? SaidaGame(puzzle) : SaidaGame.replayed(puzzle, replay)),
         feedback: feedback,
       ) {
    controller.addListener(notifyListeners);
  }

  final SaidaController controller;
  final int? maxLives;

  /// Aresta da camada de fora no modo cubo (o cubo encolhe por camada).
  final int? cubeOuter;

  /// Camada atual e total de camadas no modo cubo (1 = a de fora).
  final (int, int)? layer;
  SaidaGame get _g => controller.game;

  @override
  int get moves => _g.moves;
  @override
  int get optimalMoves => _g.puzzle.blocks.length;
  @override
  int get mistakes => _g.mistakes;
  @override
  int? get lives => maxLives;
  @override
  bool get isSolved => _g.isSolved;
  @override
  bool get canUndo => _g.canUndo;
  @override
  void undo() => controller.undo();
  @override
  Duration get referenceTime => Duration(milliseconds: _g.puzzle.blocks.length * 900);
  @override
  List<int> get replay => _g.replay;

  /// 3 estrelas sem erros; 2 com um erro; 1 com mais.
  @override
  int get stars => _g.mistakes == 0
      ? 3
      : _g.mistakes == 1
      ? 2
      : 1;

  @override
  bool get canRevive => maxLives != null && isFailed;
  @override
  void revive() => controller.forgiveMistake();

  @override
  String? modeLabel(AppLocalizations l) {
    if (!_g.puzzle.isCube) return null;
    final n = cubeOuter ?? _g.puzzle.width;
    final name = '${l.saidaCubeTitle} $n×$n';
    return switch (layer) {
      (final i, final count) when count > 1 => '$name · ${l.saidaCubeLayer(i, count)}',
      _ => name,
    };
  }

  @override
  String? intro(AppLocalizations l) => _g.puzzle.isCube ? l.saidaCubeHowTo : null;

  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.saidaBlocksLeft, '${_g.remaining}'),
    if (maxLives == null) RoundStat(l.mistakesLabel, '${_g.mistakes}'),
  ];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) => _g.puzzle.isCube
      ? SaidaCubeBoard(
          controller: controller,
          enabled: enabled,
          // Encolhe a cada camada, sem ficar pequeno demais para tocar.
          scale: 0.4 + 0.6 * _g.puzzle.width / (cubeOuter ?? _g.puzzle.width),
        )
      : SaidaBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Próximo bloco livre, de preferência na ordem da solução.
  int? _hint() {
    for (final c in _g.puzzle.solution ?? const <int>[]) {
      if (_g.canExit(c)) return c;
    }
    for (final e in _g.blocks) {
      if (_g.canExit(e.key)) return e.key;
    }
    return null;
  }

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    controller.dispose();
    super.dispose();
  }
}

class SaidaModule implements GameModule, HasExtraModes {
  const SaidaModule();

  @override
  List<ExtraMode> get extraModes => [
    ExtraMode(
      id: 'cube',
      icon: Icons.view_in_ar_outlined,
      label: (c) => c.l10n.saidaCubeTitle,
      description: (c) => c.l10n.saidaCubeDesc,
      sizes: squareSizes(const [3, 4, 5, 6, 8, 10, 12], massiveFrom: 6),
      defaultSize: '4',
    ),
  ];

  @override
  GameManifest get manifest =>
      const GameManifest(id: saidaGameId, icon: Icons.open_in_full, color: saidaColor);

  @override
  String name(BuildContext context) => context.l10n.gameSaidaName;

  @override
  String tagline(BuildContext context) => context.l10n.gameSaidaTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) =>
      PuzzlePlayScreen(definition: const SaidaDefinition(), session: session, title: name(context));
}

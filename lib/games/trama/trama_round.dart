import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import 'logic/game.dart';
import 'logic/generator.dart';
import 'logic/levels.dart';
import 'logic/puzzle.dart';
import 'logic/scoring.dart';
import 'ui/board.dart';

const tramaGameId = 'trama';

class TramaDefinition implements PuzzleDefinition {
  const TramaDefinition();

  @override
  String get gameId => tramaGameId;

  @override
  String get seedPrefix => 'TR$tramaGeneratorVersion';

  @override
  ScoringRule get scoring => const TramaScoring();

  @override
  int campaignSeed(Difficulty d, int level) => tramaCampaignSeed(d, level);

  @override
  int dailySeed(DateTime day, Difficulty d) => tramaDailySeed(day, d);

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
    final puzzle = switch (mode) {
      GameMode.campaign => tramaCampaignLevel(difficulty, level),
      GameMode.daily => tramaDailyMassive(seed),
      GameMode.endless => tramaEndless(seed, index),
    };
    return TramaRound(puzzle, replay: replay, feedback: feedback);
  }

  @override
  String howTo(AppLocalizations l) => l.tramaHowTo;
}

class TramaRound extends PuzzleRound {
  TramaRound(TramaPuzzle puzzle, {List<int>? replay, GameFeedback feedback = GameFeedback.none})
    : controller = TramaController(
        (replay == null ? TramaGame(puzzle) : TramaGame.replayed(puzzle, replay)),
      )..feedback = feedback {
    controller.addListener(notifyListeners);
  }

  final TramaController controller;
  TramaGame get _g => controller.game;

  @override
  int get moves => _g.moves;

  @override
  int get optimalMoves => _g.puzzle.colorCount;

  /// Resolvido só depois de soltar o dedo.
  @override
  bool get isSolved => _g.isSolved && _g.activeColor == null;

  @override
  bool get canUndo => _g.canUndo;

  @override
  void undo() => controller.undo();

  @override
  Duration get referenceTime => TramaScoring.referenceTime(_g.puzzle.cellCount);

  @override
  List<int> get replay => _g.replay;

  @override
  int get stars => TramaScoring.stars(moves: _g.moves, colors: _g.puzzle.colorCount);

  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.tramaPairs, '${_g.connectedCount}/${_g.puzzle.colorCount}'),
    RoundStat(l.tramaFilled, '${(_g.filledCells * 100 / _g.puzzle.cellCount).floor()}%'),
  ];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      TramaBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Trilha da solução de uma cor que ainda não está ligada.
  List<int>? _hint() {
    final sol = _g.puzzle.solution;
    if (sol == null) return null;
    for (var c = 0; c < sol.length; c++) {
      if (!_g.isConnected(c)) return sol[c];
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

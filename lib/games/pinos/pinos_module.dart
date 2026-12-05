import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../features/play/puzzle_play_screen.dart';
import '../saida/saida_module.dart' show SaidaScoring;
import 'logic/levels.dart';
import 'logic/pinos.dart';
import 'ui/board.dart';

const pinosGameId = 'pinos';

class PinosDefinition implements PuzzleDefinition {
  const PinosDefinition();

  @override
  String get gameId => pinosGameId;
  @override
  String get seedPrefix => 'PI$pinosGeneratorVersion';
  // Mesma fórmula do Saída: base por dificuldade, eficiência e velocidade.
  @override
  ScoringRule get scoring => const SaidaScoring();
  @override
  int campaignSeed(Difficulty d, int level) => pinosCampaignSeed(d, level);
  @override
  int dailySeed(DateTime day, Difficulty d) => pinosDailySeed(day, d);
  @override
  String howTo(AppLocalizations l) => l.pinosHowTo;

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
      GameMode.campaign => pinosCampaignLevel(difficulty, level),
      GameMode.daily => pinosDailyMassive(seed),
      GameMode.endless => pinosEndless(seed, index),
    };
    return PinosRound(puzzle, replay: replay, feedback: feedback);
  }
}

class PinosRound extends PuzzleRound {
  PinosRound(PinosPuzzle puzzle, {List<int>? replay, GameFeedback feedback = GameFeedback.none})
    : controller = PinosController(
        (replay == null ? PinosGame(puzzle) : PinosGame.replayed(puzzle, replay)),
        feedback: feedback,
      ) {
    controller.addListener(notifyListeners);
  }

  final PinosController controller;
  PinosGame get _g => controller.game;

  @override
  int get moves => _g.moves;
  @override
  int get optimalMoves => _g.puzzle.pins.length;
  @override
  bool get isSolved => _g.isSolved;
  @override
  bool get isFailed => _g.isFailed;
  @override
  bool get canUndo => _g.canUndo;
  @override
  void undo() => controller.undo();
  @override
  String failureTitle(AppLocalizations l) => l.pinosTrayFull;
  @override
  Duration get referenceTime => Duration(milliseconds: _g.puzzle.pins.length * 1100);
  @override
  List<int> get replay => _g.replay;

  /// 3 estrelas sem desfazer; 2 com até dois; 1 com mais.
  @override
  int get stars => _g.undos == 0
      ? 3
      : _g.undos <= 2
      ? 2
      : 1;

  @override
  List<RoundStat> stats(AppLocalizations l) => [RoundStat(l.pinosPinsLeft, '${_g.pinsLeft}')];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      PinosBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Casa do próximo pino livre, de preferência na ordem da solução.
  int? _hint() {
    final p = _g.puzzle;
    for (final i in p.solution) {
      if (_g.pinIn(i) && _g.isFree(i)) return p.pins[i].cell;
    }
    for (var i = 0; i < p.pins.length; i++) {
      if (_g.pinIn(i) && _g.isFree(i)) return p.pins[i].cell;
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

class PinosModule implements GameModule {
  const PinosModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: pinosGameId, icon: Icons.push_pin_outlined, color: pinosColor);

  @override
  String name(BuildContext context) => context.l10n.gamePinosName;

  @override
  String tagline(BuildContext context) => context.l10n.gamePinosTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) =>
      PuzzlePlayScreen(definition: const PinosDefinition(), session: session, title: name(context));
}

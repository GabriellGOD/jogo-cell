import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../core/services/services.dart';
import '../../features/play/puzzle_play_screen.dart';
import '../saida/saida_module.dart' show SaidaScoring;
import 'logic/desmonta.dart';
import 'logic/levels.dart';
import 'ui/board.dart';

const desmontaGameId = 'desmonta';

class DesmontaDefinition implements PuzzleDefinition {
  const DesmontaDefinition();

  @override
  String get gameId => desmontaGameId;
  @override
  String get seedPrefix => 'DE$desmontaGeneratorVersion';
  @override
  ScoringRule get scoring => const SaidaScoring();
  @override
  int campaignSeed(Difficulty d, int level) => desmontaCampaignSeed(d, level);
  @override
  int dailySeed(DateTime day, Difficulty d) => desmontaDailySeed(day, d);
  @override
  String howTo(AppLocalizations l) => l.desmontaHowTo;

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
      GameMode.campaign => desmontaCampaignLevel(difficulty, level),
      GameMode.daily => desmontaDailyMassive(seed),
      GameMode.endless => desmontaEndless(seed, index),
    };
    return DesmontaRound(
      puzzle,
      replay: replay,
      feedback: feedback,
      timed: mode != GameMode.endless,
    );
  }
}

class DesmontaRound extends PuzzleRound {
  // O bloco já tem giro e pinça próprios.
  @override
  bool get zoomable => false;

  DesmontaRound(
    DesmontaPuzzle puzzle, {
    List<int>? replay,
    GameFeedback feedback = GameFeedback.none,
    this.timed = true,
  }) : controller = DesmontaController(
         replay == null ? DesmontaGame(puzzle) : DesmontaGame.replayed(puzzle, replay),
         feedback: feedback,
       ) {
    controller.addListener(notifyListeners);
  }

  final DesmontaController controller;

  /// Fora do infinito há limite de tempo (no infinito vale o relógio da corrida).
  final bool timed;
  bool _timeUp = false;
  Duration _extraTime = Duration.zero;

  DesmontaGame get _g => controller.game;

  @override
  int get moves => _g.exits;
  @override
  int get optimalMoves => _g.puzzle.blocks.length;
  @override
  int get mistakes => _g.mistakes;
  @override
  bool get isSolved => _g.isSolved;
  @override
  bool get isFailed => !isSolved && (_g.outOfMoves || _timeUp);
  @override
  bool get showMoves => false;
  @override
  bool get canUndo => false;
  @override
  void undo() {}
  @override
  Duration get referenceTime => Duration(milliseconds: _g.puzzle.blocks.length * 1100);
  @override
  List<int> get replay => _g.replay;

  @override
  Duration? get timeLimit => timed ? _g.puzzle.timeLimit + _extraTime : null;
  @override
  void timeUp() {
    if (_timeUp || isSolved) return;
    _timeUp = true;
    notifyListeners();
  }

  @override
  String failureTitle(AppLocalizations l) => _timeUp ? l.outOfTime : l.outOfMoves;

  /// Reviver: mais tempo ou mais jogadas, conforme o que acabou.
  @override
  bool get canRevive => isFailed;
  @override
  void revive() {
    if (_timeUp) {
      _timeUp = false;
      _extraTime += const Duration(seconds: 30);
    }
    if (_g.outOfMoves) _g.revive();
    controller.refresh();
  }

  @override
  int get stars => _g.mistakes == 0
      ? 3
      : _g.mistakes <= 2
      ? 2
      : 1;

  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.desmontaLeft, '${_g.remaining}'),
    RoundStat(l.movesLeftLabel, '${_g.movesLeft}'),
  ];

  @override
  List<String> get itemIds => const ['undo', 'pick', 'mix'];

  @override
  bool useItem(String id) {
    switch (id) {
      case 'undo':
        if (!_g.undo()) return false;
      case 'pick':
        if (_g.isSolved) return false;
        controller.pickArmed = true;
      case 'mix':
        if (!_g.mix()) return false;
      default:
        return false;
    }
    controller.refresh();
    return true;
  }

  /// Próximo cubinho livre, de preferência na ordem da solução.
  int? _hint() {
    for (final c in _g.puzzle.solution) {
      if (_g.canExit(c)) return c;
    }
    for (final c in _g.blocks.keys) {
      if (_g.canExit(c)) return c;
    }
    return null;
  }

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) {
    final settings = ServicesScope.of(context).settings;
    final l = context.l10n;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => DesmontaBoard(
        controller: controller,
        enabled: enabled,
        hint: showHint ? _hint() : null,
        invertRotation: settings.invertRotation,
        onToggleInvert: () => settings.setInvertRotation(!settings.invertRotation),
        invertTooltip: l.invertRotation,
        resetTooltip: l.resetView,
        pickPrompt: l.pickPrompt,
      ),
    );
  }

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    controller.dispose();
    super.dispose();
  }
}

class DesmontaModule implements GameModule {
  const DesmontaModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: desmontaGameId, icon: Icons.view_in_ar_outlined, color: desmontaColor);

  @override
  String name(BuildContext context) => context.l10n.gameDesmontaName;

  @override
  String tagline(BuildContext context) => context.l10n.gameDesmontaTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) => PuzzlePlayScreen(
    definition: const DesmontaDefinition(),
    session: session,
    title: name(context),
  );
}

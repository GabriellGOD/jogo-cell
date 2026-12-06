import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../features/play/puzzle_play_screen.dart';
import '../saida/saida_module.dart' show SaidaScoring;
import 'logic/levels.dart';
import 'logic/soma.dart';
import 'ui/board.dart';

const somaGameId = 'soma';

class SomaDefinition implements PuzzleDefinition {
  const SomaDefinition();

  @override
  String get gameId => somaGameId;
  @override
  String get seedPrefix => 'SO$somaGeneratorVersion';
  // Mesma fórmula do Saída: base por dificuldade, eficiência e velocidade.
  @override
  ScoringRule get scoring => const SaidaScoring();
  @override
  int campaignSeed(Difficulty d, int level) => somaCampaignSeed(d, level);
  @override
  int dailySeed(DateTime day, Difficulty d) => somaDailySeed(day, d);
  @override
  String howTo(AppLocalizations l) => l.somaHowTo;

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
      GameMode.campaign => somaCampaignLevel(difficulty, level),
      GameMode.daily => somaDailyMassive(seed),
      GameMode.endless => somaEndless(seed, index),
    };
    return SomaRound(puzzle, replay: replay, feedback: feedback);
  }
}

class SomaRound extends PuzzleRound {
  SomaRound(SomaPuzzle puzzle, {List<int>? replay, GameFeedback feedback = GameFeedback.none})
    : controller = SomaController(
        (replay == null ? SomaGame(puzzle) : SomaGame.replayed(puzzle, replay)),
        feedback: feedback,
      ) {
    controller.addListener(notifyListeners);
  }

  final SomaController controller;
  SomaGame get _g => controller.game;

  @override
  int get moves => _g.moves;
  @override
  int get optimalMoves => _g.puzzle.solution.length;
  @override
  bool get isSolved => _g.isSolved;
  @override
  bool get canUndo => _g.canUndo;
  @override
  void undo() => controller.undo();
  @override
  Duration get referenceTime => Duration(milliseconds: _g.puzzle.cellCount * 900);

  /// Contas pedem mais tempo: cada fase resolvida devolve o tempo de
  /// referência inteiro e mais 10 segundos.
  @override
  Duration get endlessBonus => referenceTime + const Duration(seconds: 10);
  @override
  List<int> get replay => _g.replay;

  /// Estrelas pela economia de toques (qualquer solução vale).
  @override
  int get stars {
    final extra = _g.moves - _g.filledCount;
    return extra <= 2
        ? 3
        : extra <= _g.puzzle.size
        ? 2
        : 1;
  }

  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.somaLines, '${_g.linesOk}/${_g.puzzle.size * 2}'),
  ];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      SomaBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Dica bloqueada enquanto algum total passa do alvo: pintar tudo e
  /// pedir dica não pode revelar a resposta (a validação vem antes).
  @override
  String? hintBlocked(AppLocalizations l) => _g.anyOver ? l.somaHintOver : null;

  /// Dica: corrige uma casa só (uma pintada errada ou uma que falta) e a
  /// deixa travada, com marca azul, até o fim da fase.
  @override
  int? hint() {
    if (_g.anyOver) return null;
    final i = _g.nextReveal();
    if (i == null) return null;
    controller.reveal(i);
    return 0;
  }

  @override
  String? hintNote(AppLocalizations l) => l.somaHintRevealed;

  /// Casa que falta pintar (ou que está pintada sem precisar).
  int? _hint() {
    final p = _g.puzzle;
    for (var i = 0; i < p.cellCount; i++) {
      if (p.solution.contains(i) && !_g.filled(i)) return i;
    }
    for (var i = 0; i < p.cellCount; i++) {
      if (!p.solution.contains(i) && _g.filled(i)) return i;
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

class SomaModule implements GameModule {
  const SomaModule();

  @override
  GameManifest get manifest => const GameManifest(
    id: somaGameId,
    icon: Icons.calculate_outlined,
    color: somaColor,
    levels: somaTrailLength,
  );

  @override
  String name(BuildContext context) => context.l10n.gameSomaName;

  @override
  String tagline(BuildContext context) => context.l10n.gameSomaTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) =>
      PuzzlePlayScreen(definition: const SomaDefinition(), session: session, title: name(context));
}

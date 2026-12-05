import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/games/game_types.dart';
import '../../core/play/puzzle_round.dart';
import '../../core/scoring/score.dart';
import '../../features/play/puzzle_play_screen.dart';
import '../saida/saida_module.dart' show SaidaScoring;
import 'logic/levels.dart';
import 'logic/pilha.dart';
import 'ui/board.dart';

const pilhaGameId = 'pilha';

class PilhaDefinition implements PuzzleDefinition {
  const PilhaDefinition();

  @override
  String get gameId => pilhaGameId;
  @override
  String get seedPrefix => 'PL$pilhaGeneratorVersion';
  // Mesma fórmula do Saída: base por dificuldade, eficiência e velocidade.
  @override
  ScoringRule get scoring => const SaidaScoring();
  @override
  int campaignSeed(Difficulty d, int level) => pilhaCampaignSeed(d, level);
  @override
  int dailySeed(DateTime day, Difficulty d) => pilhaDailySeed(day, d);
  @override
  String howTo(AppLocalizations l) => l.pilhaHowTo;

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
      GameMode.campaign => pilhaCampaignLevel(difficulty, level),
      GameMode.daily => pilhaDailyMassive(seed),
      GameMode.endless => pilhaEndless(seed, index),
    };
    return PilhaRound(puzzle, replay: replay, feedback: feedback);
  }
}

class PilhaRound extends PuzzleRound {
  PilhaRound(PilhaPuzzle puzzle, {List<int>? replay, GameFeedback feedback = GameFeedback.none})
    : controller = PilhaController(
        (replay == null ? PilhaGame(puzzle) : PilhaGame.replayed(puzzle, replay)),
        feedback: feedback,
      ) {
    controller.addListener(notifyListeners);
  }

  final PilhaController controller;
  PilhaGame get _g => controller.game;

  @override
  int get moves => _g.moves;
  @override
  int get optimalMoves => _g.puzzle.tiles.length ~/ 2;
  @override
  bool get isSolved => _g.isSolved;
  @override
  bool get isFailed => _g.isStuck;
  @override
  bool get canUndo => _g.canUndo;
  @override
  void undo() => controller.undo();
  @override
  String failureTitle(AppLocalizations l) => l.pilhaStuck;
  @override
  Duration get referenceTime => Duration(milliseconds: _g.puzzle.tiles.length * 1300);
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
  List<RoundStat> stats(AppLocalizations l) => [RoundStat(l.pilhaTilesLeft, '${_g.remaining}')];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      PilhaBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Um par livre igual (de preferência o da solução), na ordem dos toques.
  List<int>? _hint() {
    final p = _g.puzzle;
    bool ok(int i) => _g.present(i) && _g.isFree(i);
    (int, int)? pair;
    for (final (a, b) in p.solution) {
      if (ok(a) && ok(b)) {
        pair = (a, b);
        break;
      }
    }
    if (pair == null) {
      final free = [
        for (var i = 0; i < p.tiles.length; i++)
          if (ok(i)) i,
      ];
      outer:
      for (final a in free) {
        for (final b in free) {
          if (a < b && p.tiles[a].symbol == p.tiles[b].symbol) {
            pair = (a, b);
            break outer;
          }
        }
      }
    }
    if (pair == null) return null;
    final (a, b) = pair;
    final sel = _g.selected;
    if (sel == a) return [b];
    if (sel == b) return [a];
    return [a, b];
  }

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    controller.dispose();
    super.dispose();
  }
}

class PilhaModule implements GameModule {
  const PilhaModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: pilhaGameId, icon: Icons.layers_outlined, color: pilhaColor);

  @override
  String name(BuildContext context) => context.l10n.gamePilhaName;

  @override
  String tagline(BuildContext context) => context.l10n.gamePilhaTagline;

  @override
  Widget buildPlay(BuildContext context, GameSession session) =>
      PuzzlePlayScreen(definition: const PilhaDefinition(), session: session, title: name(context));
}

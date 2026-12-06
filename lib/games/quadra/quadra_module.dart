import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/play/score_round.dart';
import '../../core/play/score_variant.dart';
import '../../features/play/score_play_screen.dart';
import 'logic/quadra.dart';
import 'ui/board.dart';

const quadraGameId = 'quadra';
const _massiveFrom = 16;

/// Casas vazias por tamanho (as grandes ficam um pouco mais cheias).
double _emptyShare(int n) => n >= 25
    ? 0.55
    : n >= 16
    ? 0.6
    : 0.62;

class QuadraDefinition implements ScoreDefinition {
  const QuadraDefinition();

  @override
  DailyGoal? dailyGoal(DateTime day) => null;

  @override
  String get gameId => quadraGameId;
  @override
  String get seedPrefix => 'QU$quadraGeneratorVersion';
  @override
  String howTo(AppLocalizations l) => l.quadraHowTo;
  @override
  String dailyVariant(DateTime day) => '12';
  @override
  int dailySeed(DateTime day) => scoreDailySeed(day, 0xC1);

  @override
  String variantLabel(BuildContext context, String variant) {
    final n = parseScoreVariant(variant).size;
    return sizeText(context, n, massive: n >= _massiveFrom);
  }

  @override
  Future<ScoreRound> createRound({
    required String variant,
    required int seed,
    List<int>? replay,
    required GameFeedback feedback,
  }) async {
    final n = parseScoreVariant(variant).size;
    final share = _emptyShare(n);
    // Grades massivas são geradas fora da tela, sem travar a animação.
    final puzzle = n >= 16 && !kIsWeb
        ? await Isolate.run(() => generateQuadra(n, seed, emptyShare: share))
        : generateQuadra(n, seed, emptyShare: share);
    final game = replay == null ? QuadraGame(puzzle) : QuadraGame.replayed(puzzle, replay);
    return QuadraRound(QuadraController(game, feedback: feedback));
  }
}

class QuadraRound extends ScoreRound implements HasWrongMarks {
  QuadraRound(this.controller) {
    controller.addListener(notifyListeners);
  }

  final QuadraController controller;
  QuadraGame get _g => controller.game;

  @override
  int get score => _g.score;
  @override
  int get moves => _g.moves;
  @override
  bool get isOver => _g.isOver;
  @override
  bool get isCleared => _g.isSolved;
  @override
  List<int> get replay => _g.replay;
  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.mistakesLabel, '${_g.mistakes}'),
    RoundStat(l.comboLabel, '×${_g.combo.toStringAsFixed(1)}'),
  ];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      QuadraBoard(controller: controller, enabled: enabled, hint: showHint);

  @override
  Widget? buildControls(BuildContext context, {required bool enabled}) => QuadraControls(
    controller: controller,
    enabled: enabled,
    notesLabel: context.l10n.quadraNotes,
    eraseLabel: context.l10n.quadraErase,
    hint: showHint,
  );

  /// Dica: marca as casas cujas anotações não têm a resposta certa. Sem
  /// erro, a mãozinha mostra a casa mais fácil.
  @override
  int? hint() {
    final p = _g.puzzle;
    final wrong = {
      for (var i = 0; i < p.cellCount; i++)
        if (_g.value(i) == 0 && _g.notes[i] != 0 && _g.notes[i] & (1 << (p.solution[i] - 1)) == 0)
          i,
    };
    if (wrong.isEmpty) {
      final easy = _g.easiestCell();
      if (easy == null) return null;
      controller.select(easy);
      return super.hint();
    }
    controller.showWrongNotes(wrong);
    return wrong.length;
  }

  @override
  List<String> get itemIds => const ['reveal'];

  @override
  bool useItem(String id) {
    if (id != 'reveal' || _g.reveal(controller.selected) == null) return false;
    controller.refresh();
    return true;
  }

  @override
  Object? get extraState => [for (final n in _g.notes) n];
  @override
  void restoreExtra(Object? state) {
    if (state is! List || state.length != _g.notes.length) return;
    for (var i = 0; i < state.length; i++) {
      if (state[i] case final int v when _g.value(i) == 0) _g.notes[i] = v;
    }
    controller.refresh();
  }

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    controller.dispose();
    super.dispose();
  }
}

class QuadraModule implements ScoreGameModule {
  const QuadraModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: quadraGameId, icon: Icons.grid_on, color: quadraColor);

  @override
  String name(BuildContext context) => context.l10n.gameQuadraName;
  @override
  String tagline(BuildContext context) => context.l10n.gameQuadraTagline;

  @override
  List<ScoreOption> get sizes =>
      squareSizes(const [4, 6, 8, 9, 12, 16, 25], massiveFrom: _massiveFrom);
  @override
  List<ScoreOption> get rules => const [];
  @override
  String get defaultSize => '9';

  @override
  Widget buildPlay(BuildContext context, GameSession session) => ScorePlayScreen(
    definition: const QuadraDefinition(),
    module: this,
    session: session,
    title: name(context),
  );
}

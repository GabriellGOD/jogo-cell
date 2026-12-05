import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/play/score_round.dart';
import '../../core/play/score_variant.dart';
import '../../features/play/score_play_screen.dart';
import 'logic/funde.dart';
import 'ui/board.dart';

const fundeGameId = 'funde';
const _massiveFrom = 10;

String fundeRuleName(AppLocalizations l, FundeRule r) => switch (r) {
  FundeRule.dobro => l.fundeRuleDobro,
  FundeRule.trio => l.fundeRuleTrio,
  FundeRule.fibo => l.fundeRuleFibo,
  FundeRule.muralha => l.fundeRuleMuralha,
};

String fundeRuleDesc(AppLocalizations l, FundeRule r) => switch (r) {
  FundeRule.dobro => l.fundeRuleDobroDesc,
  FundeRule.trio => l.fundeRuleTrioDesc,
  FundeRule.fibo => l.fundeRuleFiboDesc,
  FundeRule.muralha => l.fundeRuleMuralhaDesc,
};

class FundeDefinition implements ScoreDefinition {
  const FundeDefinition();

  @override
  String get gameId => fundeGameId;
  @override
  String get seedPrefix => 'FU1';
  @override
  String howTo(AppLocalizations l) => l.fundeHowTo;

  @override
  String dailyVariant(DateTime day) =>
      scoreVariant(FundeRule.values[dayNumber(day) % FundeRule.values.length].name, '10');
  @override
  int dailySeed(DateTime day) => scoreDailySeed(day, 0xF1);

  @override
  String variantLabel(BuildContext context, String variant) {
    final v = parseScoreVariant(variant);
    final rule = FundeRule.values.byName(v.rule!);
    return '${fundeRuleName(context.l10n, rule)} · '
        '${sizeText(context, v.size, massive: v.size >= _massiveFrom)}';
  }

  @override
  Future<ScoreRound> createRound({
    required String variant,
    required int seed,
    List<int>? replay,
    required GameFeedback feedback,
  }) async {
    final v = parseScoreVariant(variant);
    final rule = FundeRule.values.byName(v.rule!);
    final g = replay == null
        ? FundeGame(size: v.size, rule: rule, seed: seed)
        : FundeGame.replayed(v.size, rule, seed, replay);
    return FundeRound(FundeController(g, feedback: feedback));
  }
}

class FundeRound extends ScoreRound {
  FundeRound(this.controller) {
    controller.addListener(notifyListeners);
  }

  final FundeController controller;
  FundeGame get _g => controller.game;

  @override
  int get score => _g.score;
  @override
  int get moves => _g.moves;
  @override
  bool get isOver => _g.isOver;
  @override
  List<int> get replay => _g.replay;
  @override
  List<RoundStat> stats(AppLocalizations l) => [RoundStat(l.fundeBestTile, '${_g.bestTile}')];

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      FundeBoard(controller: controller, enabled: enabled, hint: showHint ? _hint() : null);

  /// Direção que junta mais (ou qualquer uma que mexa as peças).
  int? _hint() {
    final g = _g;
    int? best;
    var bestGain = -1;
    for (var d = 0; d < 4; d++) {
      try {
        final t = FundeGame.replayed(g.size, g.rule, g.seed, [...g.replay, d]);
        if (t.score - g.score > bestGain) {
          bestGain = t.score - g.score;
          best = d;
        }
      } on FormatException {
        // Essa direção não mexe nada.
      }
    }
    return best;
  }

  @override
  List<String> get itemIds => const ['undo', 'hammer'];

  @override
  bool useItem(String id) {
    final ok = switch (id) {
      'undo' => _g.undo(),
      'hammer' => _g.hammer(),
      _ => false,
    };
    if (ok) controller.refresh();
    return ok;
  }

  @override
  bool get canRevive => _g.canRevive;
  @override
  void revive() {
    _g.revive();
    controller.refresh();
  }

  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    controller.dispose();
    super.dispose();
  }
}

class FundeModule implements ScoreGameModule {
  const FundeModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: fundeGameId, icon: Icons.merge_type, color: fundeColor);

  @override
  String name(BuildContext context) => context.l10n.gameFundeName;
  @override
  String tagline(BuildContext context) => context.l10n.gameFundeTagline;

  @override
  List<ScoreOption> get sizes => squareSizes(const [4, 5, 6, 8, 10, 12], massiveFrom: _massiveFrom);

  @override
  List<ScoreOption> get rules => [
    for (final r in FundeRule.values)
      ScoreOption(
        r.name,
        (c) => fundeRuleName(c.l10n, r),
        description: (c) => fundeRuleDesc(c.l10n, r),
      ),
  ];

  @override
  String get defaultSize => '4';

  @override
  Widget buildPlay(BuildContext context, GameSession session) => ScorePlayScreen(
    definition: const FundeDefinition(),
    module: this,
    session: session,
    title: name(context),
  );
}

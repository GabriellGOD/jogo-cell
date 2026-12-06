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
      scoreVariant(FundeRule.values[dayNumber(day) % FundeRule.values.length].name, '5');
  @override
  int dailySeed(DateTime day) => scoreDailySeed(day, 0xF1);

  static final _goals = <int, DailyGoal>{};

  /// Meta: a maior peça que o robô fez com a seed do dia.
  @override
  DailyGoal dailyGoal(DateTime day) => _goals.putIfAbsent(dayNumber(day), () {
    final v = parseScoreVariant(dailyVariant(day));
    final t = fundeDailyTarget(v.size, FundeRule.values.byName(v.rule!), dailySeed(day));
    return DailyGoal(
      kind: DailyGoalKind.tile,
      target: t.target,
      moveLimit: t.moveLimit,
      botMoves: t.botMoves,
    );
  });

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
  int goalProgress(DailyGoalKind kind) => _g.peak;

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) => FundeBoard(
    controller: controller,
    enabled: enabled,
    hint: showHint ? fundeBotMove(_g) : null,
    aim: aim,
  );

  @override
  List<String> get itemIds => const ['undo', 'hammer', 'bomb', 'upgrade', 'reshuffle'];

  static FundeItem? _targeted(String id) => switch (id) {
    'hammer' => FundeItem.hammer,
    'bomb' => FundeItem.bomb,
    'upgrade' => FundeItem.upgrade,
    _ => null,
  };

  @override
  bool itemNeedsTarget(String id) => _targeted(id) != null;

  @override
  Set<int> itemArea(String id, int cell) {
    final item = _targeted(id);
    if (item == null) return const {};
    return {
      for (final c in _g.itemArea(item, cell))
        if (_g.at(c) != null) c,
    };
  }

  @override
  Set<int> itemReach(String id, int cell) {
    final item = _targeted(id);
    return item == null ? const {} : _g.itemArea(item, cell);
  }

  @override
  bool useItemAt(String id, int cell) {
    final item = _targeted(id);
    if (item == null || !_g.useItemAt(item, cell)) return false;
    controller.refresh(animate: true);
    return true;
  }

  @override
  bool useItem(String id) {
    final ok = switch (id) {
      'undo' => _g.undo(),
      'reshuffle' => _g.mix(),
      _ => false,
    };
    if (ok) controller.refresh(animate: id == 'reshuffle');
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

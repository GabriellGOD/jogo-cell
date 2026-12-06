import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/play/score_round.dart';
import '../../core/play/score_variant.dart';
import '../../features/play/score_play_screen.dart';
import 'logic/sobe.dart';
import 'ui/board.dart';

const sobeGameId = 'sobe';
const _massiveFrom = 10;

String _sizeLabel(BuildContext c, int cols) {
  final t = '$cols×${sobeRows(cols)}';
  return cols >= _massiveFrom ? '$t · ${c.l10n.sizeMassive}' : t;
}

class SobeDefinition implements ScoreDefinition {
  const SobeDefinition();

  @override
  String get gameId => sobeGameId;
  @override
  String get seedPrefix => 'SB$sobeGeneratorVersion';
  @override
  String howTo(AppLocalizations l) => l.sobeHowTo;

  /// Diário difícil, sem ser massivo: 5 colunas (pouco espaço).
  @override
  String dailyVariant(DateTime day) => '5';
  @override
  int dailySeed(DateTime day) => scoreDailySeed(day, 0x5B);

  static final _goals = <int, DailyGoal>{};

  /// Meta: o maior bloco que o robô fez com a seed do dia.
  @override
  DailyGoal dailyGoal(DateTime day) => _goals.putIfAbsent(dayNumber(day), () {
    final t = sobeDailyTarget(parseScoreVariant(dailyVariant(day)).size, dailySeed(day));
    return DailyGoal(
      kind: DailyGoalKind.tile,
      target: t.target,
      moveLimit: t.moveLimit,
      botMoves: t.botMoves,
    );
  });

  @override
  String variantLabel(BuildContext context, String variant) =>
      _sizeLabel(context, parseScoreVariant(variant).size);

  @override
  Future<ScoreRound> createRound({
    required String variant,
    required int seed,
    List<int>? replay,
    required GameFeedback feedback,
  }) async {
    final cols = parseScoreVariant(variant).size;
    final g = replay == null
        ? SobeGame(cols: cols, seed: seed)
        : SobeGame.replayed(cols, seed, replay);
    return SobeRound(SobeController(g, feedback: feedback));
  }
}

class SobeRound extends ScoreRound {
  SobeRound(this.controller) {
    controller.game.recordSteps = true;
    controller.addListener(notifyListeners);
  }

  final SobeController controller;
  SobeGame get _g => controller.game;

  @override
  int get score => _g.score;
  @override
  int get moves => _g.moves;
  @override
  bool get isOver => _g.isOver;
  @override
  List<int> get replay => _g.replay;
  @override
  List<RoundStat> stats(AppLocalizations l) => [RoundStat(l.fundeBestTile, sobeLabel(_g.bestTile))];

  @override
  int goalProgress(DailyGoalKind kind) => _g.bestTile;

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) => SobeBoard(
    controller: controller,
    enabled: enabled,
    hint: showHint ? sobeBotMove(_g) : null,
    aim: aim,
  );

  @override
  List<String> get itemIds => const ['undo', 'hammer', 'bomb', 'upgrade', 'reshuffle'];

  static SobeItem? _targeted(String id) => switch (id) {
    'hammer' => SobeItem.hammer,
    'bomb' => SobeItem.bomb,
    'upgrade' => SobeItem.upgrade,
    _ => null,
  };

  @override
  bool itemNeedsTarget(String id) => _targeted(id) != null;

  Set<int> _cells(Set<(int, int)> s) => {for (final (c, r) in s) r * _g.cols + c};

  @override
  Set<int> itemArea(String id, int cell) {
    final item = _targeted(id);
    return item == null ? const {} : _cells(_g.itemArea(item, cell));
  }

  @override
  Set<int> itemReach(String id, int cell) {
    final item = _targeted(id);
    return item == null ? const {} : _cells(_g.itemReach(item, cell));
  }

  @override
  bool useItemAt(String id, int cell) {
    final item = _targeted(id);
    if (item == null || !_g.useItemAt(item, cell)) return false;
    controller.refresh();
    return true;
  }

  @override
  bool useItem(String id) {
    final ok = switch (id) {
      'undo' => _g.undo(),
      'reshuffle' => _g.mix(),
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

class SobeModule implements ScoreGameModule {
  const SobeModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: sobeGameId, icon: Icons.vertical_align_top_rounded, color: sobeColor);

  @override
  String name(BuildContext context) => context.l10n.gameSobeName;
  @override
  String tagline(BuildContext context) => context.l10n.gameSobeTagline;

  @override
  List<ScoreOption> get sizes => [
    for (final n in const [4, 5, 6, 8, 10, 12])
      ScoreOption('$n', (c) => _sizeLabel(c, n), massive: n >= _massiveFrom),
  ];

  @override
  List<ScoreOption> get rules => const [];

  @override
  String get defaultSize => '5';

  @override
  Widget buildPlay(BuildContext context, GameSession session) => ScorePlayScreen(
    definition: const SobeDefinition(),
    module: this,
    session: session,
    title: name(context),
  );
}

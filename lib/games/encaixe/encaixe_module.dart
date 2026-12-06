import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/games/game_module.dart';
import '../../core/play/score_round.dart';
import '../../core/play/score_variant.dart';
import '../../features/play/score_play_screen.dart';
import 'logic/encaixe.dart';
import 'ui/board.dart';

const encaixeGameId = 'encaixe';
const _massiveFrom = 14;

class EncaixeDefinition implements ScoreDefinition {
  const EncaixeDefinition();

  @override
  String get gameId => encaixeGameId;
  @override
  String get seedPrefix => 'EN1';
  @override
  String howTo(AppLocalizations l) => l.encaixeHowTo;
  @override
  String dailyVariant(DateTime day) => '8';
  @override
  int dailySeed(DateTime day) => scoreDailySeed(day, 0xE1);

  static final _goals = <int, DailyGoal>{};

  /// Meta: as linhas que o robô limpou com as peças do dia.
  @override
  DailyGoal dailyGoal(DateTime day) => _goals.putIfAbsent(dayNumber(day), () {
    final t = encaixeDailyTarget(parseScoreVariant(dailyVariant(day)).size, dailySeed(day));
    return DailyGoal(
      kind: DailyGoalKind.lines,
      target: t.target,
      moveLimit: t.moveLimit,
      botMoves: t.botMoves,
    );
  });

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
    final size = parseScoreVariant(variant).size;
    final g = replay == null
        ? EncaixeGame(size: size, seed: seed)
        : EncaixeGame.replayed(size, seed, replay);
    return EncaixeRound(EncaixeController(g, feedback: feedback));
  }
}

class EncaixeRound extends ScoreRound {
  EncaixeRound(this.controller) {
    controller.addListener(notifyListeners);
  }

  final EncaixeController controller;
  EncaixeGame get _g => controller.game;

  @override
  int get score => _g.score;
  @override
  int get moves => _g.moves;
  @override
  bool get isOver => _g.isOver;
  @override
  List<int> get replay => _g.replay;
  @override
  List<RoundStat> stats(AppLocalizations l) => [
    RoundStat(l.encaixeLines, '${_g.lines}'),
    RoundStat(l.encaixeTurns, '${_g.rotations}'),
  ];

  @override
  int goalProgress(DailyGoalKind kind) => _g.lines;

  @override
  Widget buildBoard(BuildContext context, {required bool enabled}) =>
      EncaixeBoard(controller: controller, enabled: enabled, hint: showHint, aim: aim);

  @override
  List<String> get itemIds => const ['shuffle', 'hammer', 'bomb', 'line'];

  static EncaixeItem? _targeted(String id) => switch (id) {
    'hammer' => EncaixeItem.hammer,
    'bomb' => EncaixeItem.bomb,
    'line' => EncaixeItem.line,
    _ => null,
  };

  @override
  bool itemNeedsTarget(String id) => _targeted(id) != null;

  @override
  Set<int> itemArea(String id, int cell) {
    final item = _targeted(id);
    return item == null ? const {} : _g.itemArea(item, cell);
  }

  @override
  Set<int> itemReach(String id, int cell) {
    final item = _targeted(id);
    return item == null ? const {} : _g.itemReach(item, cell);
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
      'shuffle' => _g.shuffle(),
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

class EncaixeModule implements ScoreGameModule {
  const EncaixeModule();

  @override
  GameManifest get manifest =>
      const GameManifest(id: encaixeGameId, icon: Icons.grid_view_rounded, color: encaixeColor);

  @override
  String name(BuildContext context) => context.l10n.gameEncaixeName;
  @override
  String tagline(BuildContext context) => context.l10n.gameEncaixeTagline;

  @override
  List<ScoreOption> get sizes => squareSizes(const [8, 10, 12, 16, 20], massiveFrom: _massiveFrom);
  @override
  List<ScoreOption> get rules => const [];
  @override
  String get defaultSize => '8';

  @override
  Widget buildPlay(BuildContext context, GameSession session) => ScorePlayScreen(
    definition: const EncaixeDefinition(),
    module: this,
    session: session,
    title: name(context),
  );
}

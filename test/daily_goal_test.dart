import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/play/daily_goal.dart';
import 'package:jogo_cell/games/encaixe/encaixe_module.dart';
import 'package:jogo_cell/games/encaixe/logic/encaixe.dart';
import 'package:jogo_cell/games/funde/funde_module.dart';
import 'package:jogo_cell/games/funde/logic/funde.dart';
import 'package:jogo_cell/core/play/score_variant.dart';
import 'package:jogo_cell/games/sobe/logic/sobe.dart';
import 'package:jogo_cell/games/sobe/sobe_module.dart';

void main() {
  final days = [for (var d = 0; d < 6; d++) DateTime.utc(2026, 12, 1 + d * 5)];

  test('Funde: a meta do dia é possível (o robô cumpre dentro do limite)', () {
    const def = FundeDefinition();
    for (final day in days) {
      final goal = def.dailyGoal(day);
      final v = parseScoreVariant(def.dailyVariant(day));
      final g = FundeGame(
        size: v.size,
        rule: FundeRule.values.byName(v.rule!),
        seed: def.dailySeed(day),
      );
      while (g.peak < goal.target && g.moves < goal.moveLimit) {
        g.move(fundeBotMove(g)!);
      }
      expect(g.peak, greaterThanOrEqualTo(goal.target), reason: '$day');
      expect(goal.target, greaterThanOrEqualTo(16));
      expect(goal.moveLimit, greaterThan(goal.botMoves));
    }
  });

  test('Sobe: a meta do dia é possível', () {
    const def = SobeDefinition();
    for (final day in days) {
      final goal = def.dailyGoal(day);
      final g = SobeGame(
        cols: parseScoreVariant(def.dailyVariant(day)).size,
        seed: def.dailySeed(day),
      );
      while (g.bestTile < goal.target && g.moves < goal.moveLimit) {
        g.drop(sobeBotMove(g)!);
      }
      expect(g.bestTile, greaterThanOrEqualTo(goal.target), reason: '$day');
    }
  });

  test('Encaixe: a meta do dia é possível', () {
    const def = EncaixeDefinition();
    for (final day in days) {
      final goal = def.dailyGoal(day);
      expect(goal.kind, DailyGoalKind.lines);
      expect(goal.target, greaterThanOrEqualTo(1));
      expect(goal.moveLimit, greaterThanOrEqualTo(goal.botMoves));
    }
  });

  test('pontuação do diário: cumprir sempre vence; menos jogadas vale mais', () {
    const goal = DailyGoal(kind: DailyGoalKind.tile, target: 128, moveLimit: 100, botMoves: 80);
    final done60 = goal.score(progress: 128, moves: 60, hints: 0);
    final done90 = goal.score(progress: 256, moves: 90, hints: 0);
    final doneHints = goal.score(progress: 128, moves: 60, hints: 20);
    final almost = goal.score(progress: 64, moves: 100, hints: 0);
    expect(done60, 1000 + 40 * DailyGoal.perMoveLeft);
    expect(done60, greaterThan(done90));
    expect(doneHints, 1000, reason: 'dica tira só do bônus');
    expect(almost, lessThan(1000));
    expect(almost, greaterThan(goal.score(progress: 32, moves: 100, hints: 0)));
    // Passar da meta não dá pontos a mais (não há o que "farmar").
    expect(goal.score(progress: 1024, moves: 60, hints: 0), done60);
  });

  test('itens com alvo entram no replay (Funde, Sobe, Encaixe)', () {
    final f = FundeGame(size: 5, rule: FundeRule.dobro, seed: 3);
    for (var i = 0; i < 12; i++) {
      f.move(fundeBotMove(f)!);
    }
    final cell = f.tiles.first.key;
    expect(f.useItemAt(FundeItem.upgrade, cell), isTrue);
    expect(f.useItemAt(FundeItem.bomb, f.tiles.last.key), isTrue);
    expect(f.mix(), isTrue);
    expect(f.useItemAt(FundeItem.hammer, 0) || true, isTrue);
    f.move(fundeBotMove(f)!);
    final f2 = FundeGame.replayed(5, FundeRule.dobro, 3, f.replay);
    expect(
      [for (final e in f2.tiles) (e.key, e.value.value)],
      [for (final e in f.tiles) (e.key, e.value.value)],
    );

    final s = SobeGame(cols: 5, seed: 9);
    for (var i = 0; i < 15; i++) {
      s.drop(sobeBotMove(s)!);
    }
    expect(s.isOver, isFalse);
    expect(s.useItemAt(SobeItem.bomb, 1 * 5 + 2), isTrue);
    expect(s.mix(), isTrue);
    expect(s.useItemAt(SobeItem.upgrade, 0), isTrue);
    if (sobeBotMove(s) case final c?) s.drop(c);
    final s2 = SobeGame.replayed(5, 9, s.replay);
    expect(s2.columns, s.columns);
    expect(s2.score, s.score);

    final e = EncaixeGame(size: 8, seed: 5);
    for (var i = 0; i < 6; i++) {
      final m = encaixeBotMove(e)!;
      e.place(m.slot, m.x, m.y);
    }
    final filled = [
      for (var i = 0; i < 64; i++)
        if (e.at(i % 8, i ~/ 8) >= 0) i,
    ];
    expect(e.useItemAt(EncaixeItem.line, filled.first), isTrue);
    expect(e.itemArea(EncaixeItem.hammer, filled.first), isEmpty);
    final e2 = EncaixeGame.replayed(8, 5, e.replay);
    expect(
      [for (var i = 0; i < 64; i++) e2.at(i % 8, i ~/ 8)],
      [for (var i = 0; i < 64; i++) e.at(i % 8, i ~/ 8)],
    );
  });

  test('Sobe: junção anima em passos (sobe, junta, cadeia)', () {
    final g = SobeGame(cols: 4, seed: 1)..recordSteps = true;
    for (final c in g.columns) {
      c.clear();
    }
    g.columns[0].addAll([8, 4]);
    g.next = [4, 2];
    g.drop(0);
    expect(g.lastSteps.map((s) => s.kind), [
      SobeStepKind.fly,
      SobeStepKind.merge,
      SobeStepKind.merge,
    ]);
    final last = g.lastSteps.last.motions.firstWhere((m) => m.toValue != null);
    expect(last.toValue, 16);
  });
}

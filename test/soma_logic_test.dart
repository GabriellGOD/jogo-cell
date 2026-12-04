import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/games/soma/logic/levels.dart';
import 'package:jogo_cell/games/soma/logic/soma.dart';

void main() {
  test('as 250 fases da trilha fecham com a solução de referência', () {
    for (var n = 1; n <= trailLength; n++) {
      final p = somaCampaignLevel(stageDifficulty(n), stageLevel(n));
      final g = SomaGame(p);
      expect(g.isSolved, isFalse, reason: 'fase $n começa resolvida');
      for (final i in p.solution) {
        g.toggle(i);
      }
      expect(g.isSolved, isTrue, reason: 'fase $n');
      for (var k = 0; k < p.size; k++) {
        expect(p.rowTargets[k], greaterThan(0));
        expect(p.colTargets[k], greaterThan(0));
      }
    }
  });

  test('qualquer combinação que bate os totais vale', () {
    const p = SomaPuzzle(
      size: 2,
      values: [1, 1, 1, 1],
      rowTargets: [1, 1],
      colTargets: [1, 1],
      solution: {0, 3},
    );
    final g = SomaGame(p)
      ..toggle(1)
      ..toggle(2);
    expect(g.isSolved, isTrue);
  });

  test('desfazer e replay', () {
    final p = somaCampaignLevel(Difficulty.hard, 5);
    final g = SomaGame(p)..toggle(0);
    g.undo();
    expect(g.filledCount, 0);
    for (final i in p.solution) {
      g.toggle(i);
    }
    expect(SomaGame.replayed(p, g.replay).isSolved, isTrue);
  });

  test('determinístico e crescente', () {
    expect(
      somaCampaignLevel(Difficulty.medium, 9).values,
      somaCampaignLevel(Difficulty.medium, 9).values,
    );
    expect(
      somaCampaignLevel(Difficulty.competitive, 50).size,
      greaterThan(somaCampaignLevel(Difficulty.easy, 1).size),
    );
  });
}

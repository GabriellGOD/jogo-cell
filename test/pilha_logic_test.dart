import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/random/pcg32.dart';
import 'package:jogo_cell/games/pilha/logic/levels.dart';
import 'package:jogo_cell/games/pilha/logic/pilha.dart';

void main() {
  test('as 1000 fases da trilha têm solução pelas regras reais', () {
    for (var n = 1; n <= trailLength; n++) {
      final p = pilhaCampaignLevel(stageDifficulty(n), stageLevel(n));
      expect(p.tiles.length, greaterThan(0), reason: 'fase $n');
      expect(p.tiles.length.isEven, isTrue);
      final g = PilhaGame(p);
      for (final (a, b) in p.solution) {
        expect(g.removePair(a, b), isTrue, reason: 'fase $n');
      }
      expect(g.isSolved, isTrue, reason: 'fase $n');
    }
  });

  test('peça coberta ou presa dos dois lados não está livre', () {
    const p = PilhaPuzzle(
      width: 3,
      height: 1,
      tiles: [
        PilhaTile(x: 0, y: 0, z: 0, symbol: 1),
        PilhaTile(x: 1, y: 0, z: 0, symbol: 2),
        PilhaTile(x: 2, y: 0, z: 0, symbol: 1),
        PilhaTile(x: 2, y: 0, z: 1, symbol: 2),
      ],
      solution: [],
    );
    final g = PilhaGame(p);
    expect(g.isFree(0), isTrue);
    expect(g.isFree(1), isFalse); // vizinhos dos dois lados
    expect(g.isFree(2), isFalse); // coberta
    expect(g.isFree(3), isTrue);
    expect(g.tapTile(1), PilhaTap.blocked);
    expect(g.tapTile(0), PilhaTap.selected);
    expect(g.tapTile(3), PilhaTap.selected); // símbolo diferente: troca a seleção
    expect(g.isStuck, isTrue);
    g.selected = null;
  });

  test('par igual sai; desfazer volta; replay reproduz', () {
    final p = pilhaCampaignLevel(Difficulty.medium, 10);
    final g = PilhaGame(p);
    final (a, b) = p.solution.first;
    expect(g.tapTile(a), PilhaTap.selected);
    expect(g.tapTile(b), PilhaTap.matched);
    expect(g.remaining, p.tiles.length - 2);
    g.undo();
    expect(g.remaining, p.tiles.length);
    for (final (x, y) in p.solution) {
      g.removePair(x, y);
    }
    expect(PilhaGame.replayed(p, g.replay).isSolved, isTrue);
  });

  test('determinístico', () {
    final a = pilhaCampaignLevel(Difficulty.extreme, 3);
    final b = pilhaCampaignLevel(Difficulty.extreme, 3);
    expect([for (final t in a.tiles) t.symbol], [for (final t in b.tiles) t.symbol]);
  });

  test('dificuldade sobe e armadilhas aparecem', () {
    double stuckRate(int n) {
      final p = pilhaCampaignLevel(stageDifficulty(n), stageLevel(n));
      final rng = Pcg32(n);
      var stuck = 0;
      for (var t = 0; t < 100; t++) {
        final g = PilhaGame(p);
        while (!g.isSolved && !g.isStuck) {
          final free = [
            for (var i = 0; i < p.tiles.length; i++)
              if (g.isFree(i)) i,
          ];
          final pairs = <(int, int)>[];
          for (var i = 0; i < free.length; i++) {
            for (var j = i + 1; j < free.length; j++) {
              if (p.tiles[free[i]].symbol == p.tiles[free[j]].symbol) pairs.add((free[i], free[j]));
            }
          }
          final (a, b) = pairs[rng.nextInt(pairs.length)];
          g.removePair(a, b);
        }
        if (g.isStuck) stuck++;
      }
      return stuck / 100;
    }

    final early = stuckRate(1), late = stuckRate(trailLength);
    // ignore: avoid_print
    print(
      'travas ao acaso: fase 1 $early, 400 ${stuckRate(400)}, 700 ${stuckRate(700)}, fim $late',
    );
    expect(late, greaterThan(early));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/random/pcg32.dart';
import 'package:jogo_cell/games/sobe/logic/sobe.dart';

SobeGame _empty(int cols) {
  final g = SobeGame(cols: cols, seed: 1);
  for (final c in g.columns) {
    c.clear();
  }
  return g;
}

void main() {
  test('bloco sobe e junta com o igual de cima, em cadeia', () {
    final g = _empty(4);
    g.columns[0].addAll([8, 4]);
    g.next = [4, 2];
    expect(g.drop(0), isTrue);
    // 4 + 4 = 8 (fica no lugar de cima), e 8 + 8 = 16.
    expect(g.columns[0], [16]);
    expect(g.score, 8 + 16);
    expect(g.lastMerges.length, 2);
  });

  test('encostando em três iguais de uma vez vale ×8 e fica em cima', () {
    final g = _empty(3);
    g.columns[0].addAll([4, 2]);
    g.columns[1].add(2);
    g.columns[2].addAll([8, 2]);
    g.next = [2, 2];
    expect(g.drop(1), isTrue);
    // O 2 lançado encosta no 2 de cima e nos dois dos lados.
    expect(g.columns, [
      [4],
      [16],
      [8],
    ]);
  });

  test('coluna cheia só aceita bloco que junta; sem lugar, acaba', () {
    final g = _empty(1);
    final rows = g.rows;
    for (var r = 0; r < rows; r++) {
      g.columns[0].add(r.isEven ? 2 : 4);
    }
    g.next = [8, 8];
    expect(g.accepts(0), isFalse);
    expect(g.isOver, isTrue);
    g.revive();
    expect(g.isOver, isFalse);
  });

  test('partidas ao acaso terminam e o replay reproduz tudo', () {
    for (var seed = 0; seed < 20; seed++) {
      final g = SobeGame(cols: 5, seed: seed);
      final rng = Pcg32(seed);
      var guard = 0;
      while (!g.isOver && guard++ < 5000) {
        final ok = [for (var c = 0; c < g.cols; c++) if (g.accepts(c)) c];
        g.drop(ok[rng.nextInt(ok.length)]);
        if (guard % 37 == 0) g.undo();
      }
      expect(g.isOver, isTrue, reason: 'seed $seed');
      final r = SobeGame.replayed(5, seed, g.replay);
      expect(r.score, g.score);
      expect(r.columns, g.columns);
    }
  });

  test('martelo quebra os três menores', () {
    final g = _empty(3);
    g.columns[0].addAll([64, 2]);
    g.columns[1].addAll([32, 4]);
    g.columns[2].addAll([16, 8]);
    expect(g.hammer(), isTrue);
    expect(g.columns, [
      [64],
      [32],
      [16],
    ]);
  });
}

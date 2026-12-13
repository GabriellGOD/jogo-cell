import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/random/pcg32.dart';
import 'package:jogo_cell/games/sobe/logic/sobe.dart';

SobeGame _empty(int cols, {SobeRule rule = SobeRule.dobro}) {
  final g = SobeGame(cols: cols, seed: 1, rule: rule);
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
        final ok = [
          for (var c = 0; c < g.cols; c++)
            if (g.accepts(c)) c,
        ];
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

  group('Trio', () {
    test('dois iguais não juntam; o terceiro junta ×3', () {
      final g = _empty(3, rule: SobeRule.trio);
      g.columns[0].add(3);
      g.next = [3, 9];
      expect(g.drop(0), isTrue);
      expect(g.columns[0], [3, 3]);
      g.next = [3, 9];
      expect(g.drop(0), isTrue);
      expect(g.columns[0], [9]);
      expect(g.score, 9);
    });

    test('grupo ligado pelos lados conta: 4 iguais valem ×9, em cadeia', () {
      final g = _empty(3, rule: SobeRule.trio);
      g.columns[0].addAll([27, 3]);
      g.columns[1].add(3);
      g.columns[2].addAll([27, 3]);
      g.next = [3, 3];
      expect(g.drop(1), isTrue);
      // Quatro 3 viram 27 no topo; os três 27 da linha viram 81.
      expect(g.columns, [
        [],
        [81],
        [],
      ]);
      expect(g.score, 27 + 81);
    });

    test('coluna cheia só aceita se fechar um grupo de três', () {
      SobeGame full(List<int> last) {
        final g = _empty(3, rule: SobeRule.trio);
        for (var r = 0; r < g.rows - last.length; r++) {
          g.columns[0].add(r.isEven ? 9 : 27);
        }
        g.columns[0].addAll(last);
        g.next = [3, 3];
        return g;
      }

      expect(full([3]).accepts(0), isFalse);
      final g = full([3, 3]);
      expect(g.accepts(0), isTrue);
      expect(g.drop(0), isTrue);
      expect(g.columns[0].length, g.rows - 1);
    });

    test('valores sorteados são potências de 3', () {
      final g = SobeGame(cols: 5, seed: 7, rule: SobeRule.trio);
      bool pow3(int v) {
        while (v % 3 == 0) {
          v ~/= 3;
        }
        return v == 1;
      }

      for (var k = 0; k < 40 && !g.isOver; k++) {
        expect(pow3(g.next.first), isTrue, reason: '${g.next.first}');
        g.drop(sobeBotMove(g)!);
      }
      for (final col in g.columns) {
        expect(col.every(pow3), isTrue);
      }
    });
  });

  group('Ímã', () {
    test('sem iguais para puxar, o ímã só some', () {
      final g = _empty(4, rule: SobeRule.ima);
      g.columns[0].addAll([64, 32]);
      g.columns[1].addAll([4, 16, 2]);
      g.columns[2].addAll([8, 64, 32]);
      g.columns[3].addAll([2, 128]);
      g.next = [sobeMagnet, 2];
      expect(g.drop(1), isTrue);
      expect(g.columns[1], [4, 16, 2]);
      expect(g.score, 0);
    });

    test('puxa iguais distantes da mesma coluna e da mesma linha', () {
      final g = _empty(3, rule: SobeRule.ima);
      g.columns[0].addAll([8, 64, 8]);
      g.columns[1].addAll([32, 2, 128, 8]);
      g.columns[2].addAll([4, 16, 64]);
      g.next = [sobeMagnet, 2];
      expect(g.drop(0), isTrue);
      // O ímã pega o 8 de cima e puxa o 8 do topo da coluna e o 8 da mesma
      // linha: 3 blocos de 8 valem 16, no topo da coluna. O ímã some.
      expect(g.columns, [
        [16, 64],
        [32, 2, 128],
        [4, 16, 64],
      ]);
      expect(g.score, 16);
    });

    test('cabe até em coluna cheia', () {
      final g = _empty(3, rule: SobeRule.ima);
      for (var r = 0; r < g.rows; r++) {
        g.columns[0].add(r.isEven ? 2 : 4);
      }
      g.next = [sobeMagnet, 8];
      expect(g.accepts(0), isTrue);
      expect(g.drop(0), isTrue);
      expect(g.columns[0].length, lessThan(g.rows));
    });

    test('aparece de vez em quando, nunca dois seguidos', () {
      final g = SobeGame(cols: 6, seed: 3, rule: SobeRule.ima);
      var magnets = 0;
      var prev = 0;
      for (var k = 0; k < 400 && !g.isOver; k++) {
        final v = g.next.first;
        if (v == sobeMagnet) {
          magnets++;
          expect(prev, isNot(sobeMagnet));
        }
        prev = v;
        g.drop(sobeBotMove(g)!);
      }
      expect(magnets, greaterThan(0));
    });
  });

  test('Trio e Ímã: partidas ao acaso terminam e o replay reproduz tudo', () {
    for (final rule in [SobeRule.trio, SobeRule.ima]) {
      for (var seed = 0; seed < 15; seed++) {
        final g = SobeGame(cols: 5, seed: seed, rule: rule);
        final rng = Pcg32(seed);
        var guard = 0;
        while (!g.isOver && guard++ < 5000) {
          final ok = [
            for (var c = 0; c < g.cols; c++)
              if (g.accepts(c)) c,
          ];
          g.drop(ok[rng.nextInt(ok.length)]);
          if (guard % 37 == 0) g.undo();
        }
        expect(g.isOver, isTrue, reason: '$rule seed $seed');
        final r = SobeGame.replayed(5, seed, g.replay, rule: rule);
        expect(r.score, g.score);
        expect(r.columns, g.columns);
      }
    }
  });
}

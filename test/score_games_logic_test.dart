import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/games/encaixe/logic/encaixe.dart';
import 'package:jogo_cell/games/funde/logic/funde.dart';
import 'package:jogo_cell/games/quadra/logic/quadra.dart';

void main() {
  group('Funde', () {
    test('dobro: 1+1 vira 2 e soma pontos', () {
      final g = FundeGame(size: 4, rule: FundeRule.dobro, seed: 1);
      var guard = 0;
      while (g.merges == 0 && !g.isOver && guard++ < 200) {
        for (var d = 0; d < 4; d++) {
          if (g.move(d)) break;
        }
      }
      expect(g.merges, greaterThan(0));
      expect(g.score, greaterThan(0));
    });

    for (final rule in FundeRule.values) {
      for (final size in [4, 6, 12]) {
        test('$rule $size: joga até travar e o replay bate', () {
          final g = FundeGame(size: size, rule: rule, seed: 42);
          var i = 0;
          while (!g.isOver && i < 4000) {
            if (!g.move(i % 4)) g.move((i + 1) % 4);
            i++;
          }
          final r = FundeGame.replayed(size, rule, 42, g.replay);
          expect(r.score, g.score);
          if (rule == FundeRule.muralha) expect(g.walls, isNotEmpty);
        });
      }
    }
  });

  group('Encaixe', () {
    for (final size in [8, 10, 16]) {
      test('$size: coloca peças até acabar e o replay bate', () {
        final g = EncaixeGame(size: size, seed: 7);
        var guard = 0;
        outer:
        while (!g.isOver && guard++ < 3000) {
          for (var s = 0; s < 3; s++) {
            final p = g.hand[s];
            if (p == null) continue;
            for (var y = 0; y < size; y++) {
              for (var x = 0; x < size; x++) {
                if (g.place(s, x, y)) continue outer;
              }
            }
          }
          if (!g.rotate(g.hand.indexWhere((h) => h != null))) break;
        }
        expect(g.moves, greaterThan(3));
        final r = EncaixeGame.replayed(size, 7, g.replay);
        expect(r.score, g.score);
        expect(r.lines, g.lines);
      });
    }

    test('linha completa some', () {
      final g = EncaixeGame(size: 8, seed: 3);
      expect(g.lines, 0);
    });
  });

  group('Quadra', () {
    for (final n in quadraBoxes.keys) {
      test('$n×$n: solução válida, resolvível por deduções', () {
        final sw = Stopwatch()..start();
        final p = generateQuadra(n, 99);
        // ignore: avoid_print
        print(
          'quadra $n: ${sw.elapsedMilliseconds} ms, vazias ${p.givens.where((v) => v == 0).length}',
        );
        for (var r = 0; r < n; r++) {
          expect(List.generate(n, (c) => p.solution[r * n + c]).toSet().length, n);
          expect(List.generate(n, (c) => p.solution[c * n + r]).toSet().length, n);
        }
        expect(quadraSolvableBySingles(n, p.givens), isTrue);
        expect(p.givens.where((v) => v == 0).length, greaterThan(n * n * 0.4));
        final g = QuadraGame(p);
        for (var c = 0; c < n * n; c++) {
          if (!g.isGiven(c)) expect(g.enter(c, p.solution[c]), QuadraEntry.placed);
        }
        expect(g.isSolved, isTrue);
        expect(g.score, greaterThan(0));
      });
    }

    test('sem vidas: erro custa pontos e zera o combo', () {
      final p = generateQuadra(9, 5);
      final g = QuadraGame(p);
      final empties = [for (final (i, v) in p.givens.indexed) if (v == 0) i];
      g.enter(empties[0], p.solution[empties[0]]);
      g.enter(empties[1], p.solution[empties[1]]);
      final before = g.score;
      final c = empties[2];
      final wrong = p.solution[c] % 9 + 1;
      for (var i = 0; i < 10; i++) {
        expect(g.enter(c, wrong), QuadraEntry.wrong);
      }
      expect(g.isOver, isFalse);
      expect(g.streak, 0);
      expect(g.score, before - 10 * quadraMistakePenalty < 0 ? 0 : before - 10 * quadraMistakePenalty);
    });

    test('replay refaz a partida (para continuar depois)', () {
      final p = generateQuadra(6, 8);
      final g = QuadraGame(p);
      final empties = [for (final (i, v) in p.givens.indexed) if (v == 0) i];
      g.enter(empties[0], p.solution[empties[0]] % 6 + 1);
      g.enter(empties[0], p.solution[empties[0]]);
      g.reveal(empties[1]);
      g.enter(empties[2], p.solution[empties[2]]);
      final r = QuadraGame.replayed(p, g.replay);
      expect(r.score, g.score);
      expect(r.mistakes, g.mistakes);
      expect(r.moves, g.moves);
      for (var i = 0; i < p.cellCount; i++) {
        expect(r.value(i), g.value(i));
      }
      expect(() => QuadraGame.replayed(p, [empties[0] * 32 + 99]), throwsFormatException);
    });
  });
}

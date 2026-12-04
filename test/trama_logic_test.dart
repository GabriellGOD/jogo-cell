import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/games/trama/logic/game.dart';
import 'package:jogo_cell/games/trama/logic/generator.dart';
import 'package:jogo_cell/games/trama/logic/levels.dart';
import 'package:jogo_cell/games/trama/logic/puzzle.dart';
import 'package:jogo_cell/games/trama/logic/scoring.dart';

/// Joga a solução de referência, um traço por cor.
TramaGame playSolution(TramaPuzzle p) {
  final g = TramaGame(p);
  for (final path in p.solution!) {
    expect(g.beginStroke(path.first), isTrue);
    for (final c in path.skip(1)) {
      g.dragTo(c);
    }
    g.endStroke();
  }
  return g;
}

// Tabuleiro 3x3 feito à mão:
// A . B
// . . .
// A . B   solução: A desce pela esquerda? não — ver abaixo.
TramaPuzzle tiny() => TramaPuzzle(
      width: 3,
      height: 2,
      // A A A
      // B B B
      pairs: const [TramaPair(0, 2), TramaPair(3, 5)],
      solution: const [[0, 1, 2], [3, 4, 5]],
    );

void main() {
  group('regras', () {
    test('liga um par e resolve', () {
      final g = playSolution(tiny());
      expect(g.isSolved, isTrue);
      expect(g.moves, 2);
    });

    test('ponta de outra cor bloqueia o caminho', () {
      final g = TramaGame(tiny());
      g.beginStroke(0);
      g.dragTo(3); // ponta de B
      g.endStroke();
      expect(g.path(0), isEmpty);
      expect(g.moves, 0); // nada mudou
    });

    test('passar por cima de outra cor corta aquele caminho', () {
      final p = TramaPuzzle(width: 3, height: 3,
          pairs: const [TramaPair(0, 6), TramaPair(1, 7)]);
      final g = TramaGame(p);
      g.beginStroke(1);
      g.dragTo(4);
      g.dragTo(7);
      g.endStroke();
      expect(g.isConnected(1), isTrue);
      g.beginStroke(0);
      g.dragTo(3);
      g.dragTo(4); // corta B
      expect(g.owner(4), 0);
      expect(g.path(1), [1]);
      g.dragTo(3); // recua: B volta
      expect(g.path(1), [1, 4, 7]);
      g.endStroke();
    });

    test('voltar sobre o próprio caminho encolhe', () {
      final g = TramaGame(tiny());
      g.beginStroke(0);
      g.dragTo(1);
      g.dragTo(0);
      expect(g.path(0), [0]);
    });

    test('tocar no meio do caminho continua dali', () {
      final g = TramaGame(tiny());
      g.beginStroke(0);
      g.dragTo(1);
      g.endStroke();
      g.beginStroke(1);
      g.dragTo(2);
      g.endStroke();
      expect(g.isConnected(0), isTrue);
      expect(g.moves, 2);
    });

    test('desfazer volta ao traço anterior', () {
      final g = playSolution(tiny());
      g.undo();
      expect(g.isConnected(1), isFalse);
      expect(g.isConnected(0), isTrue);
    });

    test('replay reproduz a partida, inclusive desfazer', () {
      final g = TramaGame(tiny());
      g.beginStroke(0);
      g.dragTo(1);
      g.endStroke();
      g.undo();
      g.beginStroke(0);
      g.dragTo(1);
      g.dragTo(2);
      g.endStroke();
      g.beginStroke(5);
      g.dragTo(4);
      g.dragTo(3);
      g.endStroke();
      final again = TramaGame.replayed(tiny(), g.replay);
      expect(again.isSolved, isTrue);
      expect(again.moves, g.moves);
    });

    test('replay adulterado é recusado', () {
      expect(() => TramaGame.replayed(tiny(), [5, 0, 1]), throwsFormatException);
      expect(() => TramaGame.replayed(tiny(), [2, 0, 99]), throwsFormatException);
    });
  });

  group('gerador', () {
    test('mesma seed gera a mesma fase', () {
      const spec = TramaSpec(width: 7, height: 7, colors: 7);
      expect(generateTrama(spec, 42).toString(), generateTrama(spec, 42).toString());
      expect(generateTrama(spec, 42).toString(), isNot(generateTrama(spec, 43).toString()));
    });

    test('a solução cobre todas as células sem sobreposição', () {
      for (var seed = 0; seed < 200; seed++) {
        final p = generateTrama(const TramaSpec(width: 6, height: 8, colors: 8), seed);
        final cells = p.solution!.expand((x) => x).toList();
        expect(cells.toSet().length, p.cellCount);
        expect(cells.length, p.cellCount);
      }
    });

    test('todas as 250 fases da campanha são solucionáveis pelas regras', () {
      for (final d in Difficulty.values) {
        for (var lvl = 1; lvl <= levelsPerDifficulty; lvl++) {
          final p = tramaCampaignLevel(d, lvl);
          final g = playSolution(p);
          expect(g.isSolved, isTrue, reason: '${d.name} $lvl');
          expect(p.pairs.any((x) => p.adjacent(x.a, x.b)), isFalse,
              reason: 'par encostado em ${d.name} $lvl');
        }
      }
    });

    test('dificuldade cresce: tabuleiros não diminuem ao longo da campanha', () {
      var last = 0;
      for (final d in Difficulty.values) {
        for (final lvl in [1, 25, 50]) {
          final p = tramaCampaignLevel(d, lvl);
          expect(p.cellCount, greaterThanOrEqualTo(last), reason: '${d.name} $lvl');
          last = p.cellCount;
        }
      }
    });

    test('campanha congelada: as fases não mudam sem querer', () {
      // Se este teste falhar, alguém mudou o gerador. Suba
      // tramaGeneratorVersion em vez de alterar as fases publicadas.
      final sig = StringBuffer();
      for (final d in Difficulty.values) {
        sig.write(tramaCampaignLevel(d, 1).toString());
        sig.write(tramaCampaignLevel(d, 50).toString());
      }
      expect(_fnv1a(sig.toString()), _frozenHash);
    });

    test('desafio diário igual para todos no mesmo dia, diferente no outro', () {
      final a = tramaDaily(DateTime.utc(2026, 12, 4, 1), Difficulty.medium);
      final b = tramaDaily(DateTime.utc(2026, 12, 4, 23), Difficulty.medium);
      final c = tramaDaily(DateTime.utc(2026, 12, 5, 1), Difficulty.medium);
      expect(a.toString(), b.toString());
      expect(a.toString(), isNot(c.toString()));
    });
  });

  group('pontuação', () {
    const s = TramaScoring();
    test('perfeito e rápido = base cheia; velocidade vale no máximo 20%', () {
      final perfect = s.score(difficulty: Difficulty.easy, moves: 5, optimalMoves: 5,
          duration: const Duration(seconds: 1), referenceTime: const Duration(seconds: 20));
      final slow = s.score(difficulty: Difficulty.easy, moves: 5, optimalMoves: 5,
          duration: const Duration(hours: 1), referenceTime: const Duration(seconds: 20));
      expect(perfect, 100);
      expect(slow, 80);
    });

    test('estrelas', () {
      expect(TramaScoring.stars(moves: 6, colors: 6), 3);
      expect(TramaScoring.stars(moves: 9, colors: 6), 2);
      expect(TramaScoring.stars(moves: 10, colors: 6), 1);
    });
  });
}

const _frozenHash = 3087283055;

int _fnv1a(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/games/pilha/logic/levels.dart';
import 'package:jogo_cell/games/pinos/logic/levels.dart';
import 'package:jogo_cell/games/saida/logic/levels.dart';
import 'package:jogo_cell/games/saida/logic/saida.dart';
import 'package:jogo_cell/games/soma/logic/levels.dart';
import 'package:jogo_cell/games/trama/logic/levels.dart';

/// O desafio diário é massivo em todos os jogos e precisa gerar rápido.
void main() {
  final seeds = [1, 2, 3, 0xDEADBEEF, 20261204];
  final cases = <String, Object Function(int)>{
    'trama': tramaDailyMassive,
    'saida': saidaDailyMassive,
    'pinos': pinosDailyMassive,
    'pilha': pilhaDailyMassive,
    'soma': somaDailyMassive,
  };
  cases.forEach((name, gen) {
    test('$name: diário massivo gera', () {
      for (final s in seeds) {
        final sw = Stopwatch()..start();
        final p = gen(s);
        // ignore: avoid_print
        if (p is SaidaPuzzle) print('  blocos ${p.blocks.length}');
        // ignore: avoid_print
        print('$name seed $s: ${sw.elapsedMilliseconds} ms');
        expect(sw.elapsedMilliseconds, lessThan(3000));
      }
    });
  });
}

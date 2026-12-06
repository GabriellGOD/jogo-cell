import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/games/saida/logic/levels.dart';
import 'package:jogo_cell/games/saida/logic/saida.dart';

void main() {
  // . > .      bloco em 1 aponta para a direita, livre
  // . v .      bloco em 4 aponta para baixo, livre
  // . ^ .      bloco em 7 aponta para cima, bloqueado pelo 4
  SaidaPuzzle small() => SaidaPuzzle(width: 3, height: 3, blocks: {
        1: const SaidaBlock(1),
        4: const SaidaBlock(2),
        7: const SaidaBlock(0),
      });

  test('bloco bloqueado conta erro e não sai', () {
    final g = SaidaGame(small());
    expect(g.tap(4), TapResult.blocked); // 7 está embaixo
    expect(g.mistakes, 1);
    expect(g.remaining, 3);
  });

  test('bloco livre sai; dois blocos que se bloqueiam não saem', () {
    final g = SaidaGame(small());
    expect(g.tap(1), TapResult.exited);
    expect(g.tap(7), TapResult.blocked); // o 4 está no caminho
    expect(g.tap(4), TapResult.blocked); // e o 7 no caminho do 4
    expect(g.isSolved, isFalse);
  });

  test('desfazer devolve o bloco; replay reproduz', () {
    final g = SaidaGame(small());
    g.tap(1);
    g.undo();
    expect(g.remaining, 3);
    final again = SaidaGame.replayed(small(), g.replay);
    expect(again.remaining, 3);
    expect(again.moves, 0);
  });

  test('bloco giratório vira a cada saída', () {
    final p = SaidaPuzzle(width: 2, height: 1, blocks: {
      0: const SaidaBlock(1, rotating: true), // aponta p/ direita (bloqueado)
      1: const SaidaBlock(1),
    });
    final g = SaidaGame(p);
    expect(g.dirOf(p.blocks[0]!), 1);
    expect(g.tap(1), TapResult.exited);
    expect(g.dirOf(p.blocks[0]!), 2); // girou: agora aponta para baixo
    expect(g.tap(0), TapResult.exited);
    expect(g.isSolved, isTrue);
  });

  test('as fases da trilha têm solução pela ordem de referência', () {
    for (final d in Difficulty.values) {
      for (var lvl = 1; lvl <= levelsPerDifficulty; lvl += 3) {
        final p = saidaCampaignLevel(d, lvl);
        final g = SaidaGame(p);
        for (final c in p.solution!) {
          expect(g.tap(c), TapResult.exited, reason: '${d.name} $lvl');
        }
        expect(g.isSolved, isTrue);
        expect(g.mistakes, 0);
      }
    }
  });

  test('determinístico por seed', () {
    final a = saidaCampaignLevel(Difficulty.hard, 7);
    final b = saidaCampaignLevel(Difficulty.hard, 7);
    expect(a.blocks.keys.toList(), b.blocks.keys.toList());
    expect(a.blocks.values.map((x) => x.dir).toList(), b.blocks.values.map((x) => x.dir).toList());
  });

  test('dificuldade sobe: mais blocos e menos blocos livres no início', () {
    final easy = saidaCampaignLevel(Difficulty.easy, 1);
    final comp = saidaCampaignLevel(Difficulty.competitive, 50);
    expect(comp.blocks.length, greaterThan(easy.blocks.length * 3));
    expect(saidaFreeShare(comp), lessThan(saidaFreeShare(easy)));
  });
}

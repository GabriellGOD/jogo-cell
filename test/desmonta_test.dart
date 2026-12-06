import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/play/rot3.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/desmonta/logic/desmonta.dart';
import 'package:jogo_cell/games/desmonta/logic/levels.dart';
import 'package:jogo_cell/games/desmonta/ui/board.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('bloco sai cheio e a solução desmonta tudo', () {
    for (final s in const [
      DesmontaSpec(w: 2, h: 2, d: 2),
      DesmontaSpec(w: 3, h: 4, d: 3),
      DesmontaSpec(w: 6, h: 9, d: 6),
    ]) {
      final p = generateDesmonta(s, 42);
      expect(p.blocks.length, s.w * s.h * s.d, reason: 'sem buracos');
      final g = DesmontaGame(p);
      for (final c in p.solution) {
        expect(g.tap(c), DesmontaTap.exited);
      }
      expect(g.isSolved, isTrue);
      expect(g.mistakes, 0);
    }
  });

  test('toque travado gasta jogada; sem jogadas, perde; reviver dá mais', () {
    final p = generateDesmonta(const DesmontaSpec(w: 3, h: 3, d: 3, slack: 0), 7);
    final g = DesmontaGame(p);
    final stuck = p.blocks.keys.firstWhere((c) => !g.canExit(c));
    expect(g.tap(stuck), DesmontaTap.blocked);
    expect(g.moves, 1);
    expect(g.mistakes, 1);
    while (!g.outOfMoves) {
      g.tap(stuck);
    }
    expect(g.movesLeft, 0);
    g.revive();
    expect(g.outOfMoves, isFalse);
  });

  test('misturar mantém as peças e sempre tem saída; replay refaz', () {
    final p = desmontaCampaignLevel(Difficulty.hard, 10);
    final g = DesmontaGame(p);
    g.tap(p.solution.first);
    g.mix();
    final cells = g.blocks.keys.toSet();
    expect(cells.length, p.blocks.length - 1);
    expect(cells.any(g.canExit), isTrue);
    g.pick(cells.first);
    g.undo();
    final r = DesmontaGame.replayed(p, g.replay);
    expect(r.blocks, g.blocks);
    expect(r.moves, g.moves);
  });

  test('todas as fases da trilha têm solução', () {
    for (final d in Difficulty.values) {
      for (final lvl in const [1, 25, 50]) {
        final p = desmontaCampaignLevel(d, lvl);
        final g = DesmontaGame(p);
        for (final c in p.solution) {
          expect(g.tap(c), DesmontaTap.exited);
        }
        expect(p.moveLimit, greaterThanOrEqualTo(p.blocks.length));
      }
    }
  });

  test('arrastar segura o bloco: para cima leva a frente para cima', () {
    final up = Rot3.fromDrag(0, -50, 0.01).apply(0, 0, 1);
    expect(up.$2, greaterThan(0));
    final right = Rot3.fromDrag(50, 0, 0.01).apply(0, 0, 1);
    expect(right.$1, greaterThan(0));
    final inverted = Rot3.fromDrag(0, -50, 0.01, invert: true).apply(0, 0, 1);
    expect(inverted.$2, lessThan(0));
  });

  testWidgets('abre a fase 1, gira, tira um cubinho e inverte o giro', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final services = await Services.local(store: MemoryStore());
    await services.identity.claim('Gabriel');
    await tester.pumpWidget(HubApp(services: services));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jogos').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Desmonta'), 200);
    await tester.ensureVisible(find.text('Desmonta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desmonta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();

    final board = find.byType(DesmontaBoard);
    final c = tester.widget<DesmontaBoard>(board).controller;
    final state = tester.state<DesmontaBoardState>(board);
    final r0 = state.rotation.m.toList();
    await tester.drag(board, const Offset(-120, 40));
    await tester.pumpAndSettle();
    expect(state.rotation.m, isNot(equals(r0)));

    final before = c.game.remaining;
    c.tap(c.game.puzzle.solution.first);
    await tester.pumpAndSettle();
    expect(c.game.remaining, before - 1);

    expect(services.settings.invertRotation, isFalse);
    await tester.tap(find.byTooltip('Inverter o giro'));
    await tester.pumpAndSettle();
    expect(services.settings.invertRotation, isTrue);
  });

  test('diário embaralhado: poucas peças saem no começo e a solução funciona', () {
    for (var seed = 0; seed < 5; seed++) {
      final p = desmontaDailyMassive(seed * 977 + 1);
      final g = DesmontaGame(p);
      final free = p.blocks.keys.where(g.canExit).length;
      expect(free / p.blocks.length, lessThan(0.15), reason: 'seed $seed');
      for (final c in p.solution) {
        expect(g.tap(c), DesmontaTap.exited);
      }
      expect(g.isSolved, isTrue);
    }
  });

  test('trilha: setas mais embaralhadas no fim do que no começo', () {
    double freeShare(int stage) {
      final p = desmontaCampaignLevel(stageDifficulty(stage), stageLevel(stage));
      final g = DesmontaGame(p);
      return p.blocks.keys.where(g.canExit).length / p.blocks.length;
    }

    expect(freeShare(trailLength - 1), lessThan(freeShare(2)));
  });
}

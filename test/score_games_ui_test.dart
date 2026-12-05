import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/local/local_wallet_service.dart';
import 'package:jogo_cell/core/services/leaderboard_service.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/encaixe/ui/board.dart';
import 'package:jogo_cell/games/funde/ui/board.dart';
import 'package:jogo_cell/games/quadra/ui/board.dart';
import 'package:jogo_cell/games/saida/ui/cube_board.dart';
import 'package:material_ui/material_ui.dart';

Future<Services> _open(WidgetTester tester, String game) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = const [Locale('pt')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final services = await Services.local(
    store: MemoryStore(),
    ads: const SimulatedAdService(seconds: 0),
  );
  await services.identity.claim('Gabriel');
  await tester.pumpWidget(HubApp(services: services));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Jogos').last);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text(game), 200);
  await tester.ensureVisible(find.text(game));
  await tester.pumpAndSettle();
  await tester.tap(find.text(game));
  await tester.pumpAndSettle();
  return services;
}

/// Abre as configurações da partida e escolhe as opções.
Future<void> _configure(WidgetTester tester, List<String> picks) async {
  await tester.tap(find.byIcon(Icons.tune_rounded));
  await tester.pumpAndSettle();
  for (final p in picks) {
    await tester.tap(find.text(p).last);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Novo jogo'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Funde: escolhe regra e tamanho e desliza', (tester) async {
    final services = await _open(tester, 'Funde');
    // Abre direto no jogo, com a configuração padrão.
    expect(find.textContaining('Dobro · 4×4'), findsOneWidget);
    await _configure(tester, ['Trio', '5×5']);
    expect(services.settings.gameVariant('funde'), 'trio:5');
    expect(find.textContaining('Trio · 5×5'), findsOneWidget);
    final board = find.byType(FundeBoard);
    for (final d in const [Offset(-120, 0), Offset(0, 120), Offset(120, 0), Offset(0, -120)]) {
      await tester.drag(board, d);
      await tester.pumpAndSettle();
    }
    final state = tester.widget<FundeBoard>(board).controller.game;
    expect(state.moves, greaterThan(0));
  });

  testWidgets('Encaixe: arrasta uma peça para o tabuleiro', (tester) async {
    await _open(tester, 'Encaixe');
    final board = find.byType(EncaixeBoard);
    final c = tester.widget<EncaixeBoard>(board).controller;
    final rect = tester.getRect(board);
    // Peça da esquerda: começa na mão e solta no meio do tabuleiro.
    final w = rect.width;
    final start = rect.topLeft + Offset(w / 6, w + 10 + w * 0.14);
    final g = await tester.startGesture(start);
    for (var k = 1; k <= 10; k++) {
      await g.moveTo(start + Offset(w / 3 * k / 10, -w * 0.45 * k / 10));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(c.game.moves, 1);
  });

  testWidgets('Quadra 4×4: completa a grade e salva o recorde', (tester) async {
    final services = await _open(tester, 'Quadra');
    await _configure(tester, ['4×4']);
    final board = find.byType(QuadraBoard);
    final c = tester.widget<QuadraBoard>(board).controller;
    final p = c.game.puzzle;
    final rect = tester.getRect(board);
    final s = rect.width / 4;
    for (var i = 0; i < 16; i++) {
      if (p.givens[i] != 0) continue;
      await tester.tapAt(rect.topLeft + Offset((i % 4 + 0.5) * s, (i ~/ 4 + 0.5) * s));
      await tester.pump();
      final key = find.descendant(
        of: find.byType(QuadraControls),
        matching: find.text('${p.solution[i]}'),
      );
      await tester.tap(key);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Grade completa!'), findsOneWidget);
    final best = services.leaderboards.query(
      const LeaderboardQuery(period: LeaderboardPeriod.allTime, gameId: 'quadra'),
    );
    expect(best.single.result.variant, '4');
    expect(best.single.result.mode, GameMode.endless);
  });

  testWidgets('Saída cubo: gira o cubo e tira um bloco', (tester) async {
    await _open(tester, 'Saída');
    await tester.scrollUntilVisible(find.text('Cubo'), 200);
    await tester.ensureVisible(find.text('Cubo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3×3'));
    await tester.pumpAndSettle();
    final play = find.widgetWithText(FilledButton, 'Jogar');
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cubo 3×3'), findsOneWidget);
    final cube = find.byType(SaidaCubeBoard);
    final c = tester.widget<SaidaCubeBoard>(cube).controller;
    final before = c.game.remaining;
    // Arrastar gira o cubo.
    final state = tester.state<SaidaCubeBoardState>(cube);
    final r0 = state.rotation.m.toList();
    await tester.drag(cube, const Offset(-120, 40));
    await tester.pumpAndSettle();
    expect(state.rotation.m, isNot(equals(r0)));
    // Tocar num bloco da frente (o primeiro da solução sempre sai).
    final first = c.game.puzzle.solution!.first;
    c.tap(first);
    await tester.pumpAndSettle();
    expect(c.game.remaining, before - 1);
  });

  testWidgets('desafio diário de um jogo de pontuação é massivo', (tester) async {
    await _open(tester, 'Encaixe');
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diário · Massivo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('16×16 · Massivo'), findsOneWidget);
  });

  testWidgets('abre com a última configuração usada', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('pt')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final services = await Services.local(store: MemoryStore());
    await services.identity.claim('Gabriel');
    await services.settings.setGameVariant('funde', 'fibo:8');
    await tester.pumpWidget(HubApp(services: services));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jogos').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Funde'), 200);
    await tester.ensureVisible(find.text('Funde'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Funde'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fibo · 8×8'), findsOneWidget);
  });

  testWidgets('Quadra: Revelar com anúncio, erros sem vidas e partida salva ao sair', (
    tester,
  ) async {
    final services = await _open(tester, 'Quadra');
    await _configure(tester, ['4×4']);
    var c = tester.widget<QuadraBoard>(find.byType(QuadraBoard)).controller;
    final g = c.game;
    final p = g.puzzle;
    final empty = p.givens.indexOf(0);

    // Sem itens: o botão oferece ganhar com anúncio.
    c.select(empty);
    await tester.pump();
    await tester.tap(find.text('Revelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ganhar com anúncio'));
    await tester.pumpAndSettle();
    expect(g.value(empty), p.solution[empty]);
    expect(services.wallet.items('reveal'), 0);

    // Erros não encerram: só custam pontos e zeram o combo.
    final empties = [for (final (i, v) in p.givens.indexed) if (v == 0 && i != empty) i];
    final right = empties[0], other = empties[1];
    c.select(right);
    c.press(p.solution[right]);
    final before = g.score;
    final wrong = p.solution[other] % 4 + 1;
    for (var i = 0; i < 4; i++) {
      c.select(other);
      c.press(wrong);
      await tester.pump();
    }
    c.toggleNotes();
    c.press(p.solution[other]);
    await tester.pumpAndSettle();
    expect(g.isOver, isFalse);
    expect(g.mistakes, 4);
    expect(g.score, lessThan(before));
    expect(find.text('Continuar com um anúncio'), findsNothing);

    // Sai e volta: a partida continua igual (anotação incluída).
    Navigator.of(tester.element(find.byType(QuadraBoard))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quadra'));
    await tester.pumpAndSettle();
    c = tester.widget<QuadraBoard>(find.byType(QuadraBoard)).controller;
    expect(identical(c.game, g), isFalse);
    expect(c.game.value(empty), p.solution[empty]);
    expect(c.game.value(right), p.solution[right]);
    expect(c.game.mistakes, 4);
    expect(c.game.score, g.score);
    expect(c.game.notes[other], 1 << (p.solution[other] - 1));
  });
}

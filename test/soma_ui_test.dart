import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/soma/logic/levels.dart';
import 'package:jogo_cell/games/soma/ui/board.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('joga a fase 1 do Soma pintando as casas', (tester) async {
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
    await tester.scrollUntilVisible(find.text('Soma'), 200);
    await tester.ensureVisible(find.text('Soma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();

    final p = somaCampaignLevel(Difficulty.easy, 1);
    final board = find
        .descendant(of: find.byType(SomaBoard), matching: find.byType(GestureDetector))
        .first;
    final rect = tester.getRect(board);
    final s = rect.width / (p.size + 1.1);
    for (final i in p.solution) {
      await tester.tapAt(rect.topLeft + Offset((i % p.size + 0.5) * s, (i ~/ p.size + 0.5) * s));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.pumpAndSettle();

    expect(find.text('Fase concluída!'), findsOneWidget);
    expect(services.progress.level('soma', Difficulty.easy, 1)?.stars, 3);
  });

  testWidgets('sair no meio da fase e voltar continua de onde parou', (tester) async {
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
    await tester.scrollUntilVisible(find.text('Soma'), 200);
    await tester.ensureVisible(find.text('Soma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();

    final p = somaCampaignLevel(Difficulty.easy, 1);
    final board = find
        .descendant(of: find.byType(SomaBoard), matching: find.byType(GestureDetector))
        .first;
    final rect = tester.getRect(board);
    final s = rect.width / (p.size + 1.1);
    for (final i in p.solution.take(2)) {
      await tester.tapAt(rect.topLeft + Offset((i % p.size + 0.5) * s, (i ~/ p.size + 0.5) * s));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(SomaBoard))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();
    expect(find.text('Partida retomada de onde você parou'), findsOneWidget);
    final c = tester.widget<SomaBoard>(find.byType(SomaBoard)).controller;
    expect(c.game.moves, 2);
    expect(c.game.replay, hasLength(2));
  });
}

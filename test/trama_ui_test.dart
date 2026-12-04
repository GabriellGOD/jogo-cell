import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/services/leaderboard_service.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/trama/logic/levels.dart';
import 'package:jogo_cell/games/trama/ui/board.dart';
import 'package:material_ui/material_ui.dart';

/// Arrasta o dedo pela solução de referência, célula a célula.
Future<void> drawSolution(WidgetTester tester, Difficulty d, int level) async {
  final p = tramaCampaignLevel(d, level);
  final board = find.byType(TramaBoard);
  final rect = tester.getRect(board);
  final s = rect.width / p.width;
  Offset at(int cell) => rect.topLeft + Offset((p.x(cell) + 0.5) * s, (p.y(cell) + 0.5) * s);
  for (final path in p.solution!) {
    final gesture = await tester.startGesture(at(path.first));
    for (final c in path.skip(1)) {
      await gesture.moveTo(at(c));
    }
    await gesture.up();
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('joga a fase 1 do Trama de ponta a ponta e salva o resultado',
      (tester) async {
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
    await tester.tap(find.text('Trama'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fácil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(find.text('Fase 1'), findsNothing); // fica no subtítulo
    expect(find.textContaining('Fase 1'), findsOneWidget);

    await drawSolution(tester, Difficulty.easy, 1);

    expect(find.text('Fase concluída!'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    final rec = services.progress.level('trama', Difficulty.easy, 1);
    expect(rec, isNotNull);
    expect(rec!.stars, 3);
    expect(services.leaderboards
        .query(const LeaderboardQuery(period: LeaderboardPeriod.allTime))
        .length, 1);

    await tester.tap(find.text('Próxima fase'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fase 2'), findsOneWidget);
  });
}

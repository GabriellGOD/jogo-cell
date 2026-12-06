import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/pilha/logic/levels.dart';
import 'package:jogo_cell/games/pilha/ui/board.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('joga a fase 1 do Pilha', (tester) async {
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
    await tester.scrollUntilVisible(find.text('Mahjong Pilha'), 200);
    await tester.ensureVisible(find.text('Mahjong Pilha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mahjong Pilha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();

    final p = pilhaCampaignLevel(Difficulty.easy, 1);
    final board = tester.widget<PilhaBoard>(find.byType(PilhaBoard));
    for (final (a, b) in p.solution) {
      board.controller.tap(a);
      board.controller.tap(b);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pumpAndSettle();
    expect(find.text('Fase concluída!'), findsOneWidget);
    expect(services.progress.level('pilha', Difficulty.easy, 1)?.stars, 3);
  });
}

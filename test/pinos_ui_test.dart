import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/app/app.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/core/services/services.dart';
import 'package:jogo_cell/core/storage/key_value_store.dart';
import 'package:jogo_cell/games/pinos/logic/levels.dart';
import 'package:jogo_cell/games/pinos/ui/board.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('joga a fase 1 do Pinos tocando nos pinos', (tester) async {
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
    await tester.scrollUntilVisible(find.text('Parafusos'), 200);
    await tester.ensureVisible(find.text('Parafusos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parafusos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar · Fase 1'));
    await tester.pumpAndSettle();

    final p = pinosCampaignLevel(Difficulty.easy, 1);
    final board = find.descendant(
        of: find.byType(PinosBoard), matching: find.byType(GestureDetector)).first;
    final rect = tester.getRect(board);
    final s = rect.width / p.width;
    for (final i in p.solution) {
      final cell = p.pins[i].cell;
      await tester.tapAt(
          rect.topLeft + Offset((cell % p.width + 0.5) * s, (cell ~/ p.width + 0.5) * s));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.pumpAndSettle();

    expect(find.text('Fase concluída!'), findsOneWidget);
    expect(services.progress.level('pinos', Difficulty.easy, 1)?.stars, 3);
  });
}

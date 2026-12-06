import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/play/board_zoom.dart';
import 'package:jogo_cell/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jogo_cell/features/shop/shop_screen.dart';
import 'package:jogo_cell/games/soma/logic/soma.dart';
import 'package:jogo_cell/games/soma/soma_module.dart';

void main() {
  test('diário: 1ª dica grátis, 2ª por anúncio, depois diamantes', () {
    expect(hintPayFor(daily: true, used: 0), HintPay.free);
    expect(hintPayFor(daily: true, used: 1), HintPay.ad);
    expect(hintPayFor(daily: true, used: 2), HintPay.diamonds);
    expect(hintPayFor(daily: false, used: 0), HintPay.diamonds);
  });

  test('Soma: dica corrige uma casa só e a trava; replay reproduz', () {
    final p = generateSoma(const SomaSpec(size: 5, maxValue: 9, fillShare: 0.5), 42);
    final wrong = [
      for (var i = 0; i < p.cellCount; i++)
        if (!p.solution.contains(i)) i,
    ];
    final r = SomaRound(p);
    r.controller.tap(wrong[0]);
    r.controller.tap(wrong[1]);
    if (r.controller.game.anyOver) {
      r.controller.tap(wrong[1]);
    }
    expect(r.controller.game.anyOver, isFalse);
    expect(r.hint(), 0);
    // Corrigiu a primeira pintada errada: agora em branco e travada.
    expect(r.controller.game.filled(wrong[0]), isFalse);
    expect(r.controller.game.revealed, {wrong[0]: false});
    r.controller.tap(wrong[0]);
    expect(r.controller.game.filled(wrong[0]), isFalse, reason: 'casa revelada não muda');
    final again = SomaGame.replayed(p, r.replay);
    expect(again.revealed, r.controller.game.revealed);
  });

  test('Soma: pintar tudo e pedir dica não revela nada (total estourado)', () {
    final p = generateSoma(const SomaSpec(size: 6, maxValue: 9, fillShare: 0.5), 7);
    final r = SomaRound(p);
    for (var i = 0; i < p.cellCount; i++) {
      r.controller.tap(i);
    }
    expect(r.controller.game.anyOver, isTrue);
    expect(r.hintBlocked(lookupAppLocalizations(const Locale('pt'))), isNotNull);
    expect(r.hint(), isNull);
    expect(r.controller.game.revealed, isEmpty);
  });

  testWidgets('pinça com dois dedos dá zoom; um toque continua chegando no tabuleiro', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          body: BoardZoom(
            child: GestureDetector(
              onTap: () => taps++,
              child: const SizedBox(width: 300, height: 300, child: ColoredBox(color: Colors.blue)),
            ),
          ),
        ),
      ),
    );
    final c = tester.getCenter(find.byType(GestureDetector).last);
    await tester.tapAt(c);
    expect(taps, 1);
    final a = await tester.startGesture(c - const Offset(20, 0));
    final b = await tester.startGesture(c + const Offset(20, 0));
    for (var k = 1; k <= 5; k++) {
      await a.moveTo(c - Offset(20.0 + 20 * k, 0));
      await b.moveTo(c + Offset(20.0 + 20 * k, 0));
      await tester.pump();
    }
    await a.up();
    await b.up();
    await tester.pump();
    expect(find.byIcon(Icons.zoom_out_map_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.zoom_out_map_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.zoom_out_map_rounded), findsNothing);
  });
}

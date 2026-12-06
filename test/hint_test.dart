import 'package:flutter_test/flutter_test.dart';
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

  test('Soma: dica marca só as casas pintadas erradas', () {
    final p = generateSoma(const SomaSpec(size: 5, maxValue: 9, fillShare: 0.5), 42);
    final wrong = [for (var i = 0; i < p.cellCount; i++) if (!p.solution.contains(i)) i];
    final right = p.solution.first;
    final r = SomaRound(p);
    r.controller.tap(wrong[0]);
    r.controller.tap(wrong[1]);
    r.controller.tap(right);
    expect(r.hint(), 2);
    expect(r.controller.wrongMarks, {wrong[0], wrong[1]});
    r.controller.tap(wrong[0]);
    expect(r.controller.wrongMarks, isEmpty);
    r.controller.tap(wrong[1]);
    // Nada errado: mostra a mãozinha.
    expect(r.hint(), 0);
    expect(r.showHint, isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/progression/challenges.dart';
import 'package:jogo_cell/features/shop/items.dart';

void main() {
  test('reviver: 1º por anúncio, depois 1, 2, 4, 8… diamantes', () {
    expect(reviveByAd(0), isTrue);
    expect(reviveByAd(1), isFalse);
    expect([for (var i = 1; i <= 6; i++) reviveCost(i)], [1, 2, 4, 8, 16, 32]);
    expect(reviveCost(100), greaterThan(0));
  });

  test('desafios do dia: só o difícil dá item', () {
    for (final day in ['2026-12-13', '2026-12-14', '2027-01-01']) {
      final c = dailyChallengesFor(day);
      expect(c[0].prize.items, isEmpty);
      expect(c[1].prize.items, isEmpty);
      expect(c[2].prize.items.values.fold<int>(0, (a, b) => a + b), 1);
    }
  });
}

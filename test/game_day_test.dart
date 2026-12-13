import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/progression/challenges.dart';
import 'package:jogo_cell/core/rewards/economy.dart';
import 'package:jogo_cell/core/time/game_day.dart';

void main() {
  test('o dia vira à meia-noite de Brasília, não às 21h', () {
    // 23h59 de Brasília ainda é o mesmo dia; 0h00 já é o seguinte.
    expect(dayKey(gameClock(DateTime.utc(2026, 12, 14, 2, 59))), '2026-12-13');
    expect(dayKey(gameClock(DateTime.utc(2026, 12, 14, 3))), '2026-12-14');
    // Último dia do mês e segunda-feira seguem a mesma regra.
    expect(monthKey(gameClock(DateTime.utc(2027, 1, 1, 2))), '2026-12');
    expect(dayKey(mondayOf(gameClock(DateTime.utc(2026, 12, 14, 2)))), '2026-12-07');
    expect(dayKey(mondayOf(gameClock(DateTime.utc(2026, 12, 14, 3)))), '2026-12-14');
  });

  test('realInstant desfaz gameClock', () {
    final t = DateTime.utc(2026, 12, 13, 7, 30);
    expect(realInstant(gameClock(t)), t);
    expect(realInstant(DateTime.utc(2026, 12, 14)), DateTime.utc(2026, 12, 14, 3));
  });
}

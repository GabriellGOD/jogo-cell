import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/games/game_types.dart';
import 'package:jogo_cell/games/pinos/logic/levels.dart';
import 'package:jogo_cell/games/pinos/logic/pinos.dart';

void main() {
  test('as 1000 fases da trilha têm solução pelas regras reais', () {
    for (var n = 1; n <= trailLength; n++) {
      final p = pinosCampaignLevel(stageDifficulty(n), stageLevel(n));
      expect(p.planks, isNotEmpty, reason: 'fase $n');
      final g = PinosGame(p);
      for (final i in p.solution) {
        expect(g.isFree(i), isTrue, reason: 'fase $n');
        g.remove(i);
        expect(g.isFailed, isFalse, reason: 'fase $n: bandeja cheia');
      }
      expect(g.isSolved, isTrue, reason: 'fase $n');
      expect(p.pins.length % pinosMatch, 0);
      final perColor = <int, int>{};
      for (final pin in p.pins) {
        perColor[pin.color] = (perColor[pin.color] ?? 0) + 1;
      }
      expect(perColor.values.every((v) => v % pinosMatch == 0), isTrue, reason: 'fase $n');
    }
  });

  test('pino coberto não sai; prancha cai sem pinos', () {
    const p = PinosPuzzle(
      width: 3,
      height: 1,
      planks: [
        PinosPlank(cells: [0, 1], layer: 0),
        PinosPlank(cells: [1, 2], layer: 1),
      ],
      pins: [
        PinosPin(cell: 1, plank: 0, color: 0),
        PinosPin(cell: 2, plank: 1, color: 0),
        PinosPin(cell: 1, plank: 1, color: 0),
      ],
      traySize: 5,
      colors: 1,
      solution: [1, 2, 0],
    );
    final g = PinosGame(p);
    expect(g.isFree(0), isFalse);
    expect(g.topPinAt(1), 2); // o de cima
    expect(g.tap(2), PinosTap.removed);
    expect(g.tap(1), PinosTap.removed); // pino 2, prancha 1 cai
    expect(g.lastFallen, 1);
    expect(g.isFree(0), isTrue);
    expect(g.tray.length, 2);
    expect(g.tap(1), PinosTap.removed);
    expect(g.tray, isEmpty); // trinca some
    expect(g.isSolved, isTrue);
  });

  test('bandeja cheia é derrota, e desfazer volta', () {
    const p = PinosPuzzle(
      width: 3,
      height: 1,
      planks: [
        PinosPlank(cells: [0], layer: 0),
        PinosPlank(cells: [1], layer: 1),
        PinosPlank(cells: [2], layer: 2),
      ],
      pins: [
        PinosPin(cell: 0, plank: 0, color: 0),
        PinosPin(cell: 1, plank: 1, color: 1),
        PinosPin(cell: 2, plank: 2, color: 2),
      ],
      traySize: 2,
      colors: 3,
      solution: [],
    );
    final g = PinosGame(p);
    g.tap(0);
    expect(g.isFailed, isFalse);
    g.tap(1);
    expect(g.isFailed, isTrue);
    g.undo();
    expect(g.isFailed, isFalse);
    expect(g.pinIn(1), isTrue);
  });

  test('determinístico e replay', () {
    final a = pinosCampaignLevel(Difficulty.hard, 7);
    final b = pinosCampaignLevel(Difficulty.hard, 7);
    expect([for (final p in a.pins) p.color], [for (final p in b.pins) p.color]);
    final g = PinosGame(a);
    for (final i in a.solution) {
      g.remove(i);
    }
    expect(PinosGame.replayed(a, g.replay).isSolved, isTrue);
  });

  test('dificuldade sobe: mais pranchas e cores', () {
    final easy = pinosCampaignLevel(Difficulty.easy, 1);
    final top = pinosCampaignLevel(Difficulty.competitive, 50);
    expect(top.planks.length, greaterThan(easy.planks.length));
    expect(top.colors, greaterThan(easy.colors));
    expect(top.traySize, lessThan(easy.traySize));
  });
}

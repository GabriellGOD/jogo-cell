import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/games/saida/logic/levels.dart';
import 'package:jogo_cell/games/saida/logic/saida.dart';

void main() {
  test('andar 4N passos em linha reta no cubo volta ao início', () {
    for (final n in [3, 4, 5]) {
      final g = CubeGeometry(n);
      for (var cell = 0; cell < 6 * n * n; cell++) {
        final f = cell ~/ (n * n);
        for (var d = 0; d < 4; d++) {
          var cur = cell;
          var dir = CubeGeometry.dirVector(f, d);
          final seen = <int>{};
          for (var k = 0; k < 4 * n; k++) {
            final s = g.step(cur, dir);
            cur = s.cell;
            dir = s.dir;
            seen.add(cur);
          }
          expect(cur, cell);
          expect(dir, CubeGeometry.dirVector(f, d));
          expect(seen.length, 4 * n);
        }
      }
    }
  });

  test("caminho no cubo atravessa a face vizinha", () {
    const n = 4;
    final ray = saidaRay(n, n, 6, 0, 1).toList();
    expect(ray.contains(0), isFalse);
    final faces = ray.map((c) => c ~/ (n * n)).toSet();
    expect(faces.length, 2);
    expect(ray.length, n - 1 + n);
  });

  for (final n in [3, 4, 6, 8]) {
    test('cubo $n: gera e a solução esvazia', () {
      final sw = Stopwatch()..start();
      final p = generateSaida(SaidaSpec(width: n, height: n, faces: 6, density: 0.8), 1234 + n);
      // ignore: avoid_print
      print('cubo $n: ${p.blocks.length} blocos de ${p.cellCount}, ${sw.elapsedMilliseconds} ms');
      final g = SaidaGame(p);
      for (final c in p.solution!) {
        expect(g.tap(c), TapResult.exited);
      }
      expect(g.isSolved, isTrue);
      expect(p.blocks.length, greaterThan(p.cellCount ~/ 4));
    });
  }

  test('modo cubo: camadas encolhem até o miolo e recomeçam', () {
    expect(cubeShells(8), [8, 6, 4, 2]);
    expect(cubeShells(5), [5, 3]);
    expect(cubeShells(3), [3]);
    for (var i = 0; i < 6; i++) {
      final p = saidaCube(99, i, 6);
      expect(p.width, [6, 4, 2][i % 3]);
      final g = SaidaGame(p);
      for (final c in p.solution!) {
        expect(g.tap(c), TapResult.exited);
      }
      expect(g.isSolved, isTrue);
    }
    expect(cubeLayerOf(4, 6), (1, 3));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_cell/core/random/pcg32.dart';

void main() {
  test('reproduz a sequência de referência do pcg32 (seed 42, seq 54)', () {
    // Valores do programa de demonstração oficial pcg32-demo.
    final rng = Pcg32(42, 54);
    final out = List.generate(6, (_) => rng.nextUint32());
    expect(out, [
      0xa15c02b7, 0x7b47f409, 0xba1d3330, 0x83d2f293, 0xbfa4784b, 0xcbed606e,
    ]);
  });

  test('mesma seed gera a mesma sequência', () {
    final a = Pcg32(123456);
    final b = Pcg32(123456);
    for (var i = 0; i < 1000; i++) {
      expect(a.nextInt(97), b.nextInt(97));
    }
  });

  test('nextInt fica dentro do limite', () {
    final rng = Pcg32(7);
    for (var i = 0; i < 10000; i++) {
      final v = rng.nextInt(5);
      expect(v, inInclusiveRange(0, 4));
    }
  });
}

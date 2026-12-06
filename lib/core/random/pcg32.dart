/// Gerador de números pseudoaleatórios PCG32 (O'Neill, pcg-random.org).
///
/// Usamos um gerador próprio, e não `dart:math` `Random`, porque a geração
/// procedural precisa produzir exatamente a mesma sequência em qualquer
/// celular, no navegador e, no futuro, no servidor que valida replays.
/// Toda a aritmética é feita em inteiros de 32 bits mascarados, o que
/// funciona igual na VM do Dart e quando compilado para JavaScript.
class Pcg32 {
  // Estado de 64 bits guardado em duas metades de 32 bits para funcionar
  // também no Dart compilado para JavaScript (inteiros de 53 bits).
  int _hi;
  int _lo;
  final int _incHi;
  final int _incLo;

  static const int _mask32 = 0xFFFFFFFF;
  // Multiplicador padrão do PCG: 6364136223846793005.
  static const int _mulHi = 0x5851F42D;
  static const int _mulLo = 0x4C957F2D;

  Pcg32._(this._hi, this._lo, this._incHi, this._incLo);

  /// Cópia independente com o mesmo estado (para simular jogadas).
  Pcg32 copy() => Pcg32._(_hi, _lo, _incHi, _incLo);

  /// Cria um gerador a partir de uma seed e de uma sequência (stream).
  /// Seeds e sequências são números de 32 bits; valores maiores são cortados.
  factory Pcg32(int seed, [int sequence = 0x14057B7E]) {
    final incLo = ((sequence << 1) | 1) & _mask32;
    final incHi = (sequence >>> 31) & _mask32;
    final rng = Pcg32._(0, 0, incHi, incLo);
    rng.nextUint32();
    rng._add(0, seed & _mask32);
    rng.nextUint32();
    return rng;
  }

  void _add(int hi, int lo) {
    final sumLo = _lo + lo;
    _lo = sumLo & _mask32;
    _hi = (_hi + hi + (sumLo > _mask32 ? 1 : 0)) & _mask32;
  }

  /// Multiplica o estado de 64 bits pelo multiplicador, módulo 2^64.
  void _mul() {
    final a0 = _lo & 0xFFFF, a1 = _lo >>> 16;
    final b0 = _mulLo & 0xFFFF, b1 = _mulLo >>> 16;
    final p00 = a0 * b0;
    final p01 = a0 * b1;
    final p10 = a1 * b0;
    final p11 = a1 * b1;
    final mid = (p00 >>> 16) + (p01 & 0xFFFF) + (p10 & 0xFFFF);
    final lo = ((mid & 0xFFFF) << 16) | (p00 & 0xFFFF);
    final carry = p11 + (p01 >>> 16) + (p10 >>> 16) + (mid >>> 16);
    final hi = (carry + _mulLo32(_hi, _mulLo) + _mulLo32(_lo, _mulHi)) & _mask32;
    _lo = lo & _mask32;
    _hi = hi;
  }

  /// Parte baixa (32 bits) do produto de dois inteiros de 32 bits.
  static int _mulLo32(int a, int b) {
    final a0 = a & 0xFFFF, a1 = a >>> 16;
    final b0 = b & 0xFFFF, b1 = b >>> 16;
    return (a0 * b0 + (((a1 * b0 + a0 * b1) & 0xFFFF) << 16)) & _mask32;
  }

  /// Próximo inteiro sem sinal de 32 bits.
  int nextUint32() {
    final oldHi = _hi, oldLo = _lo;
    _mul();
    _add(_incHi, _incLo);
    // xorshifted = ((old >> 18) ^ old) >> 27, truncado para 32 bits.
    final shHi = oldHi >>> 18;
    final shLo = ((oldLo >>> 18) | (oldHi << 14)) & _mask32;
    final xHi = shHi ^ oldHi;
    final xLo = shLo ^ oldLo;
    final xorshifted = ((xLo >>> 27) | (xHi << 5)) & _mask32;
    final rot = oldHi >>> 27;
    return ((xorshifted >>> rot) | (xorshifted << ((32 - rot) & 31))) & _mask32;
  }

  /// Inteiro uniforme em [0, bound), sem viés (método de rejeição).
  int nextInt(int bound) {
    if (bound <= 0 || bound > _mask32) {
      throw ArgumentError.value(bound, 'bound', 'deve estar em 1..2^32-1');
    }
    final threshold = ((_mask32 + 1) - bound) % bound;
    while (true) {
      final r = nextUint32();
      if (r >= threshold) return r % bound;
    }
  }

  /// Embaralha a lista no lugar (Fisher–Yates), de forma determinística.
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}

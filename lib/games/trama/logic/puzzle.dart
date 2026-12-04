/// Modelo puro do Trama: sem Flutter, sem relógio, sem aleatoriedade.
/// O mesmo código poderá rodar no servidor para validar replays.
library;

/// Um par de pontas da mesma cor. Células são índices `y * width + x`.
class TramaPair {
  const TramaPair(this.a, this.b);
  final int a;
  final int b;

  int other(int cell) => cell == a ? b : a;
}

class TramaPuzzle {
  TramaPuzzle({
    required this.width,
    required this.height,
    required this.pairs,
    this.solution,
  }) : _endpointColor = _indexEndpoints(width * height, pairs);

  final int width;
  final int height;
  final List<TramaPair> pairs;

  /// Caminho de cada cor na solução de referência (de `a` até `b`).
  /// Existe nas fases geradas; serve para testes e, no futuro, para dicas.
  final List<List<int>>? solution;

  final List<int> _endpointColor;

  int get cellCount => width * height;
  int get colorCount => pairs.length;

  /// Cor da ponta nesta célula, ou -1.
  int endpointColor(int cell) => _endpointColor[cell];

  int x(int cell) => cell % width;
  int y(int cell) => cell ~/ width;

  bool adjacent(int a, int b) {
    final dx = (x(a) - x(b)).abs();
    final dy = (y(a) - y(b)).abs();
    return dx + dy == 1;
  }

  Iterable<int> neighbors(int cell) sync* {
    final cx = x(cell), cy = y(cell);
    if (cx > 0) yield cell - 1;
    if (cx < width - 1) yield cell + 1;
    if (cy > 0) yield cell - width;
    if (cy < height - 1) yield cell + width;
  }

  static List<int> _indexEndpoints(int n, List<TramaPair> pairs) {
    final out = List<int>.filled(n, -1);
    for (var c = 0; c < pairs.length; c++) {
      out[pairs[c].a] = c;
      out[pairs[c].b] = c;
    }
    return out;
  }

  /// Impressão compacta, útil em testes: letras para pontas, "." vazio.
  @override
  String toString() {
    final sb = StringBuffer();
    for (var yy = 0; yy < height; yy++) {
      for (var xx = 0; xx < width; xx++) {
        final c = endpointColor(yy * width + xx);
        sb.write(c < 0 ? '.' : String.fromCharCode(65 + c));
      }
      if (yy < height - 1) sb.write('\n');
    }
    return sb.toString();
  }
}

/// Saída: tocar um bloco faz ele deslizar na direção da seta. Se o caminho
/// até a borda estiver livre, ele sai; se não, é um erro. Esvazie o tabuleiro.
///
/// Blocos giratórios viram 90° no sentido horário sempre que algum bloco sai.
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import '../../../core/random/pcg32.dart';

/// 0 = cima, 1 = direita, 2 = baixo, 3 = esquerda.
typedef Dir = int;

class SaidaBlock {
  const SaidaBlock(this.dir, {this.rotating = false});
  final Dir dir;
  final bool rotating;
}

class SaidaPuzzle {
  SaidaPuzzle({
    required this.width,
    required this.height,
    required this.blocks,
    this.solution,
    this.faces = 1,
  });

  final int width;
  final int height;

  /// 1 = tabuleiro plano; 6 = cubo (cada face é [width]×[width]).
  final int faces;
  bool get isCube => faces == 6;

  /// Blocos por célula (`y * width + x`).
  final Map<int, SaidaBlock> blocks;

  /// Uma ordem de toques que esvazia o tabuleiro.
  final List<int>? solution;

  int get cellCount => width * height * faces;
}

/// Geometria do cubo. Cada face tem uma normal e os vetores "direita" (u) e
/// "baixo" (v) de quem olha a face de fora. Posições usam coordenadas
/// dobradas: o centro de uma casa fica em valores ímpares.
class CubeGeometry {
  CubeGeometry(this.n);
  final int n;

  static const normals = [(0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0), (0, 1, 0), (0, -1, 0)];
  static const us = [(1, 0, 0), (0, 0, -1), (-1, 0, 0), (0, 0, 1), (1, 0, 0), (1, 0, 0)];
  static const vs = [(0, -1, 0), (0, -1, 0), (0, -1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)];

  static int dot(V3 a, V3 b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;
  static V3 add(V3 a, V3 b) => (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);
  static V3 neg(V3 a) => (-a.$1, -a.$2, -a.$3);
  static V3 mul(V3 a, int k) => (a.$1 * k, a.$2 * k, a.$3 * k);
  static int faceOf(V3 normal) => normals.indexOf(normal);

  /// Vetor 3D da direção local [d] na face [f].
  static V3 dirVector(int f, Dir d) => switch (d) {
    0 => neg(vs[f]),
    1 => us[f],
    2 => vs[f],
    _ => neg(us[f]),
  };

  /// Direção local na face [f] do vetor [v] (tangente à face).
  static Dir localDir(int f, V3 v) {
    for (var d = 0; d < 4; d++) {
      if (dirVector(f, d) == v) return d;
    }
    throw ArgumentError('vetor não tangente');
  }

  int cellAt(int f, int i, int j) => f * n * n + j * n + i;

  /// Centro 3D da casa [cell].
  V3 position(int cell) {
    final f = cell ~/ (n * n), r = cell % (n * n);
    final i = r % n, j = r ~/ n;
    return add(add(mul(normals[f], n), mul(us[f], 2 * i + 1 - n)), mul(vs[f], 2 * j + 1 - n));
  }

  int cellFromPosition(int f, V3 p) {
    final i = (dot(p, us[f]) + n - 1) ~/ 2, j = (dot(p, vs[f]) + n - 1) ~/ 2;
    return cellAt(f, i, j);
  }

  /// Um passo a partir de [cell] na direção 3D [d]: pode dobrar a quina.
  ({int cell, V3 dir}) step(int cell, V3 d) {
    final f = cell ~/ (n * n);
    final p = position(cell);
    final q = add(p, mul(d, 2));
    if (dot(q, d).abs() < n) return (cell: cellFromPosition(f, q), dir: d);
    final nf = faceOf(d);
    final np = add(add(p, d), neg(normals[f]));
    return (cell: cellFromPosition(nf, np), dir: neg(normals[f]));
  }
}

typedef V3 = (int, int, int);

/// Caminho de um bloco que sai de [cell] na direção [d].
///
/// No plano: até a borda. No cubo: segue reto, dobra a quina, atravessa a
/// face vizinha inteira e se solta na quina seguinte.
Iterable<int> saidaRay(int width, int height, int faces, int cell, Dir d) sync* {
  if (faces == 1) {
    var x = cell % width, y = cell ~/ width;
    while (true) {
      switch (d) {
        case 0:
          y--;
        case 1:
          x++;
        case 2:
          y++;
        default:
          x--;
      }
      if (x < 0 || y < 0 || x >= width || y >= height) return;
      yield y * width + x;
    }
  }
  final g = CubeGeometry(width);
  var face = cell ~/ (width * width);
  var cur = cell;
  var dir = CubeGeometry.dirVector(face, d);
  var crossings = 0;
  while (true) {
    final s = g.step(cur, dir);
    final f = s.cell ~/ (width * width);
    if (f != face) {
      if (++crossings == 2) return;
      face = f;
    }
    cur = s.cell;
    dir = s.dir;
    yield cur;
  }
}

class SaidaGame {
  SaidaGame(this.puzzle) : _blocks = Map.of(puzzle.blocks);

  final SaidaPuzzle puzzle;
  final Map<int, SaidaBlock> _blocks;
  final List<(int, SaidaBlock)> _history = [];
  final List<int> _replay = [];
  int _exits = 0;
  int _mistakes = 0;

  int get moves => _exits;
  int get exits => _exits;
  int get mistakes => _mistakes;
  int get remaining => _blocks.length;
  bool get isSolved => _blocks.isEmpty;
  bool get canUndo => _history.isNotEmpty;
  List<int> get replay => List.unmodifiable(_replay);
  Iterable<MapEntry<int, SaidaBlock>> get blocks => _blocks.entries;

  /// Direção atual do bloco (já considerando os giros).
  Dir dirOf(SaidaBlock b) => b.rotating ? (b.dir + _exits) % 4 : b.dir;

  /// Células do caminho do bloco até a borda.
  Iterable<int> ray(int cell, Dir d) =>
      saidaRay(puzzle.width, puzzle.height, puzzle.faces, cell, d);

  /// Primeiro bloco no caminho, ou `null` se está livre.
  int? blockerOf(int cell) {
    final b = _blocks[cell];
    if (b == null) return null;
    for (final c in ray(cell, dirOf(b))) {
      if (_blocks.containsKey(c)) return c;
    }
    return null;
  }

  bool canExit(int cell) => _blocks.containsKey(cell) && blockerOf(cell) == null;

  /// Toca uma célula. Retorna o resultado para a interface animar.
  TapResult tap(int cell) {
    final b = _blocks[cell];
    if (b == null) return TapResult.empty;
    _replay.add(cell);
    if (blockerOf(cell) != null) {
      _mistakes++;
      return TapResult.blocked;
    }
    _blocks.remove(cell);
    _history.add((cell, b));
    _exits++;
    return TapResult.exited;
  }

  /// Reviver: perdoa um erro (devolve uma vida).
  void forgiveMistake() {
    if (_mistakes > 0) _mistakes--;
    _replay.add(saidaReviveCode);
  }

  /// Devolve o último bloco que saiu. Erros não são desfeitos.
  void undo() {
    if (_history.isEmpty) return;
    final (cell, b) = _history.removeLast();
    _blocks[cell] = b;
    _exits--;
    _replay.add(-1);
  }

  static SaidaGame replayed(SaidaPuzzle p, List<int> replay) {
    final g = SaidaGame(p);
    for (final v in replay) {
      if (v == -1) {
        g.undo();
      } else if (v == saidaReviveCode) {
        g.forgiveMistake();
      } else if (v < 0 || v >= p.cellCount) {
        throw const FormatException('replay inválido');
      } else {
        g.tap(v);
      }
    }
    return g;
  }
}

enum TapResult { empty, blocked, exited }

/// Código do reviver no replay.
const saidaReviveCode = -2;

/// Versão do gerador (suba ao mudar o algoritmo).
const int saidaGeneratorVersion = 1;

class SaidaSpec {
  const SaidaSpec({
    required this.width,
    required this.height,
    required this.density,
    this.rotatingShare = 0,
    this.faces = 1,
  });

  final int width;
  final int height;
  final double density;
  final double rotatingShare;

  /// 6 = cubo de faces [width]×[width].
  final int faces;
}

/// Gera montando o tabuleiro de trás para a frente: cada bloco novo é
/// colocado com o caminho livre em relação aos que já estão lá. Tirar os
/// blocos na ordem inversa da montagem sempre funciona, então toda fase
/// tem solução.
SaidaPuzzle generateSaida(SaidaSpec spec, int seed) {
  final cells = spec.width * spec.height * spec.faces;
  final n0 = (cells * spec.density).round().clamp(2, cells);
  if (spec.faces > 1 || cells > 100) {
    // Cubo e tabuleiros massivos: monta até onde der, numa tentativa só.
    // (Os tabuleiros da campanha têm no máximo 81 casas e não mudam.)
    return _tryBuild(spec, n0, seed & 0xFFFFFFFF, greedy: true)!;
  }
  for (var n = n0; n >= 2; n--) {
    for (var attempt = 0; attempt < 30; attempt++) {
      final p = _tryBuild(spec, n, (seed + attempt * 0x9E3779B1 + n * 7919) & 0xFFFFFFFF);
      if (p != null) return p;
    }
  }
  throw StateError('não foi possível gerar');
}

SaidaPuzzle? _tryBuild(SaidaSpec spec, int n, int seed, {bool greedy = false}) {
  final rng = Pcg32(seed, 0x5A1D);
  final w = spec.width, h = spec.height, faces = spec.faces;
  final cells = w * h * faces;
  final placed = <int>{};
  final dirs = <int, Dir>{};
  final rotatingAt = <int>{};
  final order = <int>[];
  bool clear(int cell, Dir d) {
    for (final c in saidaRay(w, h, faces, cell, d)) {
      if (placed.contains(c)) return false;
    }
    return true;
  }

  for (var k = 0; k < n; k++) {
    final options = <(int, Dir)>[];
    for (var c = 0; c < cells; c++) {
      if (placed.contains(c)) continue;
      for (var d = 0; d < 4; d++) {
        if (clear(c, d)) options.add((c, d));
      }
    }
    if (options.isEmpty) {
      if (greedy && k >= 2) break;
      return null;
    }
    final (cell, dRemoval) = options[rng.nextInt(options.length)];
    placed.add(cell);
    dirs[cell] = dRemoval;
    if (rng.nextInt(1000) < (spec.rotatingShare * 1000).round()) rotatingAt.add(cell);
    order.add(cell);
  }
  // A direção dos giratórios depende de quantos saem antes deles.
  final total = order.length;
  final blocks = <int, SaidaBlock>{};
  for (var k = 0; k < total; k++) {
    final cell = order[k];
    final rotating = rotatingAt.contains(cell);
    final exitsBefore = total - 1 - k;
    final dRemoval = dirs[cell]!;
    blocks[cell] = SaidaBlock(
      rotating ? (dRemoval - exitsBefore % 4 + 4) % 4 : dRemoval,
      rotating: rotating,
    );
  }
  return SaidaPuzzle(
    width: w,
    height: h,
    faces: faces,
    blocks: blocks,
    solution: order.reversed.toList(),
  );
}

/// Fração de blocos que podem sair já no início (quanto menor, mais difícil).
double saidaFreeShare(SaidaPuzzle p) {
  final g = SaidaGame(p);
  final free = p.blocks.keys.where(g.canExit).length;
  return free / p.blocks.length;
}

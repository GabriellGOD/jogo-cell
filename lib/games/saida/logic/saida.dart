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
  SaidaPuzzle({required this.width, required this.height, required this.blocks, this.solution});

  final int width;
  final int height;

  /// Blocos por célula (`y * width + x`).
  final Map<int, SaidaBlock> blocks;

  /// Uma ordem de toques que esvazia o tabuleiro.
  final List<int>? solution;

  int get cellCount => width * height;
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
  Iterable<int> ray(int cell, Dir d) sync* {
    var x = cell % puzzle.width, y = cell ~/ puzzle.width;
    while (true) {
      switch (d) {
        case 0: y--;
        case 1: x++;
        case 2: y++;
        default: x--;
      }
      if (x < 0 || y < 0 || x >= puzzle.width || y >= puzzle.height) return;
      yield y * puzzle.width + x;
    }
  }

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

/// Versão do gerador (suba ao mudar o algoritmo).
const int saidaGeneratorVersion = 1;

class SaidaSpec {
  const SaidaSpec({
    required this.width,
    required this.height,
    required this.density,
    this.rotatingShare = 0,
  });

  final int width;
  final int height;
  final double density;
  final double rotatingShare;
}

/// Gera montando o tabuleiro de trás para a frente: cada bloco novo é
/// colocado com o caminho livre em relação aos que já estão lá. Tirar os
/// blocos na ordem inversa da montagem sempre funciona, então toda fase
/// tem solução.
SaidaPuzzle generateSaida(SaidaSpec spec, int seed) {
  final n0 = (spec.width * spec.height * spec.density).round().clamp(2, spec.width * spec.height);
  for (var n = n0; n >= 2; n--) {
    for (var attempt = 0; attempt < 30; attempt++) {
      final p = _tryBuild(spec, n, (seed + attempt * 0x9E3779B1 + n * 7919) & 0xFFFFFFFF);
      if (p != null) return p;
    }
  }
  throw StateError('não foi possível gerar');
}

SaidaPuzzle? _tryBuild(SaidaSpec spec, int n, int seed) {
  final rng = Pcg32(seed, 0x5A1D);
  final w = spec.width, h = spec.height;
  final placed = <int, SaidaBlock>{};
  final order = <int>[];
  bool clear(int cell, Dir d) {
    var x = cell % w, y = cell ~/ w;
    while (true) {
      switch (d) {
        case 0: y--;
        case 1: x++;
        case 2: y++;
        default: x--;
      }
      if (x < 0 || y < 0 || x >= w || y >= h) return true;
      if (placed.containsKey(y * w + x)) return false;
    }
  }

  for (var k = 0; k < n; k++) {
    final options = <(int, Dir)>[];
    for (var c = 0; c < w * h; c++) {
      if (placed.containsKey(c)) continue;
      for (var d = 0; d < 4; d++) {
        if (clear(c, d)) options.add((c, d));
      }
    }
    if (options.isEmpty) return null;
    final (cell, dRemoval) = options[rng.nextInt(options.length)];
    // Este bloco sai depois de (n - 1 - k) saídas.
    final rotating = rng.nextInt(1000) < (spec.rotatingShare * 1000).round();
    final exitsBefore = n - 1 - k;
    final base = rotating ? (dRemoval - exitsBefore % 4 + 4) % 4 : dRemoval;
    placed[cell] = SaidaBlock(base, rotating: rotating);
    order.add(cell);
  }
  return SaidaPuzzle(width: w, height: h, blocks: placed, solution: order.reversed.toList());
}

/// Fração de blocos que podem sair já no início (quanto menor, mais difícil).
double saidaFreeShare(SaidaPuzzle p) {
  final g = SaidaGame(p);
  final free = p.blocks.keys.where(g.canExit).length;
  return free / p.blocks.length;
}

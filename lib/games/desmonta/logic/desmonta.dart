/// Desmonta: um bloco 3D feito de cubinhos, cada um com uma seta. Tocar um
/// cubinho faz ele sair na direção da seta, se nada estiver no caminho. O
/// bloco vai sumindo até não sobrar nada. Sem vidas: há um limite de
/// jogadas (tocar um cubinho travado também gasta uma) e de tempo.
///
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import 'dart:math';

import '../../../core/random/pcg32.dart';

/// Direções: 0 = +x (direita), 1 = -x, 2 = +y (cima), 3 = -y, 4 = +z
/// (frente), 5 = -z.
typedef Dir3 = int;

const List<(int, int, int)> dir3Vectors = [
  (1, 0, 0),
  (-1, 0, 0),
  (0, 1, 0),
  (0, -1, 0),
  (0, 0, 1),
  (0, 0, -1),
];

class DesmontaPuzzle {
  DesmontaPuzzle({
    required this.w,
    required this.h,
    required this.d,
    required this.blocks,
    required this.solution,
    required this.moveLimit,
    required this.timeLimit,
  });

  final int w, h, d;

  /// Direção de cada cubinho (célula = x + w * (y + h * z)).
  final Map<int, Dir3> blocks;

  /// Uma ordem de toques que desmonta tudo.
  final List<int> solution;

  /// Jogadas disponíveis (cada toque conta, inclusive os travados).
  final int moveLimit;
  final Duration timeLimit;

  int get cellCount => w * h * d;
  int cell(int x, int y, int z) => x + w * (y + h * z);
  (int, int, int) coords(int c) => (c % w, (c ~/ w) % h, c ~/ (w * h));
  bool inside(int x, int y, int z) => x >= 0 && y >= 0 && z >= 0 && x < w && y < h && z < d;
}

/// Células do caminho de [c] na direção [dir] até sair do bloco.
Iterable<int> desmontaRay(DesmontaPuzzle p, int c, Dir3 dir) sync* {
  var (x, y, z) = p.coords(c);
  final (dx, dy, dz) = dir3Vectors[dir];
  while (true) {
    x += dx;
    y += dy;
    z += dz;
    if (!p.inside(x, y, z)) return;
    yield p.cell(x, y, z);
  }
}

/// Códigos especiais no replay.
const desmontaUndoCode = -1;
const desmontaReviveCode = -2;
const desmontaMixCode = -3;

/// Item "Pinça": tira a peça [cell] mesmo travada (código -1000 - cell).
const desmontaPickBase = -1000;

enum DesmontaTap { empty, blocked, exited }

class DesmontaGame {
  DesmontaGame(this.puzzle) : _blocks = Map.of(puzzle.blocks), moveLimit = puzzle.moveLimit;

  final DesmontaPuzzle puzzle;
  final Map<int, Dir3> _blocks;
  final List<(int, Dir3)> _history = [];
  final List<int> _replay = [];
  int moveLimit;
  int _moves = 0;
  int _exits = 0;
  int _mistakes = 0;
  int _mixes = 0;

  int get moves => _moves;
  int get exits => _exits;
  int get mistakes => _mistakes;
  int get movesLeft => max(0, moveLimit - _moves);
  int get remaining => _blocks.length;
  bool get isSolved => _blocks.isEmpty;
  bool get outOfMoves => !isSolved && _moves >= moveLimit;
  bool get canUndo => _history.isNotEmpty && !isSolved;
  List<int> get replay => List.unmodifiable(_replay);
  Map<int, Dir3> get blocks => Map.unmodifiable(_blocks);
  Dir3? dirAt(int c) => _blocks[c];
  bool has(int c) => _blocks.containsKey(c);

  int? blockerOf(int c) {
    final dir = _blocks[c];
    if (dir == null) return null;
    for (final r in desmontaRay(puzzle, c, dir)) {
      if (_blocks.containsKey(r)) return r;
    }
    return null;
  }

  bool canExit(int c) => _blocks.containsKey(c) && blockerOf(c) == null;

  DesmontaTap tap(int c) {
    if (!_blocks.containsKey(c) || outOfMoves) return DesmontaTap.empty;
    _replay.add(c);
    _moves++;
    if (blockerOf(c) != null) {
      _mistakes++;
      return DesmontaTap.blocked;
    }
    _history.add((c, _blocks.remove(c)!));
    _exits++;
    return DesmontaTap.exited;
  }

  /// Item "Pinça": tira a peça escolhida, mesmo travada (não gasta jogada).
  bool pick(int c) {
    if (!_blocks.containsKey(c)) return false;
    _history.add((c, _blocks.remove(c)!));
    _exits++;
    _replay.add(desmontaPickBase - c);
    return true;
  }

  /// Item "Voltar": devolve a última peça que saiu (não devolve a jogada).
  bool undo() {
    if (!canUndo) return false;
    final (c, dir) = _history.removeLast();
    _blocks[c] = dir;
    _exits--;
    _replay.add(desmontaUndoCode);
    return true;
  }

  /// Reviver: mais jogadas.
  void revive() {
    moveLimit = _moves + desmontaReviveMoves(puzzle);
    _replay.add(desmontaReviveCode);
  }

  /// Item "Misturar": novas setas para as peças que sobraram, sempre com
  /// uma saída garantida.
  bool mix() {
    if (_blocks.isEmpty) return false;
    final rng = Pcg32(puzzle.cellCount * 7919 + _replay.length, 0x313A + _mixes++);
    final dirs = assignDesmontaDirections(puzzle.w, puzzle.h, puzzle.d, _blocks.keys.toList(), rng);
    _blocks
      ..clear()
      ..addAll(dirs.dirs);
    _history.clear();
    _replay.add(desmontaMixCode);
    return true;
  }

  static DesmontaGame replayed(DesmontaPuzzle p, List<int> replay) {
    final g = DesmontaGame(p);
    for (final v in replay) {
      final ok = switch (v) {
        desmontaUndoCode => g.undo(),
        desmontaReviveCode => (g..revive()).moveLimit > 0,
        desmontaMixCode => g.mix(),
        _ when v <= desmontaPickBase => g.pick(desmontaPickBase - v),
        _ => v >= 0 && v < p.cellCount && g.tap(v) != DesmontaTap.empty,
      };
      if (!ok) throw const FormatException('replay inválido');
    }
    return g;
  }
}

/// Jogadas extras do reviver.
int desmontaReviveMoves(DesmontaPuzzle p) => max(8, p.blocks.length ~/ 6);

/// Dá setas a [cells] de modo que dê para tirar todas: monta de dentro
/// para fora (a ordem de saída é a inversa), e cada peça aponta para um
/// lado ainda livre. [noise] mistura um pouco a ordem para variar.
({Map<int, Dir3> dirs, List<int> order}) assignDesmontaDirections(
  int w,
  int h,
  int d,
  List<int> cells,
  Pcg32 rng, {
  double noise = 1.2,
}) {
  int depth(int c) {
    final x = c % w, y = (c ~/ w) % h, z = c ~/ (w * h);
    return [x, w - 1 - x, y, h - 1 - y, z, d - 1 - z].reduce(min);
  }

  bool inside(int x, int y, int z) => x >= 0 && y >= 0 && z >= 0 && x < w && y < h && z < d;

  for (var attempt = 0; attempt < 6; attempt++) {
    final k = attempt < 5 ? noise * (1 - attempt / 5) : 0.0;
    final keyed = [for (final c in cells) (c, -depth(c) + (rng.nextUint32() / 0x100000000) * k)]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    final placed = <int>{};
    final dirs = <int, Dir3>{};
    var ok = true;
    for (final (c, _) in keyed) {
      final free = <Dir3>[];
      final x0 = c % w, y0 = (c ~/ w) % h, z0 = c ~/ (w * h);
      for (var dir = 0; dir < 6; dir++) {
        final (dx, dy, dz) = dir3Vectors[dir];
        var x = x0 + dx, y = y0 + dy, z = z0 + dz;
        var clear = true;
        while (inside(x, y, z)) {
          if (placed.contains(x + w * (y + h * z))) {
            clear = false;
            break;
          }
          x += dx;
          y += dy;
          z += dz;
        }
        if (clear) free.add(dir);
      }
      if (free.isEmpty) {
        ok = false;
        break;
      }
      dirs[c] = free[rng.nextInt(free.length)];
      placed.add(c);
    }
    if (ok) {
      return (dirs: dirs, order: [for (final (c, _) in keyed.reversed) c]);
    }
  }
  throw StateError('Desmonta: sem setas válidas');
}

class DesmontaSpec {
  const DesmontaSpec({
    required this.w,
    required this.h,
    required this.d,
    this.slack = 0.25,
    this.tangle = 0.6,
  });
  final int w, h, d;

  /// Quanto as setas se cruzam (0..1). Com 0 quase todas apontam para fora
  /// (fácil); perto de 1 a maioria aponta para dentro do bloco e só poucas
  /// peças saem no começo.
  final double tangle;

  /// Jogadas a mais que o número de peças (em parte das peças).
  final double slack;
}

/// Versão do gerador (suba ao mudar o algoritmo).
const desmontaGeneratorVersion = 2;

/// Bloco cheio (sem buracos) com setas que sempre têm solução.
DesmontaPuzzle generateDesmonta(DesmontaSpec s, int seed) {
  final rng = Pcg32(seed, 0xDE50);
  final n = s.w * s.h * s.d;
  final r = tangleDesmontaDirections(s.w, s.h, s.d, rng, tangle: s.tangle);
  return DesmontaPuzzle(
    w: s.w,
    h: s.h,
    d: s.d,
    blocks: r.dirs,
    solution: r.order,
    moveLimit: n + max(3, (n * s.slack).ceil()),
    timeLimit: Duration(seconds: 30 + (n * 1.6).round()),
  );
}

/// Setas "embaralhadas": monta a ordem de saída de fora para dentro, e
/// cada peça, quando chega a vez dela, prefere uma direção que atravessa o
/// bloco (passa por cima de outras peças no começo). Assim, no começo, só
/// poucas peças saem, e cada uma abre caminho para as próximas.
({Map<int, Dir3> dirs, List<int> order}) tangleDesmontaDirections(
  int w,
  int h,
  int d,
  Pcg32 rng, {
  double tangle = 0.6,
}) {
  final n = w * h * d;
  final left = List<bool>.filled(n, true);
  final dirs = <int, Dir3>{};
  final order = <int>[];
  bool inside(int x, int y, int z) => x >= 0 && y >= 0 && z >= 0 && x < w && y < h && z < d;

  // Comprimento do raio (no bloco cheio) e se ele está livre agora.
  (int, bool) ray(int c, int dir) {
    final (dx, dy, dz) = dir3Vectors[dir];
    var x = c % w + dx, y = (c ~/ w) % h + dy, z = c ~/ (w * h) + dz;
    var len = 0;
    var clear = true;
    while (inside(x, y, z)) {
      if (left[x + w * (y + h * z)]) clear = false;
      len++;
      x += dx;
      y += dy;
      z += dz;
    }
    return (len, clear);
  }

  double rand() => rng.nextUint32() / 0x100000000;
  final used = List<int>.filled(6, 0);
  for (var step = 0; step < n; step++) {
    int? best;
    var bestLong = <Dir3>[], bestAll = <Dir3>[];
    var bestScore = -1e9;
    for (var c = 0; c < n; c++) {
      if (!left[c]) continue;
      final all = <Dir3>[], long = <Dir3>[];
      for (var dir = 0; dir < 6; dir++) {
        final (len, clear) = ray(c, dir);
        if (!clear) continue;
        all.add(dir);
        // Raio que passa por outras peças no bloco cheio: no começo a
        // seta aponta para dentro e a peça fica presa.
        if (len > 0) long.add(dir);
      }
      if (all.isEmpty) continue;
      final score = (long.isNotEmpty ? 2 * tangle : 0) + rand();
      if (score > bestScore) {
        bestScore = score;
        best = c;
        bestLong = long;
        bestAll = all;
      }
    }
    final c = best!;
    final pool = bestLong.isNotEmpty && rand() < 0.3 + tangle ? bestLong : bestAll;
    // Entre as possíveis, a direção menos usada até agora: setas variadas.
    var dir = pool[rng.nextInt(pool.length)];
    for (final o in pool) {
      if (used[o] < used[dir]) dir = o;
    }
    used[dir]++;
    left[c] = false;
    dirs[c] = dir;
    order.add(c);
  }
  return (dirs: dirs, order: order);
}

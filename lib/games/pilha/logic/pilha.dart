/// Pilha: regras puras e gerador. Sem Flutter.
///
/// Peças empilhadas numa grade, em camadas. Uma peça está livre quando
/// nada está em cima dela e pelo menos um dos lados (esquerdo ou direito)
/// está vazio na mesma camada. Tocar em duas peças livres com o mesmo
/// símbolo tira as duas. O objetivo é esvaziar o tabuleiro. Se sobrarem
/// peças sem nenhum par livre, a partida trava (derrota).
library;

import 'dart:math';

import '../../../core/random/pcg32.dart';

/// Mude ao alterar o gerador: as fases da campanha mudariam.
const pilhaGeneratorVersion = 2;

class PilhaTile {
  const PilhaTile({required this.x, required this.y, required this.z, required this.symbol});
  final int x, y, z;
  final int symbol;
}

class PilhaPuzzle {
  const PilhaPuzzle({
    required this.width,
    required this.height,
    required this.tiles,
    required this.solution,
  });

  final int width, height;
  final List<PilhaTile> tiles;

  /// Pares (índices em [tiles]) numa ordem que resolve a fase.
  final List<(int, int)> solution;

  int get layers => tiles.fold(0, (m, t) => t.z + 1 > m ? t.z + 1 : m);
}

enum PilhaTap { none, blocked, selected, deselected, matched }

class PilhaGame {
  PilhaGame(this.puzzle) : _in = List.filled(puzzle.tiles.length, true) {
    for (var i = 0; i < puzzle.tiles.length; i++) {
      final t = puzzle.tiles[i];
      _at[_key(t.x, t.y, t.z)] = i;
    }
  }

  final PilhaPuzzle puzzle;
  final List<bool> _in;
  final Map<int, int> _at = {};
  final List<(int, int)> _history = [];
  final List<int> replay = [];
  int? selected;
  int moves = 0;
  int undos = 0;
  (int, int)? lastPair;

  static int _key(int x, int y, int z) => (z * 64 + y) * 64 + x;

  bool present(int i) => _in[i];
  int get remaining => _in.where((e) => e).length;
  bool get isSolved => remaining == 0;
  bool get canUndo => _history.isNotEmpty && !isSolved;

  bool _occupied(int x, int y, int z) {
    final i = _at[_key(x, y, z)];
    return i != null && _in[i];
  }

  bool isFree(int i) {
    if (!_in[i]) return false;
    final t = puzzle.tiles[i];
    if (_occupied(t.x, t.y, t.z + 1)) return false;
    return !_occupied(t.x - 1, t.y, t.z) || !_occupied(t.x + 1, t.y, t.z);
  }

  /// Pares livres disponíveis agora.
  int get freePairs {
    final bySymbol = <int, int>{};
    for (var i = 0; i < puzzle.tiles.length; i++) {
      if (isFree(i)) bySymbol[puzzle.tiles[i].symbol] = (bySymbol[puzzle.tiles[i].symbol] ?? 0) + 1;
    }
    return bySymbol.values.fold(0, (a, n) => a + n ~/ 2);
  }

  bool get isStuck => !isSolved && freePairs == 0;

  /// Peça visível mais alta na casa (x, y).
  int? topAt(int x, int y) {
    for (var z = puzzle.layers - 1; z >= 0; z--) {
      final i = _at[_key(x, y, z)];
      if (i != null && _in[i]) return i;
    }
    return null;
  }

  PilhaTap tapTile(int i) {
    if (isSolved || !_in[i]) return PilhaTap.none;
    if (!isFree(i)) return PilhaTap.blocked;
    final s = selected;
    if (s == i) {
      selected = null;
      return PilhaTap.deselected;
    }
    if (s != null && puzzle.tiles[s].symbol == puzzle.tiles[i].symbol) {
      _remove(s, i);
      return PilhaTap.matched;
    }
    selected = i;
    return PilhaTap.selected;
  }

  void _remove(int a, int b) {
    _in[a] = false;
    _in[b] = false;
    selected = null;
    lastPair = (a, b);
    _history.add((a, b));
    replay
      ..add(a)
      ..add(b);
    moves++;
  }

  /// Tira o par (a, b) direto (testes e replay).
  bool removePair(int a, int b) {
    if (a == b || !isFree(a) || !isFree(b)) return false;
    if (puzzle.tiles[a].symbol != puzzle.tiles[b].symbol) return false;
    _remove(a, b);
    return true;
  }

  void undo() {
    if (!canUndo) return;
    final (a, b) = _history.removeLast();
    _in[a] = true;
    _in[b] = true;
    selected = null;
    lastPair = null;
    replay.add(-1);
    undos++;
  }

  /// Reaplica um [replay] gravado (pares de índices; -1 = desfazer).
  static PilhaGame replayed(PilhaPuzzle p, List<int> steps) {
    final g = PilhaGame(p);
    var k = 0;
    while (k < steps.length) {
      if (steps[k] < 0) {
        g.undo();
        k++;
      } else if (k + 1 < steps.length) {
        g.removePair(steps[k], steps[k + 1]);
        k += 2;
      } else {
        break;
      }
    }
    return g;
  }
}

class PilhaSpec {
  const PilhaSpec({
    required this.width,
    required this.height,
    required this.tiles,
    required this.layers,
    required this.copies,
    this.trap = 0,
  });

  final int width, height;

  /// Chance (0..1) de as peças iguais ficarem "longe" na ordem de solução:
  /// um par sai no começo e o outro só no fim. No começo aparecem várias
  /// peças iguais livres, e juntar as erradas trava a mesa.
  final double trap;

  /// Total de peças (par).
  final int tiles;
  final int layers;

  /// Quantos pares usam o mesmo símbolo. Com 1, todo par é único; com
  /// mais, aparecem armadilhas (juntar o par errado pode travar).
  final int copies;
}

/// Gera uma fase sempre solucionável.
///
/// 1. Monta a forma: uma mancha ligada na camada de baixo e camadas
///    menores por cima, sempre apoiadas.
/// 2. Tira pares de peças livres ao acaso até esvaziar (se travar,
///    tenta de novo). Essa ordem é a solução.
/// 3. Dá o mesmo símbolo a cada par retirado.
PilhaPuzzle generatePilha(PilhaSpec spec, int seed) {
  final rng = Pcg32(seed, 0x9117);
  for (var attempt = 0; attempt < 200; attempt++) {
    final cells = _shape(spec, rng);
    final order = _pairOrder(spec, cells, rng);
    if (order == null) continue;

    final pairs = order.length;
    final groups = (pairs / spec.copies).ceil();
    final symbols = [for (var p = 0; p < pairs; p++) p % groups];
    // Armadilha: o par k (começo) e o par k + groups (fim) dividem o
    // símbolo. Sem armadilha, os símbolos são sorteados.
    if (rng.nextInt(1000) >= spec.trap * 1000) rng.shuffle(symbols);
    final symbolOf = List<int>.filled(cells.length, 0);
    for (var p = 0; p < pairs; p++) {
      symbolOf[order[p].$1] = symbols[p];
      symbolOf[order[p].$2] = symbols[p];
    }
    // Numera os símbolos na ordem em que aparecem, para variar as cores.
    final remap = <int, int>{};
    final offset = rng.nextInt(56);
    for (final s in symbolOf) {
      remap.putIfAbsent(s, () => (remap.length + offset) % 56);
    }
    // Recorta a grade ao redor da forma, para o tabuleiro ficar centrado.
    final minX = cells.map((c) => c.$1).reduce(min), maxX = cells.map((c) => c.$1).reduce(max);
    final minY = cells.map((c) => c.$2).reduce(min), maxY = cells.map((c) => c.$2).reduce(max);
    return PilhaPuzzle(
      width: maxX - minX + 1,
      height: maxY - minY + 1,
      tiles: [
        for (var i = 0; i < cells.length; i++)
          PilhaTile(
            x: cells[i].$1 - minX,
            y: cells[i].$2 - minY,
            z: cells[i].$3,
            symbol: remap[symbolOf[i]]!,
          ),
      ],
      solution: order,
    );
  }
  throw StateError('Pilha: não gerou fase para a seed $seed');
}

/// Forma das peças: (x, y, z).
List<(int, int, int)> _shape(PilhaSpec spec, Pcg32 rng) {
  final w = spec.width, h = spec.height;
  // Quantas peças em cada camada: a de baixo é a maior.
  final perLayer = <int>[];
  var left = spec.tiles;
  for (var z = 0; z < spec.layers; z++) {
    final share = z == spec.layers - 1 ? left : (left * (spec.layers == 1 ? 1 : 0.58)).round();
    perLayer.add(share);
    left -= share;
  }
  final base = perLayer[0].clamp(1, w * h);
  // Mancha ligada que cresce a partir do centro.
  final chosen = <int>{(h ~/ 2) * w + w ~/ 2};
  while (chosen.length < base) {
    final frontier = <int>[];
    for (final c in chosen) {
      final x = c % w, y = c ~/ w;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = x + dx, ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final n = ny * w + nx;
        if (!chosen.contains(n)) frontier.add(n);
      }
    }
    if (frontier.isEmpty) break;
    frontier.sort();
    chosen.add(frontier[rng.nextInt(frontier.length)]);
  }
  final out = <(int, int, int)>[for (final c in chosen.toList()..sort()) (c % w, c ~/ w, 0)];
  var below = chosen.toList()..sort();
  for (var z = 1; z < perLayer.length; z++) {
    final pick = List<int>.of(below);
    rng.shuffle(pick);
    final take = perLayer[z].clamp(0, pick.length);
    final layer = pick.take(take).toList()..sort();
    out.addAll([for (final c in layer) (c % w, c ~/ w, z)]);
    below = layer;
  }
  // Número par de peças.
  if (out.length.isOdd) {
    // Tira uma peça do topo.
    final topZ = out.map((e) => e.$3).reduce((a, b) => a > b ? a : b);
    out.remove(out.lastWhere((e) => e.$3 == topZ));
  }
  return out;
}

/// Tira pares de peças livres ao acaso. `null` se travar.
List<(int, int)>? _pairOrder(PilhaSpec spec, List<(int, int, int)> cells, Pcg32 rng) {
  final probe = PilhaPuzzle(
    width: spec.width,
    height: spec.height,
    tiles: [for (final c in cells) PilhaTile(x: c.$1, y: c.$2, z: c.$3, symbol: 0)],
    solution: const [],
  );
  final g = PilhaGame(probe);
  final order = <(int, int)>[];
  while (!g.isSolved) {
    final free = [
      for (var i = 0; i < cells.length; i++)
        if (g.isFree(i)) i,
    ];
    if (free.length < 2) return null;
    final a = free.removeAt(rng.nextInt(free.length));
    final b = free[rng.nextInt(free.length)];
    g.removePair(a, b);
    order.add((a, b));
  }
  return order;
}

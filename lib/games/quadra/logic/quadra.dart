/// Quadra: complete a grade para que cada linha, coluna e bloco tenha cada
/// símbolo uma vez só. Jogo de pontuação: cada acerto vale pontos, acertos
/// seguidos fazem combo e cada erro custa pontos (não há vidas).
///
/// Toda grade gerada pode ser resolvida só com deduções diretas (sem chute),
/// o que também garante uma única solução.
///
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import 'dart:math';

import '../../../core/random/pcg32.dart';

/// Versão do gerador (suba ao mudar o algoritmo).
const int quadraGeneratorVersion = 1;

/// Tamanhos aceitos e o formato do bloco (linhas × colunas).
const quadraBoxes = {
  4: (2, 2),
  6: (2, 3),
  8: (2, 4),
  9: (3, 3),
  12: (3, 4),
  16: (4, 4),
  25: (5, 5),
};

/// Símbolo mostrado para o valor [v] (1..25): 1-9 e depois A-P.
String quadraSymbol(int v) => v <= 9 ? '$v' : String.fromCharCode(0x41 + v - 10);

class QuadraPuzzle {
  QuadraPuzzle({required this.n, required this.givens, required this.solution});

  final int n;

  /// 0 = vazia.
  final List<int> givens;
  final List<int> solution;

  int get boxRows => quadraBoxes[n]!.$1;
  int get boxCols => quadraBoxes[n]!.$2;
  int get cellCount => n * n;
}

class _Units {
  _Units(this.n) {
    final (br, bc) = quadraBoxes[n]!;
    for (var r = 0; r < n; r++) {
      units.add([for (var c = 0; c < n; c++) r * n + c]);
    }
    for (var c = 0; c < n; c++) {
      units.add([for (var r = 0; r < n; r++) r * n + c]);
    }
    for (var by = 0; by < n; by += br) {
      for (var bx = 0; bx < n; bx += bc) {
        units.add([
          for (var y = by; y < by + br; y++)
            for (var x = bx; x < bx + bc; x++) y * n + x,
        ]);
      }
    }
    peers = List.generate(n * n, (_) => <int>{});
    unitsOf = List.generate(n * n, (_) => <int>[]);
    for (var u = 0; u < units.length; u++) {
      for (final c in units[u]) {
        unitsOf[c].add(u);
        peers[c].addAll(units[u]);
      }
    }
    for (var c = 0; c < n * n; c++) {
      peers[c].remove(c);
    }
  }

  final int n;
  final List<List<int>> units = [];
  late final List<Set<int>> peers;
  late final List<List<int>> unitsOf;

  static final _cache = <int, _Units>{};
  static _Units of(int n) => _cache.putIfAbsent(n, () => _Units(n));
}

int _bits(int x) {
  var c = 0;
  while (x != 0) {
    x &= x - 1;
    c++;
  }
  return c;
}

/// Resolve só com "única opção na casa" e "único lugar na unidade".
/// Retorna `true` se terminou a grade.
bool quadraSolvableBySingles(int n, List<int> grid) {
  final u = _Units.of(n);
  final full = (1 << n) - 1;
  final g = List.of(grid);
  final cand = List<int>.filled(n * n, 0);
  for (var c = 0; c < n * n; c++) {
    if (g[c] != 0) continue;
    var m = full;
    for (final p in u.peers[c]) {
      if (g[p] != 0) m &= ~(1 << (g[p] - 1));
    }
    if (m == 0) return false;
    cand[c] = m;
  }
  var empty = g.where((v) => v == 0).length;

  bool assign(int c, int v) {
    g[c] = v;
    cand[c] = 0;
    empty--;
    final bit = 1 << (v - 1);
    for (final p in u.peers[c]) {
      if (g[p] == 0 && cand[p] & bit != 0) {
        cand[p] &= ~bit;
        if (cand[p] == 0) return false;
      }
    }
    return true;
  }

  var progress = true;
  while (empty > 0 && progress) {
    progress = false;
    for (var c = 0; c < n * n; c++) {
      if (g[c] == 0 && _bits(cand[c]) == 1) {
        if (!assign(c, cand[c].bitLength)) return false;
        progress = true;
      }
    }
    for (final unit in u.units) {
      for (var v = 1; v <= n; v++) {
        final bit = 1 << (v - 1);
        var where = -1, count = 0, placed = false;
        for (final c in unit) {
          if (g[c] == v) {
            placed = true;
            break;
          }
          if (g[c] == 0 && cand[c] & bit != 0) {
            where = c;
            count++;
          }
        }
        if (placed) continue;
        if (count == 0) return false;
        if (count == 1) {
          if (!assign(where, v)) return false;
          progress = true;
        }
      }
    }
  }
  return empty == 0;
}

/// Gera uma grade [n]×[n] com cerca de [emptyShare] das casas vazias.
QuadraPuzzle generateQuadra(int n, int seed, {double emptyShare = 0.6}) {
  final (br, bc) = quadraBoxes[n]!;
  final rng = Pcg32(seed, 0x0ADA);

  // Grade completa por padrão + embaralhamentos que preservam as regras.
  List<int> perm(int k) => List.generate(k, (i) => i)..let(rng.shuffle);
  final digits = perm(n);
  // Linhas: blocos de linhas (bandas) e linhas dentro de cada banda.
  final bands = perm(n ~/ br);
  final rows = [
    for (final b in bands)
      for (final r in perm(br)) b * br + r,
  ];
  final stacks = perm(n ~/ bc);
  final cols = [
    for (final s in stacks)
      for (final c in perm(bc)) s * bc + c,
  ];
  int base(int r, int c) => (bc * (r % br) + r ~/ br + c) % n;
  final solution = [
    for (var r = 0; r < n; r++)
      for (var c = 0; c < n; c++) digits[base(rows[r], cols[c])] + 1,
  ];

  final givens = List.of(solution);
  final order = perm(n * n);
  final target = (n * n * emptyShare).round();
  var removed = 0;
  for (final c in order) {
    if (removed >= target) break;
    final keep = givens[c];
    givens[c] = 0;
    if (quadraSolvableBySingles(n, givens)) {
      removed++;
    } else {
      givens[c] = keep;
    }
  }
  return QuadraPuzzle(n: n, givens: givens, solution: solution);
}

extension<T> on T {
  T let(void Function(T) f) {
    f(this);
    return this;
  }
}

enum QuadraEntry { placed, wrong, ignored }

/// Pontos perdidos a cada símbolo errado (sem vidas: errar só custa
/// pontos e zera o combo).
const quadraMistakePenalty = 5;

class QuadraGame {
  QuadraGame(this.puzzle)
    : _values = List.of(puzzle.givens),
      notes = List<int>.filled(puzzle.cellCount, 0);

  /// Refaz uma partida a partir do replay (para continuar uma partida
  /// salva ou validar um resultado).
  static QuadraGame replayed(QuadraPuzzle puzzle, List<int> replay) {
    final g = QuadraGame(puzzle);
    for (final v in replay) {
      if (v >= 0) {
        final cell = v ~/ 32, sym = v % 32;
        if (cell >= puzzle.cellCount || g.enter(cell, sym) == QuadraEntry.ignored) {
          throw const FormatException('replay inválido');
        }
      } else if (v >= -puzzle.cellCount) {
        if (g.reveal(-1 - v) != -1 - v) throw const FormatException('replay inválido');
      } else {
        throw const FormatException('replay inválido');
      }
    }
    return g;
  }

  final QuadraPuzzle puzzle;
  final List<int> _values;

  /// Anotações (bit v-1 = símbolo v).
  final List<int> notes;
  final List<int> _replay = [];

  int score = 0;
  int mistakes = 0;
  int streak = 0;
  int moves = 0;

  /// Unidades completadas na última jogada (para a animação).
  List<List<int>> lastCompleted = const [];

  int get n => puzzle.n;
  int value(int cell) => _values[cell];
  bool isGiven(int cell) => puzzle.givens[cell] != 0;
  int get filled => _values.where((v) => v != 0).length;
  int get emptyCount => puzzle.cellCount - filled;
  bool get isSolved => emptyCount == 0;
  bool get isOver => isSolved;
  List<int> get replay => List.unmodifiable(_replay);

  /// Combo atual: sobe a cada acerto seguido, até ×3.
  double get combo => (1 + streak * 0.1).clamp(1.0, 3.0);

  /// Quantas vezes o símbolo [v] já está na grade.
  int countOf(int v) => _values.where((x) => x == v).length;

  QuadraEntry enter(int cell, int v) {
    if (isOver || _values[cell] != 0 || v < 1 || v > n) return QuadraEntry.ignored;
    _replay.add(cell * 32 + v);
    moves++;
    if (puzzle.solution[cell] != v) {
      mistakes++;
      streak = 0;
      score = max(0, score - quadraMistakePenalty);
      lastCompleted = const [];
      return QuadraEntry.wrong;
    }
    _values[cell] = v;
    notes[cell] = 0;
    // Tira a anotação desse símbolo dos vizinhos.
    final u = _Units.of(n);
    for (final p in u.peers[cell]) {
      notes[p] &= ~(1 << (v - 1));
    }
    streak++;
    var gain = 10 * combo;
    final done = <List<int>>[];
    for (final ui in u.unitsOf[cell]) {
      final unit = u.units[ui];
      if (unit.every((c) => _values[c] != 0)) {
        done.add(unit);
        gain += 5 * n;
      }
    }
    lastCompleted = done;
    score += gain.round();
    if (isSolved) score += _clearBonus;
    return QuadraEntry.placed;
  }

  /// Item "Revelar": preenche [cell] (ou a primeira casa vazia) com a
  /// resposta, sem pontos nem combo. Retorna a casa revelada.
  int? reveal([int? cell]) {
    if (isOver) return null;
    final c = cell != null && _values[cell] == 0 ? cell : _values.indexOf(0);
    if (c < 0) return null;
    final v = puzzle.solution[c];
    _values[c] = v;
    notes[c] = 0;
    final u = _Units.of(n);
    for (final p in u.peers[c]) {
      notes[p] &= ~(1 << (v - 1));
    }
    _replay.add(-1 - c);
    lastCompleted = const [];
    if (isSolved) score += _clearBonus;
    return c;
  }

  /// Bônus por completar a grade: menor quanto mais erros.
  int get _clearBonus => max(n * n, n * n * 4 - mistakes * n * 2);

  /// Casa vazia com menos possibilidades (a mais fácil de deduzir), para a
  /// mãozinha das primeiras jogadas.
  int? easiestCell() {
    final u = _Units.of(n);
    int? best;
    var bestCount = n + 1;
    for (var c = 0; c < puzzle.cellCount; c++) {
      if (_values[c] != 0) continue;
      final seen = {for (final p in u.peers[c]) _values[p]};
      final count = n - seen.where((v) => v != 0).length;
      if (count < bestCount) {
        bestCount = count;
        best = c;
      }
    }
    return best;
  }

  void toggleNote(int cell, int v) {
    if (_values[cell] != 0 || isOver) return;
    notes[cell] ^= 1 << (v - 1);
  }

  void clearNotes(int cell) => notes[cell] = 0;
}

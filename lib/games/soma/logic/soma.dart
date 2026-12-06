/// Soma: regras puras e gerador. Sem Flutter.
///
/// Uma grade de números com um total para cada linha e cada coluna. O
/// jogador pinta casas; a fase termina quando, em todas as linhas e
/// colunas, os números pintados somam exatamente o total. Qualquer
/// combinação que bata todos os totais vale.
library;

import '../../../core/random/pcg32.dart';

/// Mude ao alterar o gerador: as fases da campanha mudariam.
const somaGeneratorVersion = 1;

class SomaPuzzle {
  const SomaPuzzle({
    required this.size,
    required this.values,
    required this.rowTargets,
    required this.colTargets,
    required this.solution,
  });

  final int size;
  final List<int> values;
  final List<int> rowTargets;
  final List<int> colTargets;

  /// Casas pintadas na solução de referência.
  final Set<int> solution;

  int get cellCount => size * size;
}

class SomaGame {
  SomaGame(this.puzzle) : _filled = List.filled(puzzle.cellCount, false);

  final SomaPuzzle puzzle;
  final List<bool> _filled;
  final List<int> _history = [];
  final List<int> replay = [];
  int moves = 0;
  int undos = 0;

  /// Casas reveladas por dica: ficam travadas no estado certo (pintada ou
  /// em branco) e com marca própria.
  final Map<int, bool> revealed = {};

  bool filled(int i) => _filled[i];

  /// Algum total de linha ou coluna passou do alvo.
  bool get anyOver {
    for (var k = 0; k < puzzle.size; k++) {
      if (rowSum(k) > puzzle.rowTargets[k] || colSum(k) > puzzle.colTargets[k]) return true;
    }
    return false;
  }

  /// Casa que a próxima dica revela: primeiro uma pintada que não devia,
  /// depois uma que falta pintar. `null` se não há nada a corrigir.
  int? nextReveal() {
    for (var i = 0; i < puzzle.cellCount; i++) {
      if (_filled[i] && !puzzle.solution.contains(i) && !revealed.containsKey(i)) return i;
    }
    for (var i = 0; i < puzzle.cellCount; i++) {
      if (!_filled[i] && puzzle.solution.contains(i) && !revealed.containsKey(i)) return i;
    }
    return null;
  }

  /// Revela a casa [i]: coloca no estado da solução e trava.
  bool reveal(int i) {
    if (i < 0 || i >= puzzle.cellCount || revealed.containsKey(i) || isSolved) return false;
    final want = puzzle.solution.contains(i);
    _filled[i] = want;
    revealed[i] = want;
    // Desfazer não pode mexer numa casa revelada.
    _history.removeWhere((h) => h == i);
    replay.add(-2 - i);
    return true;
  }

  int get filledCount => _filled.where((e) => e).length;

  int rowSum(int r) {
    var s = 0;
    for (var c = 0; c < puzzle.size; c++) {
      if (_filled[r * puzzle.size + c]) s += puzzle.values[r * puzzle.size + c];
    }
    return s;
  }

  int colSum(int c) {
    var s = 0;
    for (var r = 0; r < puzzle.size; r++) {
      if (_filled[r * puzzle.size + c]) s += puzzle.values[r * puzzle.size + c];
    }
    return s;
  }

  bool rowOk(int r) => rowSum(r) == puzzle.rowTargets[r];
  bool colOk(int c) => colSum(c) == puzzle.colTargets[c];

  int get linesOk {
    var n = 0;
    for (var k = 0; k < puzzle.size; k++) {
      if (rowOk(k)) n++;
      if (colOk(k)) n++;
    }
    return n;
  }

  bool get isSolved => linesOk == puzzle.size * 2;
  bool get canUndo => _history.isNotEmpty && !isSolved;

  void toggle(int i) {
    if (isSolved || revealed.containsKey(i)) return;
    _filled[i] = !_filled[i];
    _history.add(i);
    replay.add(i);
    moves++;
  }

  void undo() {
    if (!canUndo) return;
    final i = _history.removeLast();
    _filled[i] = !_filled[i];
    replay.add(-1);
    undos++;
  }

  static SomaGame replayed(SomaPuzzle p, List<int> steps) {
    final g = SomaGame(p);
    for (final s in steps) {
      if (s <= -2) {
        g.reveal(-2 - s);
      } else if (s < 0) {
        g.undo();
      } else if (s < p.cellCount) {
        g.toggle(s);
      }
    }
    return g;
  }
}

class SomaSpec {
  const SomaSpec({required this.size, required this.maxValue, required this.fillShare});

  final int size;

  /// Números de 1 até [maxValue].
  final int maxValue;

  /// Parte das casas pintadas na solução (0..1).
  final double fillShare;
}

/// Gera uma fase: sorteia os números e quais casas são pintadas, e calcula
/// os totais a partir disso (então sempre há solução). Toda linha e coluna
/// tem ao menos uma casa pintada e uma em branco, para não haver total
/// óbvio demais.
SomaPuzzle generateSoma(SomaSpec spec, int seed) {
  final rng = Pcg32(seed, 0x5043);
  final n = spec.size;
  for (var attempt = 0; attempt < 500; attempt++) {
    final values = [for (var i = 0; i < n * n; i++) 1 + rng.nextInt(spec.maxValue)];
    final fill = <int>{
      for (var i = 0; i < n * n; i++)
        if (rng.nextInt(1000) < spec.fillShare * 1000) i,
    };
    bool lineOk(Iterable<int> cells) {
      final k = cells.where(fill.contains).length;
      return k > 0 && k < n;
    }

    var ok = true;
    for (var r = 0; r < n && ok; r++) {
      ok =
          lineOk([for (var c = 0; c < n; c++) r * n + c]) &&
          lineOk([for (var c = 0; c < n; c++) c * n + r]);
    }
    if (!ok) continue;
    return SomaPuzzle(
      size: n,
      values: values,
      rowTargets: [
        for (var r = 0; r < n; r++)
          [for (var c = 0; c < n; c++) r * n + c]
              .where(fill.contains)
              .fold(0, (a, i) => a + values[i]),
      ],
      colTargets: [
        for (var c = 0; c < n; c++)
          [for (var r = 0; r < n; r++) r * n + c]
              .where(fill.contains)
              .fold(0, (a, i) => a + values[i]),
      ],
      solution: fill,
    );
  }
  throw StateError('Soma: não gerou fase para a seed $seed');
}

/// Sobe: colunas de blocos numerados presos no teto. O jogador escolhe uma
/// coluna e o próximo bloco sobe até encostar no último daquela coluna.
/// Blocos iguais encostados (em cima ou dos lados) se juntam e dobram de
/// valor, e isso pode virar uma reação em cadeia. Acaba quando o próximo
/// bloco não cabe em nenhuma coluna.
///
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import 'dart:math';

import '../../../core/random/pcg32.dart';

/// Versão do gerador (suba ao mudar o sorteio dos blocos).
const sobeGeneratorVersion = 1;

/// Linhas de um tabuleiro com [cols] colunas (mais alto que largo).
int sobeRows(int cols) => (cols * 1.4).round();

/// Códigos especiais no replay (jogadas normais são o número da coluna).
const sobeUndoCode = -1;
const sobeHammerCode = -2;
const sobeReviveCode = -3;
const sobeSwapCode = -4;

/// Uma junção, para a animação: onde o bloco novo ficou e o valor.
typedef SobeMerge = ({int col, int row, int value});

class _Snap {
  _Snap(this.cols, this.score, this.spawned, this.next, this.merges, this.best);
  final List<List<int>> cols;
  final int score, spawned, merges, best;
  final List<int> next;
}

class SobeGame {
  SobeGame({required this.cols, required this.seed})
    : rows = sobeRows(cols),
      columns = List.generate(cols, (_) => <int>[]) {
    // Começa com algumas fileiras no teto, para já haver o que juntar.
    final start = Pcg32(seed, 0x50BE);
    for (var c = 0; c < cols; c++) {
      final h = 1 + start.nextInt(2);
      for (var k = 0; k < h; k++) {
        columns[c].add(2 << start.nextInt(3));
      }
    }
    _settle(null);
    score = 0;
    merges = 0;
    lastMerges = const [];
    next = [_draw(), _draw()];
  }

  final int cols, rows, seed;

  /// Blocos de cada coluna, do teto para baixo.
  final List<List<int>> columns;

  /// Os dois próximos blocos (o primeiro é o da vez).
  late List<int> next;

  int score = 0;
  int moves = 0;
  int merges = 0;
  int _spawned = 0;
  int bestTile = 0;

  /// Junções da última jogada (para a animação), em ordem.
  List<SobeMerge> lastMerges = const [];

  /// Onde o último bloco lançado parou.
  ({int col, int row})? lastDrop;

  final List<_Snap> _undo = [];
  final List<int> _replay = [];
  List<int> get replay => List.unmodifiable(_replay);

  int at(int c, int r) => r < columns[c].length ? columns[c][r] : 0;

  int get maxOnBoard => columns.fold(0, (m, col) => col.fold(m, max));

  /// Próximo bloco sorteado. Os valores acompanham o maior do tabuleiro,
  /// para o jogo não ficar lento no fim (mas nunca passam de 1/32 dele).
  int _draw() {
    final r = Pcg32(seed ^ (_spawned * 0x9E3779B1 & 0xFFFFFFFF), 0x50B);
    _spawned++;
    final top = max(64, maxOnBoard);
    final levels = max(3, (log(top) / ln2).round() - 5); // 2..top/32
    // Mais chance para os pequenos.
    final roll = r.nextInt(100);
    final k = roll < 40
        ? 0
        : roll < 70
        ? 1
        : roll < 88
        ? 2
        : 3 + r.nextInt(max(1, levels - 3));
    return 2 << min(k, levels - 1);
  }

  /// Se o bloco [v] pode ir para a coluna [c]: cabe, ou junta com o último.
  bool accepts(int c, [int? v]) {
    final value = v ?? next.first;
    final col = columns[c];
    return col.length < rows || col.last == value;
  }

  bool get isOver => !List.generate(cols, accepts).any((x) => x);

  /// Revive só faz sentido depois de perder.
  bool get canRevive => isOver;

  void _snap() {
    _undo.add(
      _Snap(
        [for (final c in columns) List.of(c)],
        score,
        _spawned,
        List.of(next),
        merges,
        bestTile,
      ),
    );
    if (_undo.length > 30) _undo.removeAt(0);
  }

  /// Lança o próximo bloco na coluna [c].
  bool drop(int c) {
    if (c < 0 || c >= cols || !accepts(c)) return false;
    _snap();
    final v = next.first;
    columns[c].add(v);
    lastDrop = (col: c, row: columns[c].length - 1);
    lastMerges = [];
    _settle((c, columns[c].length - 1));
    next = [next[1], _draw()];
    moves++;
    _replay.add(c);
    return true;
  }

  /// Junta blocos iguais encostados até não sobrar nenhum par. Começa pelo
  /// bloco [active] (o que acabou de chegar ou de se juntar).
  void _settle((int, int)? active) {
    var cur = active;
    while (true) {
      final m = cur != null ? _mergeAt(cur.$1, cur.$2) : null;
      if (m != null) {
        cur = m;
        continue;
      }
      // Alguma junção nova por causa dos blocos que subiram?
      (int, int)? found;
      outer:
      for (var c = 0; c < cols; c++) {
        for (var r = 0; r < columns[c].length; r++) {
          final v = columns[c][r];
          if (r + 1 < columns[c].length && columns[c][r + 1] == v ||
              c + 1 < cols && r < columns[c + 1].length && columns[c + 1][r] == v) {
            found = (c, r);
            break outer;
          }
        }
      }
      if (found == null) break;
      cur = found;
    }
    bestTile = max(bestTile, maxOnBoard);
  }

  /// Junta o bloco em ([c], [r]) com os iguais encostados. Retorna onde o
  /// bloco resultante ficou, ou `null` se não juntou nada.
  (int, int)? _mergeAt(int c, int r) {
    final col = columns[c];
    if (r >= col.length) return null;
    final v = col[r];
    final same = <(int, int)>[];
    if (r > 0 && col[r - 1] == v) same.add((c, r - 1));
    if (r + 1 < col.length && col[r + 1] == v) same.add((c, r + 1));
    for (final n in [c - 1, c + 1]) {
      if (n >= 0 && n < cols && r < columns[n].length && columns[n][r] == v) same.add((n, r));
    }
    if (same.isEmpty) return null;
    // Cada bloco a mais dobra o valor: 2 iguais = ×2, 3 iguais = ×4…
    final value = v << same.length;
    // O resultado fica na casa mais alta da coluna (os blocos sobem).
    final targetRow = same.contains((c, r - 1)) ? r - 1 : r;
    final removeRows = <int, List<int>>{};
    for (final (sc, sr) in same) {
      (removeRows[sc] ??= []).add(sr);
    }
    (removeRows[c] ??= []).add(r);
    removeRows[c]!.remove(targetRow);
    columns[c][targetRow] = value;
    for (final e in removeRows.entries) {
      e.value.sort((a, b) => b.compareTo(a));
      for (final row in e.value) {
        columns[e.key].removeAt(row);
      }
    }
    score += value;
    merges++;
    lastMerges = [...lastMerges, (col: c, row: targetRow, value: value)];
    return (c, targetRow);
  }

  bool undo() {
    if (_undo.isEmpty) return false;
    final s = _undo.removeLast();
    for (var c = 0; c < cols; c++) {
      columns[c]
        ..clear()
        ..addAll(s.cols[c]);
    }
    score = s.score;
    _spawned = s.spawned;
    next = s.next;
    merges = s.merges;
    bestTile = s.best;
    lastMerges = const [];
    lastDrop = null;
    _replay.add(sobeUndoCode);
    return true;
  }

  /// Item "Martelo": quebra os três menores blocos do tabuleiro.
  bool hammer() {
    final all = [
      for (var c = 0; c < cols; c++)
        for (var r = 0; r < columns[c].length; r++) (c, r, columns[c][r]),
    ]..sort((a, b) => a.$3 != b.$3 ? a.$3.compareTo(b.$3) : b.$2.compareTo(a.$2));
    if (all.isEmpty) return false;
    _snap();
    final pick = all.take(3).toList()..sort((a, b) => b.$2.compareTo(a.$2));
    for (final (c, r, _) in pick) {
      columns[c].removeAt(r);
    }
    lastMerges = const [];
    _settle(null);
    _replay.add(sobeHammerCode);
    return true;
  }

  /// Item "Trocar": o próximo bloco troca de lugar com o seguinte.
  bool swap() {
    if (next[0] == next[1]) return false;
    _snap();
    next = [next[1], next[0]];
    _replay.add(sobeSwapCode);
    return true;
  }

  /// Reviver: tira o bloco mais baixo de cada coluna.
  void revive() {
    for (final col in columns) {
      if (col.isNotEmpty) col.removeLast();
    }
    _undo.clear();
    lastMerges = const [];
    _replay.add(sobeReviveCode);
  }

  /// Coluna que rende mais pontos agora (para a mãozinha e a dica).
  int? bestColumn() {
    int? best;
    var bestGain = -1;
    for (var c = 0; c < cols; c++) {
      if (!accepts(c)) continue;
      final t = SobeGame.replayed(cols, seed, [..._replay, c]);
      // Pontos, e depois espaço livre, desempatam.
      final gain = (t.score - score) * 100 + (rows - t.columns[c].length);
      if (gain > bestGain) {
        bestGain = gain;
        best = c;
      }
    }
    return best;
  }

  static SobeGame replayed(int cols, int seed, List<int> replay) {
    final g = SobeGame(cols: cols, seed: seed);
    for (final v in replay) {
      final ok = switch (v) {
        sobeUndoCode => g.undo(),
        sobeHammerCode => g.hammer(),
        sobeSwapCode => g.swap(),
        sobeReviveCode => (g..revive()).cols > 0,
        _ => g.drop(v),
      };
      if (!ok) throw const FormatException('replay inválido');
    }
    return g;
  }
}

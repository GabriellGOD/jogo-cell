/// Sobe: colunas de blocos numerados presos no teto. O jogador escolhe uma
/// coluna e o próximo bloco sobe até encostar no último daquela coluna.
/// Blocos iguais encostados (em cima ou dos lados) se juntam e dobram de
/// valor, e isso pode virar uma reação em cadeia. Acaba quando o próximo
/// bloco não cabe em nenhuma coluna.
///
/// Regras ([SobeRule]):
/// - Dobro: dois iguais encostados já juntam e dobram.
/// - Trio: blocos são potências de 3 e só um grupo de três ou mais iguais
///   ligados junta (3 iguais = ×3, 4 iguais = ×9…).
/// - Ímã: como o Dobro, mas de vez em quando vem um ímã. Ele copia o valor
///   do bloco em que encosta e puxa todos os iguais da mesma linha e da
///   mesma coluna para um só (vale pela soma, arredondada para baixo numa
///   potência de 2); o ímã some. Cabe em qualquer coluna.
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
const sobeMixCode = -5;

/// Itens com alvo: código = -((índice + 1) × [sobeItemBase] + casa), com
/// casa = linha × colunas + coluna.
const sobeItemBase = 1000000;
int sobeItemCode(SobeItem item, int cell) => -((item.index + 1) * sobeItemBase + cell);

/// Itens que o jogador usa escolhendo um bloco.
enum SobeItem { hammer, bomb, upgrade }

/// Regras do Sobe. O id (name) vai na variante: "trio:5".
enum SobeRule { dobro, trio, ima }

SobeRule sobeRuleOf(String? id) =>
    SobeRule.values.where((r) => r.name == id).firstOrNull ?? SobeRule.dobro;

/// Valor do ímã no tabuleiro e na fila (blocos normais valem 2 ou mais).
const sobeMagnet = 1;

/// Um bloco se mexendo num passo da animação. Linha [sobeLaneRow] é a faixa
/// de baixo, de onde o bloco lançado sai.
class SobeMotion {
  const SobeMotion(
    this.value,
    this.fromCol,
    this.fromRow,
    this.toCol,
    this.toRow, {
    this.toValue,
    this.vanish = false,
    this.consumed = false,
  });
  final int value;
  final int fromCol, toCol;
  final double fromRow, toRow;

  /// Valor depois do passo (bloco que recebeu a junção).
  final int? toValue;

  /// Some no lugar (martelo, bomba).
  final bool vanish;

  /// Entra em outro bloco e some ao chegar.
  final bool consumed;
}

enum SobeStepKind { fly, merge, vanish, mix }

/// Um passo da animação: todos os blocos do tabuleiro, de onde para onde.
class SobeStep {
  const SobeStep(this.kind, this.motions);
  final SobeStepKind kind;
  final List<SobeMotion> motions;
}

/// Linha de onde o bloco lançado parte (abaixo do tabuleiro).
const double sobeLaneOffset = 0.25;

/// Uma junção, para a animação: onde o bloco novo ficou e o valor.
typedef SobeMerge = ({int col, int row, int value});

class _Snap {
  _Snap(this.cols, this.score, this.spawned, this.next, this.merges, this.best);
  final List<List<int>> cols;
  final int score, spawned, merges, best;
  final List<int> next;
}

class SobeGame {
  SobeGame({required this.cols, required this.seed, this.rule = SobeRule.dobro})
    : rows = sobeRows(cols),
      columns = List.generate(cols, (_) => <int>[]) {
    // Começa com algumas fileiras no teto, para já haver o que juntar.
    final start = Pcg32(seed, 0x50BE);
    for (var c = 0; c < cols; c++) {
      final h = 1 + start.nextInt(2);
      for (var k = 0; k < h; k++) {
        columns[c].add(_pow(1 + start.nextInt(3)));
      }
    }
    _settle(null);
    score = 0;
    merges = 0;
    lastMerges = const [];
    next = [_draw(), _draw()];
  }

  /// Cópia para simular jogadas (sem desfazer, replay nem animação).
  SobeGame._copy(SobeGame o)
    : cols = o.cols,
      rows = o.rows,
      seed = o.seed,
      rule = o.rule,
      columns = [for (final c in o.columns) List.of(c)] {
    next = List.of(o.next);
    score = o.score;
    moves = o.moves;
    merges = o.merges;
    _spawned = o._spawned;
    bestTile = o.bestTile;
  }

  SobeGame copy() => SobeGame._copy(this);

  final int cols, rows, seed;
  final SobeRule rule;

  /// Base dos valores: 3 no Trio, 2 nas outras regras.
  int get base => rule == SobeRule.trio ? 3 : 2;

  /// [base] elevado a [e].
  int _pow(int e) {
    var v = 1;
    for (var k = 0; k < e; k++) {
      v *= base;
    }
    return v;
  }

  /// Grava os passos da animação (só a tela liga; o robô e o replay não).
  bool recordSteps = false;

  /// Passos da animação da última ação, em ordem.
  List<SobeStep> lastSteps = const [];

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
    final i = _spawned;
    final r = Pcg32(seed ^ (_spawned * 0x9E3779B1 & 0xFFFFFFFF), 0x50B);
    _spawned++;
    if (rule == SobeRule.ima && _magnetAt(i)) return sobeMagnet;
    // Dobro: 2..topo/32. Trio: 3..topo/27.
    final top = max(base == 2 ? 64 : 81, maxOnBoard);
    final levels = max(3, (log(top) / log(base)).round() - (base == 2 ? 5 : 3));
    // Mais chance para os pequenos.
    final roll = r.nextInt(100);
    final k = roll < 40
        ? 0
        : roll < 70
        ? 1
        : roll < 88
        ? 2
        : 3 + r.nextInt(max(1, levels - 3));
    return _pow(1 + min(k, levels - 1));
  }

  /// Ímã: cerca de 1 a cada 16 blocos, nunca dois seguidos nem no começo.
  bool _magnetAt(int i) {
    bool roll(int j) => Pcg32(seed ^ (j * 0x2C1B3C6D & 0xFFFFFFFF), 0x1A3).nextInt(100) < 6;
    return i >= 4 && roll(i) && !roll(i - 1);
  }

  /// Se o bloco [v] pode ir para a coluna [c]: cabe, ou junta com o último.
  bool accepts(int c, [int? v]) {
    final value = v ?? next.first;
    final col = columns[c];
    if (col.length < rows) return true;
    if (value == sobeMagnet) return true;
    if (col.last != value) return false;
    // No Trio o bloco só entra numa coluna cheia se fechar um grupo de 3.
    return rule != SobeRule.trio || _group(c, col.length - 1).length >= 2;
  }

  /// Blocos iguais ligados ao de ([c], [r]), contando ele.
  Set<(int, int)> _group(int c, int r) {
    final v = columns[c][r];
    final seen = <(int, int)>{(c, r)};
    final todo = [(c, r)];
    while (todo.isNotEmpty) {
      final (cc, rr) = todo.removeLast();
      for (final (nc, nr) in [(cc, rr - 1), (cc, rr + 1), (cc - 1, rr), (cc + 1, rr)]) {
        if (nc < 0 || nc >= cols || nr < 0 || nr >= columns[nc].length) continue;
        if (columns[nc][nr] != v || !seen.add((nc, nr))) continue;
        todo.add((nc, nr));
      }
    }
    return seen;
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
    _beginSteps();
    if (recordSteps) {
      _steps.add(
        SobeStep(SobeStepKind.fly, [
          ..._still(),
          SobeMotion(v, c, rows + sobeLaneOffset, c, columns[c].length.toDouble()),
        ]),
      );
    }
    columns[c].add(v);
    lastDrop = (col: c, row: columns[c].length - 1);
    lastMerges = [];
    final landed = v == sobeMagnet ? _magnet(c) : (c, columns[c].length - 1);
    _settle(landed);
    _endSteps();
    next = [next[1], _draw()];
    moves++;
    _replay.add(c);
    return true;
  }

  final List<SobeStep> _steps = [];

  void _beginSteps() => _steps.clear();
  void _endSteps() => lastSteps = recordSteps ? List.of(_steps) : const [];

  /// Todos os blocos parados onde estão.
  List<SobeMotion> _still() => [
    for (var c = 0; c < cols; c++)
      for (var r = 0; r < columns[c].length; r++)
        SobeMotion(columns[c][r], c, r.toDouble(), c, r.toDouble()),
  ];

  /// Passo em que os blocos de [gone] somem e os de baixo sobem.
  void _recordVanish(Set<(int, int)> gone) {
    if (!recordSteps) return;
    final motions = <SobeMotion>[];
    for (var c = 0; c < cols; c++) {
      var shift = 0;
      for (var r = 0; r < columns[c].length; r++) {
        final v = columns[c][r];
        if (gone.contains((c, r))) {
          shift++;
          motions.add(SobeMotion(v, c, r.toDouble(), c, r.toDouble(), vanish: true));
        } else {
          motions.add(SobeMotion(v, c, r.toDouble(), c, (r - shift).toDouble()));
        }
      }
    }
    _steps.add(SobeStep(SobeStepKind.vanish, motions));
  }

  /// Tira os blocos de [gone] (as colunas sobem para fechar o buraco).
  void _remove(Set<(int, int)> gone) {
    _recordVanish(gone);
    final byCol = <int, List<int>>{};
    for (final (c, r) in gone) {
      (byCol[c] ??= []).add(r);
    }
    for (final e in byCol.entries) {
      e.value.sort((a, b) => b.compareTo(a));
      for (final r in e.value) {
        columns[e.key].removeAt(r);
      }
    }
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
          final hit = rule == SobeRule.trio
              ? _group(c, r).length >= 3
              : r + 1 < columns[c].length && columns[c][r + 1] == v ||
                    c + 1 < cols && r < columns[c + 1].length && columns[c + 1][r] == v;
          if (hit) {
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
    if (rule == SobeRule.trio) {
      final group = _group(c, r);
      if (group.length < 3) return null;
      // 3 iguais = ×3, cada um a mais multiplica por 3 de novo.
      var value = v;
      for (var k = 2; k < group.length; k++) {
        value *= 3;
      }
      return _combine(c, r, group..remove((c, r)), value);
    }
    final same = <(int, int)>{};
    if (r > 0 && col[r - 1] == v) same.add((c, r - 1));
    if (r + 1 < col.length && col[r + 1] == v) same.add((c, r + 1));
    for (final n in [c - 1, c + 1]) {
      if (n >= 0 && n < cols && r < columns[n].length && columns[n][r] == v) same.add((n, r));
    }
    if (same.isEmpty) return null;
    // Cada bloco a mais dobra o valor: 2 iguais = ×2, 3 iguais = ×4…
    return _combine(c, r, same, v << same.length);
  }

  /// O ímã que acabou de chegar na coluna [c] pega o valor do bloco em que
  /// encostou e puxa os iguais da mesma linha e da mesma coluna para um só.
  /// O ímã some. Retorna onde ficou o bloco resultante.
  (int, int)? _magnet(int c) {
    final col = columns[c];
    final r = col.length - 1;
    int at(int cc) => cc >= 0 && cc < cols && r < columns[cc].length ? columns[cc][r] : 0;
    // O de cima; numa coluna vazia, o maior vizinho do lado.
    final v = r > 0 ? col[r - 1] : max(at(c - 1), at(c + 1));
    final pulled = <(int, int)>{
      if (v > 0) ...{
        for (var rr = 0; rr < r; rr++)
          if (col[rr] == v) (c, rr),
        for (var cc = 0; cc < cols; cc++)
          if (cc != c && at(cc) == v) (cc, r),
      },
    };
    if (pulled.length < 2) {
      // Nada para juntar: o ímã só some.
      _remove({(c, r)});
      return r > 0 ? (c, r - 1) : null;
    }
    // Vale pela soma, arredondada para baixo: 2 ou 3 blocos = ×2, 4 a 7 = ×4.
    // A força do ímã é abrir espaço, não criar valor do nada.
    col[r] = v;
    return _combine(c, r, pulled, v << (pulled.length.bitLength - 1));
  }

  /// Junta [sources] no bloco ([c], [r]) com o valor [value]. O resultado
  /// fica na casa mais alta da coluna [c] entre as que juntaram (os blocos
  /// sobem para fechar os buracos).
  (int, int) _combine(int c, int r, Set<(int, int)> sources, int value) {
    var targetRow = r;
    for (final (sc, sr) in sources) {
      if (sc == c && sr < targetRow) targetRow = sr;
    }
    final removeRows = <int, List<int>>{};
    for (final (sc, sr) in sources) {
      (removeRows[sc] ??= []).add(sr);
    }
    (removeRows[c] ??= []).add(r);
    removeRows[c]!.remove(targetRow);
    if (recordSteps) {
      final all = {...sources, (c, r)};
      final motions = <SobeMotion>[];
      for (var cc = 0; cc < cols; cc++) {
        final removed = removeRows[cc] ?? const <int>[];
        for (var rr = 0; rr < columns[cc].length; rr++) {
          final val = columns[cc][rr];
          final from = rr.toDouble();
          if (cc == c && rr == targetRow) {
            motions.add(SobeMotion(val, cc, from, c, targetRow.toDouble(), toValue: value));
          } else if (all.contains((cc, rr))) {
            motions.add(SobeMotion(val, cc, from, c, targetRow.toDouble(), consumed: true));
          } else {
            final up = removed.where((x) => x < rr).length;
            motions.add(SobeMotion(val, cc, from, cc, (rr - up).toDouble()));
          }
        }
      }
      _steps.add(SobeStep(SobeStepKind.merge, motions));
    }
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
    lastSteps = const [];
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
    _beginSteps();
    lastMerges = const [];
    _remove({for (final (c, r, _) in all.take(3)) (c, r)});
    _settle(null);
    _endSteps();
    _replay.add(sobeHammerCode);
    return true;
  }

  /// Blocos atingidos por um item usado na casa [cell] (linha × colunas +
  /// coluna). Vazio = ali não faz efeito.
  Set<(int, int)> itemArea(SobeItem item, int cell) {
    final c = cell % cols, r = cell ~/ cols;
    if (c < 0 || c >= cols || r < 0) return const {};
    switch (item) {
      case SobeItem.hammer || SobeItem.upgrade:
        return r < columns[c].length ? {(c, r)} : const {};
      case SobeItem.bomb:
        return {
          for (var cc = c - 1; cc <= c + 1; cc++)
            for (var rr = r - 1; rr <= r + 1; rr++)
              if (cc >= 0 && cc < cols && rr >= 0 && rr < columns[cc].length) (cc, rr),
        };
    }
  }

  /// Casas (vazias ou não) que a bomba cobre, para a prévia.
  Set<(int, int)> itemReach(SobeItem item, int cell) {
    if (item != SobeItem.bomb) return itemArea(item, cell);
    final c = cell % cols, r = cell ~/ cols;
    return {
      for (var cc = c - 1; cc <= c + 1; cc++)
        for (var rr = r - 1; rr <= r + 1; rr++)
          if (cc >= 0 && cc < cols && rr >= 0 && rr < rows) (cc, rr),
    };
  }

  /// Usa um item escolhendo o bloco: Martelo quebra um, Bomba quebra os
  /// vizinhos (3×3), Evoluir dobra o valor. As colunas sobem e juntam.
  bool useItemAt(SobeItem item, int cell) {
    final area = itemArea(item, cell);
    if (area.isEmpty) return false;
    _snap();
    _beginSteps();
    lastMerges = const [];
    lastDrop = null;
    if (item == SobeItem.upgrade) {
      final (c, r) = area.first;
      final v = columns[c][r];
      if (recordSteps) {
        _steps.add(
          SobeStep(SobeStepKind.merge, [
            for (final m in _still())
              m.fromCol == c && m.fromRow == r
                  ? SobeMotion(v, c, r.toDouble(), c, r.toDouble(), toValue: v * base)
                  : m,
          ]),
        );
      }
      columns[c][r] = v * base;
      _settle((c, r));
    } else {
      _remove(area);
      _settle(null);
    }
    _endSteps();
    _replay.add(sobeItemCode(item, cell));
    return true;
  }

  /// Item "Misturar": embaralha os blocos entre as colunas (cada coluna
  /// fica com a mesma altura) e junta o que encostar.
  bool mix() {
    final cells = [
      for (var c = 0; c < cols; c++)
        for (var r = 0; r < columns[c].length; r++) (c, r),
    ];
    if (cells.length < 2) return false;
    _snap();
    _beginSteps();
    lastMerges = const [];
    lastDrop = null;
    final order = List.of(cells);
    Pcg32(seed ^ (moves * 0x45D9F3B & 0xFFFFFFFF), 0x313C).shuffle(order);
    final old = [for (final c in columns) List.of(c)];
    if (recordSteps) {
      _steps.add(
        SobeStep(SobeStepKind.mix, [
          for (var k = 0; k < cells.length; k++)
            SobeMotion(
              old[order[k].$1][order[k].$2],
              order[k].$1,
              order[k].$2.toDouble(),
              cells[k].$1,
              cells[k].$2.toDouble(),
            ),
        ]),
      );
    }
    for (var k = 0; k < cells.length; k++) {
      columns[cells[k].$1][cells[k].$2] = old[order[k].$1][order[k].$2];
    }
    _settle(null);
    _endSteps();
    _replay.add(sobeMixCode);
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
    _beginSteps();
    _remove({
      for (var c = 0; c < cols; c++)
        if (columns[c].isNotEmpty) (c, columns[c].length - 1),
    });
    _endSteps();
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
      final t = copy()..drop(c);
      // Pontos, e depois espaço livre, desempatam.
      final gain = (t.score - score) * 100 + (rows - t.columns[c].length);
      if (gain > bestGain) {
        bestGain = gain;
        best = c;
      }
    }
    return best;
  }

  static SobeGame replayed(int cols, int seed, List<int> replay, {SobeRule rule = SobeRule.dobro}) {
    final g = SobeGame(cols: cols, seed: seed, rule: rule);
    for (final v in replay) {
      final ok = switch (v) {
        sobeUndoCode => g.undo(),
        sobeHammerCode => g.hammer(),
        sobeSwapCode => g.swap(),
        sobeReviveCode => (g..revive()).cols > 0,
        sobeMixCode => g.mix(),
        <= -sobeItemBase => g.useItemAt(SobeItem.values[-v ~/ sobeItemBase - 1], -v % sobeItemBase),
        _ => g.drop(v),
      };
      if (!ok) throw const FormatException('replay inválido');
    }
    return g;
  }
}

/// Robô do Sobe: olha a jogada e a seguinte (os blocos que vêm são
/// conhecidos) e prefere pontos e colunas baixas.
int? sobeBotMove(SobeGame g) {
  int? best;
  var bestVal = -1 << 40;
  int eval(SobeGame t) {
    var free = 0;
    for (final col in t.columns) {
      free += t.rows - col.length;
    }
    return t.score * 2 + free * 6;
  }

  for (var c = 0; c < g.cols; c++) {
    if (!g.accepts(c)) continue;
    final a = g.copy()..drop(c);
    var val = eval(a) - 100000;
    for (var c2 = 0; c2 < a.cols; c2++) {
      if (!a.accepts(c2)) continue;
      final b = a.copy()..drop(c2);
      final v = eval(b);
      if (v > val) val = v;
    }
    if (val > bestVal) {
      bestVal = val;
      best = c;
    }
  }
  return best;
}

/// Meta do diário: o maior bloco que o robô fez em até [goalMoves]
/// lançamentos, com 25% de folga nas jogadas. Sempre possível: o robô fez.
({int target, int moveLimit, int botMoves}) sobeDailyTarget(
  int cols,
  int seed, {
  int goalMoves = 160,
  SobeRule rule = SobeRule.dobro,
}) {
  final g = SobeGame(cols: cols, seed: seed, rule: rule);
  final firstAt = <int, int>{g.bestTile: 0};
  while (g.moves < goalMoves) {
    final c = sobeBotMove(g);
    if (c == null) break;
    g.drop(c);
    firstAt.putIfAbsent(g.bestTile, () => g.moves);
  }
  final target = g.bestTile;
  final used = firstAt[target]!;
  return (target: target, moveLimit: used + (used / 4).ceil() + 5, botMoves: used);
}

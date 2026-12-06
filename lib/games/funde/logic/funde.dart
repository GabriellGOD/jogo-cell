/// Funde: deslize todas as peças de uma vez; peças que combinam viram uma
/// só e somam pontos. Jogo de pontuação: vai até o tabuleiro travar.
///
/// Quatro regras de fusão (todas originais do hub):
/// - [FundeRule.dobro]: duas peças iguais viram o dobro (1+1=2, 2+2=4…).
/// - [FundeRule.trio]: três iguais em linha viram o triplo (1,1,1 → 3).
/// - [FundeRule.fibo]: vizinhas na sequência 1,1,2,3,5,8… se somam.
/// - [FundeRule.muralha]: como o dobro, mas com pedras fixas no caminho.
///
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import '../../../core/random/pcg32.dart';

enum FundeRule { dobro, trio, fibo, muralha }

/// 0 = cima, 1 = direita, 2 = baixo, 3 = esquerda.
typedef FundeDir = int;

class FundeTile {
  const FundeTile(this.id, this.value);
  final int id;
  final int value;
}

/// Um deslocamento da última jogada, para a animação.
class FundeSlide {
  const FundeSlide(this.id, this.value, this.from, this.to, {this.consumed = false});
  final int id;
  final int value;
  final int from;
  final int to;

  /// A peça sumiu dentro de outra ao chegar.
  final bool consumed;
}

class FundeGame {
  FundeGame({required this.size, required this.rule, required this.seed})
    : _rng = Pcg32(seed, 0xF0DE + rule.index),
      _cells = List<FundeTile?>.filled(size * size, null) {
    if (rule == FundeRule.muralha) {
      final n = (size * size / 9).round().clamp(1, size * size ~/ 4);
      final all = List.generate(size * size, (i) => i);
      _rng.shuffle(all);
      walls.addAll(all.take(n));
    }
    for (var i = 0; i < 2 + size ~/ 4; i++) {
      _spawn();
    }
    peak = bestTile;
  }

  /// Cópia para simular jogadas (sem desfazer nem replay).
  FundeGame._copy(FundeGame o)
    : size = o.size,
      rule = o.rule,
      seed = o.seed,
      _rng = o._rng.copy(),
      _cells = List.of(o._cells) {
    walls.addAll(o.walls);
    _nextId = o._nextId;
    score = o.score;
    moves = o.moves;
    merges = o.merges;
    peak = o.peak;
  }

  FundeGame copy() => FundeGame._copy(this);

  final int size;
  final FundeRule rule;
  final int seed;
  final Pcg32 _rng;
  final List<FundeTile?> _cells;
  final Set<int> walls = {};
  final List<int> _replay = [];
  int _nextId = 1;
  int score = 0;
  int moves = 0;
  int merges = 0;

  /// Maior peça que já apareceu na partida (meta do desafio diário).
  int peak = 0;

  final List<_FundeSnap> _undo = [];

  List<FundeSlide> lastSlides = const [];
  Set<int> lastMerged = const {};
  Set<int> lastSpawned = const {};

  /// Peças que sumiram com um item (casa → valor), para a animação.
  Map<int, int> lastRemoved = const {};

  int get cellCount => size * size;
  FundeTile? at(int cell) => _cells[cell];
  List<int> get replay => List.unmodifiable(_replay);
  int get bestTile => _cells.fold(0, (m, t) => t != null && t.value > m ? t.value : m);
  Iterable<MapEntry<int, FundeTile>> get tiles sync* {
    for (var i = 0; i < _cells.length; i++) {
      final t = _cells[i];
      if (t != null) yield MapEntry(i, t);
    }
  }

  /// Quantas peças novas aparecem a cada jogada (mais em tabuleiros grandes).
  int get spawnPerMove => 1 + (size - 4) ~/ 3;

  int _spawnValue() {
    final r = _rng.nextInt(100);
    return switch (rule) {
      FundeRule.trio => r < 92 ? 1 : 3,
      FundeRule.fibo => r < 85 ? 1 : 2,
      _ => r < 90 ? 1 : 2,
    };
  }

  int? _spawn() {
    final empty = [
      for (var i = 0; i < _cells.length; i++)
        if (_cells[i] == null && !walls.contains(i)) i,
    ];
    if (empty.isEmpty) return null;
    final cell = empty[_rng.nextInt(empty.length)];
    final t = FundeTile(_nextId++, _spawnValue());
    _cells[cell] = t;
    return t.id;
  }

  /// Células de cada linha na direção [d], começando pelo lado para onde
  /// as peças vão.
  List<List<int>> _lines(FundeDir d) {
    final n = size;
    return [
      for (var k = 0; k < n; k++)
        [
          for (var j = 0; j < n; j++)
            switch (d) {
              0 => j * n + k,
              2 => (n - 1 - j) * n + k,
              3 => k * n + j,
              _ => k * n + (n - 1 - j),
            },
        ],
    ];
  }

  static bool _fibPair(int a, int b) {
    if (a == 1 && b == 1) return true;
    var x = 1, y = 2;
    while (x <= a || x <= b) {
      if ((a == x && b == y) || (a == y && b == x)) return true;
      final z = x + y;
      x = y;
      y = z;
    }
    return false;
  }

  /// Quantas peças da frente de [seg] se fundem agora (1 = nenhuma).
  int _group(List<FundeTile> seg, int i) {
    final a = seg[i].value;
    switch (rule) {
      case FundeRule.trio:
        if (i + 2 < seg.length && seg[i + 1].value == a && seg[i + 2].value == a) return 3;
      case FundeRule.fibo:
        if (i + 1 < seg.length && _fibPair(a, seg[i + 1].value)) return 2;
      case FundeRule.dobro || FundeRule.muralha:
        if (i + 1 < seg.length && seg[i + 1].value == a) return 2;
    }
    return 1;
  }

  /// Calcula a jogada sem aplicar.
  ({List<FundeTile?> cells, List<FundeSlide> slides, Set<int> merged, int gained})? _slide(
    FundeDir d,
  ) {
    final out = List<FundeTile?>.filled(_cells.length, null);
    final slides = <FundeSlide>[];
    final merged = <int>{};
    var gained = 0;
    var changed = false;
    for (final line in _lines(d)) {
      // Pedras dividem a linha em trechos independentes.
      var start = 0;
      while (start < line.length) {
        var end = start;
        while (end < line.length && !walls.contains(line[end])) {
          end++;
        }
        final cells = line.sublist(start, end);
        final seg = <(int, FundeTile)>[
          for (final c in cells)
            if (_cells[c] != null) (c, _cells[c]!),
        ];
        final tilesOnly = [for (final e in seg) e.$2];
        var slot = 0;
        var i = 0;
        while (i < seg.length) {
          final g = _group(tilesOnly, i);
          final to = cells[slot];
          final head = seg[i];
          if (g == 1) {
            out[to] = head.$2;
            slides.add(FundeSlide(head.$2.id, head.$2.value, head.$1, to));
            if (head.$1 != to) changed = true;
          } else {
            var v = 0;
            for (var k = 0; k < g; k++) {
              v += seg[i + k].$2.value;
              slides.add(
                FundeSlide(
                  seg[i + k].$2.id,
                  seg[i + k].$2.value,
                  seg[i + k].$1,
                  to,
                  consumed: k > 0,
                ),
              );
            }
            out[to] = FundeTile(head.$2.id, v);
            merged.add(head.$2.id);
            gained += v;
            changed = true;
          }
          i += g;
          slot++;
        }
        start = end + 1;
      }
    }
    if (!changed) return null;
    return (cells: out, slides: slides, merged: merged, gained: gained);
  }

  bool canMove(FundeDir d) => _slide(d) != null;

  bool get isOver => !List.generate(4, canMove).any((x) => x);

  /// Desliza tudo na direção [d]. Retorna `false` se nada mudou.
  bool move(FundeDir d) {
    final r = _slide(d);
    if (r == null) return false;
    _undo.add(_FundeSnap(List.of(_cells), score, merges));
    if (_undo.length > 20) _undo.removeAt(0);
    for (var i = 0; i < _cells.length; i++) {
      _cells[i] = r.cells[i];
    }
    _replay.add(d);
    moves++;
    merges += r.merged.length;
    score += r.gained;
    lastSlides = r.slides;
    lastMerged = r.merged;
    final spawned = <int>{};
    for (var k = 0; k < spawnPerMove; k++) {
      final id = _spawn();
      if (id != null) spawned.add(id);
    }
    lastSpawned = spawned;
    if (bestTile > peak) peak = bestTile;
    return true;
  }

  /// Quantas peças vazias há (para o robô do diário).
  int get emptyCount {
    var n = 0;
    for (var i = 0; i < _cells.length; i++) {
      if (_cells[i] == null && !walls.contains(i)) n++;
    }
    return n;
  }

  void _clearAnim() {
    lastSlides = const [];
    lastMerged = const {};
    lastSpawned = const {};
    lastRemoved = const {};
  }

  /// Item "Desfazer": volta a última jogada (as peças novas não voltam
  /// iguais: o sorteio segue em frente).
  bool get canUndo => _undo.isNotEmpty;
  bool undo() {
    if (_undo.isEmpty) return false;
    final s = _undo.removeLast();
    for (var i = 0; i < _cells.length; i++) {
      _cells[i] = s.cells[i];
    }
    score = s.score;
    merges = s.merges;
    _replay.add(fundeUndoCode);
    _clearAnim();
    return true;
  }

  /// Tira as [k] menores peças do tabuleiro. Retorna quantas tirou.
  int _removeSmallest(int k) {
    final list = tiles.toList()..sort((a, b) => a.value.value.compareTo(b.value.value));
    var removed = 0;
    for (final e in list.take(k)) {
      _cells[e.key] = null;
      removed++;
    }
    _undo.clear();
    _clearAnim();
    return removed;
  }

  /// Item "Martelo": quebra as três menores peças.
  bool hammer() {
    if (tiles.isEmpty) return false;
    _removeSmallest(3);
    _replay.add(fundeHammerCode);
    return true;
  }

  /// Próximo valor da peça [v] na regra (item "Evoluir").
  int nextValue(int v) => switch (rule) {
    FundeRule.trio => v * 3,
    FundeRule.fibo => () {
      var a = 1, b = 2;
      while (a <= v) {
        final c = a + b;
        a = b;
        b = c;
      }
      return a;
    }(),
    _ => v * 2,
  };

  /// Casas atingidas por um item usado em [cell] (só casas do tabuleiro).
  Set<int> itemArea(FundeItem item, int cell) {
    if (cell < 0 || cell >= cellCount) return const {};
    switch (item) {
      case FundeItem.hammer || FundeItem.upgrade:
        return _cells[cell] == null ? const {} : {cell};
      case FundeItem.bomb:
        final x = cell % size, y = cell ~/ size;
        final area = {
          for (var j = y - 1; j <= y + 1; j++)
            for (var i = x - 1; i <= x + 1; i++)
              if (i >= 0 && j >= 0 && i < size && j < size) j * size + i,
        };
        return area.any((c) => _cells[c] != null) ? area : const {};
    }
  }

  /// Usa um item escolhendo a casa: Martelo quebra a peça, Bomba limpa o
  /// 3×3 em volta, Evoluir sobe a peça um nível.
  bool useItemAt(FundeItem item, int cell) {
    final area = itemArea(item, cell);
    if (area.isEmpty) return false;
    _undo.add(_FundeSnap(List.of(_cells), score, merges));
    switch (item) {
      case FundeItem.hammer || FundeItem.bomb:
        final removed = <int, int>{};
        for (final c in area) {
          if (_cells[c] case final t?) removed[c] = t.value;
          _cells[c] = null;
        }
        _replay.add(fundeItemCode(item, cell));
        _clearAnim();
        lastRemoved = removed;
        return true;
      case FundeItem.upgrade:
        final t = _cells[cell]!;
        _cells[cell] = FundeTile(t.id, nextValue(t.value));
        if (bestTile > peak) peak = bestTile;
    }
    _replay.add(fundeItemCode(item, cell));
    _clearAnim();
    lastMerged = item == FundeItem.upgrade ? {_cells[cell]!.id} : const {};
    return true;
  }

  /// Item "Misturar": as peças trocam de casa ao acaso (pedras ficam).
  bool mix() {
    final list = [for (final e in tiles) e.value];
    if (list.length < 2) return false;
    final free = [
      for (var i = 0; i < _cells.length; i++)
        if (!walls.contains(i)) i,
    ];
    _undo.add(_FundeSnap(List.of(_cells), score, merges));
    final before = {for (final e in tiles) e.value.id: e.key};
    _rng.shuffle(free);
    for (var i = 0; i < _cells.length; i++) {
      _cells[i] = null;
    }
    for (var k = 0; k < list.length; k++) {
      _cells[free[k]] = list[k];
    }
    lastSlides = [
      for (final e in tiles) FundeSlide(e.value.id, e.value.value, before[e.value.id]!, e.key),
    ];
    lastMerged = const {};
    lastSpawned = const {};
    _replay.add(fundeMixCode);
    return true;
  }

  /// Reviver: quebra um terço das peças (as menores).
  bool get canRevive => isOver;
  void revive() {
    _removeSmallest((tiles.length / 3).ceil());
    _replay.add(fundeReviveCode);
  }

  static FundeGame replayed(int size, FundeRule rule, int seed, List<int> replay) {
    final g = FundeGame(size: size, rule: rule, seed: seed);
    for (final d in replay) {
      final ok = switch (d) {
        fundeUndoCode => g.undo(),
        fundeHammerCode => g.hammer(),
        fundeReviveCode => (g..revive()).tiles.isNotEmpty || true,
        fundeMixCode => g.mix(),
        >= fundeItemBase => g.useItemAt(
          FundeItem.values[d ~/ fundeItemBase - 1],
          d % fundeItemBase,
        ),
        _ => d >= 0 && d <= 3 && g.move(d),
      };
      if (!ok) throw const FormatException('replay inválido');
    }
    return g;
  }
}

/// Códigos de itens no replay do Funde (jogadas normais são 0..3).
const fundeUndoCode = 10;
const fundeHammerCode = 11;
const fundeReviveCode = 12;
const fundeMixCode = 13;

/// Itens com alvo: código = (índice + 1) × [fundeItemBase] + casa.
const fundeItemBase = 1000000;
int fundeItemCode(FundeItem item, int cell) => (item.index + 1) * fundeItemBase + cell;

/// Itens que o jogador usa escolhendo uma casa.
enum FundeItem { hammer, bomb, upgrade }

/// Meta do desafio diário: fazer a peça [target] em até [moveLimit]
/// jogadas. Calculada por um robô que joga a mesma seed: ele chegou lá em
/// [botMoves] jogadas, então a meta é sempre possível.
typedef DailyTarget = ({int target, int moveLimit, int botMoves});

/// Robô simples do Funde: olha duas jogadas à frente (o sorteio é
/// determinístico, então a simulação é exata) e prefere pontos e espaço.
int? fundeBotMove(FundeGame g) {
  int? best;
  var bestVal = -1 << 40;
  for (var d = 0; d < 4; d++) {
    final a = g.copy();
    if (!a.move(d)) continue;
    var val = a.score * 4 + a.emptyCount * 3;
    var any = false;
    for (var d2 = 0; d2 < 4; d2++) {
      final b = a.copy();
      if (!b.move(d2)) continue;
      final v = b.score * 4 + b.emptyCount * 3;
      if (!any || v > val) val = v;
      any = true;
    }
    if (!any) val -= 100000;
    if (val > bestVal) {
      bestVal = val;
      best = d;
    }
  }
  return best;
}

/// Calcula a meta do diário jogando com o robô (no máximo [maxMoves]).
/// A meta é a maior peça que o robô fez até [goalMoves] jogadas; o limite
/// dá 25% de folga sobre as jogadas que ele usou.
DailyTarget fundeDailyTarget(int size, FundeRule rule, int seed, {int goalMoves = 160}) {
  final g = FundeGame(size: size, rule: rule, seed: seed);
  final firstAt = <int, int>{g.peak: 0};
  while (g.moves < goalMoves) {
    final d = fundeBotMove(g);
    if (d == null) break;
    g.move(d);
    firstAt.putIfAbsent(g.peak, () => g.moves);
  }
  final target = g.peak;
  final used = firstAt[target]!;
  return (target: target, moveLimit: used + (used / 4).ceil() + 5, botMoves: used);
}

class _FundeSnap {
  _FundeSnap(this.cells, this.score, this.merges);
  final List<FundeTile?> cells;
  final int score;
  final int merges;
}

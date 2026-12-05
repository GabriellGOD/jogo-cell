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
  }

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

  final List<_FundeSnap> _undo = [];

  List<FundeSlide> lastSlides = const [];
  Set<int> lastMerged = const {};
  Set<int> lastSpawned = const {};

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
    return true;
  }

  void _clearAnim() {
    lastSlides = const [];
    lastMerged = const {};
    lastSpawned = const {};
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

class _FundeSnap {
  _FundeSnap(this.cells, this.score, this.merges);
  final List<FundeTile?> cells;
  final int score;
  final int merges;
}

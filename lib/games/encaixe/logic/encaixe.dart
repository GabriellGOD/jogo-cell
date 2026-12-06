/// Encaixe: arraste peças para a grade. Linhas ou colunas completas somem e
/// dão pontos. Jogo de pontuação: acaba quando nenhuma peça da mão cabe.
///
/// Diferencial: o jogador tem alguns "giros" para virar uma peça 90°.
/// Ganha mais um giro a cada vez que limpa duas ou mais linhas de uma vez.
///
/// Regras puras: sem Flutter, prontas para validar replays num servidor.
library;

import '../../../core/random/pcg32.dart';

typedef Cell2 = ({int x, int y});

class EncaixePiece {
  EncaixePiece(this.shape, List<Cell2> cells) : cells = _normalize(cells);

  /// Índice do formato (define a cor).
  final int shape;
  final List<Cell2> cells;

  int get width => cells.fold(0, (m, c) => c.x + 1 > m ? c.x + 1 : m);
  int get height => cells.fold(0, (m, c) => c.y + 1 > m ? c.y + 1 : m);

  /// Gira 90° no sentido horário.
  EncaixePiece rotated() => EncaixePiece(shape, [for (final c in cells) (x: -c.y, y: c.x)]);

  static List<Cell2> _normalize(List<Cell2> cs) {
    var mx = 1 << 20, my = 1 << 20;
    for (final c in cs) {
      if (c.x < mx) mx = c.x;
      if (c.y < my) my = c.y;
    }
    return [for (final c in cs) (x: c.x - mx, y: c.y - my)];
  }
}

List<Cell2> _parse(String s) {
  final rows = s.split('/');
  return [
    for (var y = 0; y < rows.length; y++)
      for (var x = 0; x < rows[y].length; x++)
        if (rows[y][x] == '#') (x: x, y: y),
  ];
}

/// Formatos e pesos. Os grandes só aparecem em tabuleiros grandes.
const _shapes = [
  ('#', 3, 0),
  ('##', 6, 0),
  ('###', 6, 0),
  ('####', 4, 0),
  ('#####', 2, 0),
  ('##/#.', 6, 0),
  ('##/##', 5, 0),
  ('###/###/###', 2, 0),
  ('#../#../###', 3, 0),
  ('#./#./##', 4, 0),
  ('###/.#.', 4, 0),
  ('.##/##.', 3, 0),
  ('#.#/###', 2, 0),
  ('##/##/##', 3, 0),
  ('.#./###/.#.', 2, 10),
  ('####/####', 2, 12),
  ('######', 2, 12),
  ('####/####/####/####', 1, 16),
];

/// Códigos de itens no replay do Encaixe (giros usam -1..-3).
const encaixeShuffleCode = -10;
const encaixeBombCode = -11;
const encaixeReviveCode = -12;

class EncaixeGame {
  EncaixeGame({required this.size, required this.seed}) : _rng = Pcg32(seed, 0xE7CA) {
    _board = List<int>.filled(size * size, -1);
    _deal();
  }

  final int size;
  final int seed;
  final Pcg32 _rng;
  late final List<int> _board;
  final List<EncaixePiece?> hand = [null, null, null];
  final List<int> _replay = [];

  int score = 0;
  int moves = 0;
  int lines = 0;
  int streak = 0;
  int rotations = 3;

  /// Linhas e colunas limpas na última jogada (para a animação).
  List<int> lastRows = const [];
  List<int> lastCols = const [];
  int lastGain = 0;

  List<int> get replay => List.unmodifiable(_replay);

  /// Formato na célula, ou -1 se vazia.
  int at(int x, int y) => _board[y * size + x];

  void _deal() {
    final pool = [
      for (var i = 0; i < _shapes.length; i++)
        if (_shapes[i].$3 <= size)
          for (var w = 0; w < _shapes[i].$2; w++) i,
    ];
    for (var k = 0; k < hand.length; k++) {
      final s = pool[_rng.nextInt(pool.length)];
      var p = EncaixePiece(s, _parse(_shapes[s].$1));
      for (var r = _rng.nextInt(4); r > 0; r--) {
        p = p.rotated();
      }
      hand[k] = p;
    }
  }

  bool fits(EncaixePiece p, int x, int y) {
    for (final c in p.cells) {
      final cx = x + c.x, cy = y + c.y;
      if (cx < 0 || cy < 0 || cx >= size || cy >= size) return false;
      if (_board[cy * size + cx] >= 0) return false;
    }
    return true;
  }

  bool fitsAnywhere(EncaixePiece p) {
    for (var y = 0; y + p.height <= size; y++) {
      for (var x = 0; x + p.width <= size; x++) {
        if (fits(p, x, y)) return true;
      }
    }
    return false;
  }

  bool get isOver {
    for (final p in hand) {
      if (p == null) continue;
      var q = p;
      // Cada giro de 90° gasta um: com 1 giro só dá para chegar a 90°, não
      // a 180° (antes contava todos os lados e o jogo não percebia a derrota).
      for (var r = 0; r <= (rotations < 3 ? rotations : 3); r++) {
        if (fitsAnywhere(q)) return false;
        q = q.rotated();
      }
    }
    return true;
  }

  /// Gira a peça da mão [slot], gastando um giro.
  bool rotate(int slot) {
    final p = hand[slot];
    if (p == null || rotations <= 0) return false;
    hand[slot] = p.rotated();
    rotations--;
    _replay.add(-1 - slot);
    return true;
  }

  /// Coloca a peça [slot] com o canto em ([x], [y]).
  bool place(int slot, int x, int y) {
    final p = hand[slot];
    if (p == null || !fits(p, x, y)) return false;
    for (final c in p.cells) {
      _board[(y + c.y) * size + x + c.x] = p.shape;
    }
    hand[slot] = null;
    _replay.add(slot * 1000000 + y * 1000 + x);
    moves++;

    final rows = [
      for (var r = 0; r < size; r++)
        if (List.generate(size, (i) => _board[r * size + i]).every((v) => v >= 0)) r,
    ];
    final cols = [
      for (var c = 0; c < size; c++)
        if (List.generate(size, (i) => _board[i * size + c]).every((v) => v >= 0)) c,
    ];
    for (final r in rows) {
      for (var i = 0; i < size; i++) {
        _board[r * size + i] = -1;
      }
    }
    for (final c in cols) {
      for (var i = 0; i < size; i++) {
        _board[i * size + c] = -1;
      }
    }
    final cleared = rows.length + cols.length;
    var gain = p.cells.length;
    if (cleared > 0) {
      streak++;
      // Várias linhas de uma vez valem bem mais; sequências multiplicam.
      gain += cleared * cleared * size * streak;
      if (cleared >= 2) rotations++;
    } else {
      streak = 0;
    }
    lines += cleared;
    score += gain;
    lastGain = gain;
    lastRows = rows;
    lastCols = cols;
    if (hand.every((h) => h == null)) _deal();
    return true;
  }

  void _clearAnim() {
    lastRows = const [];
    lastCols = const [];
    lastGain = 0;
  }

  /// Item "Nova mão": troca as peças da mão.
  bool shuffle() {
    _deal();
    _replay.add(encaixeShuffleCode);
    _clearAnim();
    return true;
  }

  int _filledIn(int x, int y, int w, int h) {
    var c = 0;
    for (var j = y; j < y + h; j++) {
      for (var i = x; i < x + w; i++) {
        if (_board[j * size + i] >= 0) c++;
      }
    }
    return c;
  }

  /// Item "Bomba": limpa a área quadrada mais cheia (3×3, ou maior em
  /// tabuleiros grandes).
  bool bomb() {
    final k = size >= 14 ? 4 : 3;
    var best = -1, bx = 0, by = 0;
    for (var y = 0; y + k <= size; y++) {
      for (var x = 0; x + k <= size; x++) {
        final f = _filledIn(x, y, k, k);
        if (f > best) {
          best = f;
          bx = x;
          by = y;
        }
      }
    }
    if (best <= 0) return false;
    for (var j = by; j < by + k; j++) {
      for (var i = bx; i < bx + k; i++) {
        _board[j * size + i] = -1;
      }
    }
    _replay.add(encaixeBombCode);
    _clearAnim();
    return true;
  }

  /// Reviver: limpa as duas linhas e as duas colunas mais cheias e dá uma
  /// mão nova.
  bool get canRevive => isOver;
  void revive() {
    final rows = List.generate(size, (r) => r)
      ..sort((a, b) => _filledIn(0, b, size, 1).compareTo(_filledIn(0, a, size, 1)));
    final cols = List.generate(size, (c) => c)
      ..sort((a, b) => _filledIn(b, 0, 1, size).compareTo(_filledIn(a, 0, 1, size)));
    for (final r in rows.take(2)) {
      for (var i = 0; i < size; i++) {
        _board[r * size + i] = -1;
      }
    }
    for (final c in cols.take(2)) {
      for (var i = 0; i < size; i++) {
        _board[i * size + c] = -1;
      }
    }
    _deal();
    _replay.add(encaixeReviveCode);
    _clearAnim();
  }

  static EncaixeGame replayed(int size, int seed, List<int> replay) {
    final g = EncaixeGame(size: size, seed: seed);
    for (final v in replay) {
      final ok = switch (v) {
        encaixeShuffleCode => g.shuffle(),
        encaixeBombCode => g.bomb(),
        encaixeReviveCode => (g..revive()).size > 0,
        _ => v < 0 ? g.rotate(-1 - v) : g.place(v ~/ 1000000, v % 1000, (v ~/ 1000) % 1000),
      };
      if (!ok) throw const FormatException('replay inválido');
    }
    return g;
  }
}

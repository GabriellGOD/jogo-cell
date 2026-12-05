/// Saída: tocar um bloco faz ele deslizar na direção da seta. Se o caminho
/// até a borda estiver livre, ele sai; se não, é um erro. Esvazie o tabuleiro.
///
/// O tabuleiro começa cheio. Algumas casas têm blocos empilhados: ao tirar
/// o de cima, aparece outro embaixo (desenhado com outra cor).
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
  SaidaPuzzle({
    required this.width,
    required this.height,
    required this.blocks,
    this.under = const {},
    this.solution,
  });

  final int width;
  final int height;

  /// Bloco de cima de cada célula (`y * width + x`).
  final Map<int, SaidaBlock> blocks;

  /// Blocos embaixo do de cima, do próximo ao último.
  final Map<int, List<SaidaBlock>> under;

  /// Uma ordem de toques que esvazia o tabuleiro.
  final List<int>? solution;

  int get cellCount => width * height;

  /// Total de blocos, contando os empilhados.
  int get blockCount => blocks.length + under.values.fold(0, (a, l) => a + l.length);
}

/// Caminho de um bloco que sai de [cell] na direção [d], até a borda.
Iterable<int> saidaRay(int width, int height, int cell, Dir d) sync* {
  var x = cell % width, y = cell ~/ width;
  while (true) {
    switch (d) {
      case 0:
        y--;
      case 1:
        x++;
      case 2:
        y++;
      default:
        x--;
    }
    if (x < 0 || y < 0 || x >= width || y >= height) return;
    yield y * width + x;
  }
}

class SaidaGame {
  SaidaGame(this.puzzle)
    : _blocks = Map.of(puzzle.blocks),
      _under = {for (final e in puzzle.under.entries) e.key: List.of(e.value)};

  final SaidaPuzzle puzzle;
  final Map<int, SaidaBlock> _blocks;
  final Map<int, List<SaidaBlock>> _under;
  final List<(int, SaidaBlock)> _history = [];
  final List<int> _replay = [];
  int _exits = 0;
  int _mistakes = 0;
  int _mixes = 0;

  int get moves => _exits;
  int get exits => _exits;
  int get mistakes => _mistakes;

  /// Blocos que faltam, contando os empilhados.
  int get remaining => _blocks.length + _under.values.fold(0, (a, l) => a + l.length);
  bool get isSolved => _blocks.isEmpty;
  bool get canUndo => _history.isNotEmpty;
  List<int> get replay => List.unmodifiable(_replay);
  Iterable<MapEntry<int, SaidaBlock>> get blocks => _blocks.entries;

  /// Quantos blocos há embaixo do de cima em [cell].
  int stackBelow(int cell) => _under[cell]?.length ?? 0;

  /// Direção atual do bloco (já considerando os giros).
  Dir dirOf(SaidaBlock b) => b.rotating ? (b.dir + _exits) % 4 : b.dir;

  /// Células do caminho do bloco até a borda.
  Iterable<int> ray(int cell, Dir d) => saidaRay(puzzle.width, puzzle.height, cell, d);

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
    final below = _under[cell];
    if (below != null && below.isNotEmpty) {
      _blocks[cell] = below.removeAt(0);
      if (below.isEmpty) _under.remove(cell);
    }
    _history.add((cell, b));
    _exits++;
    return TapResult.exited;
  }

  /// Reviver: perdoa um erro (devolve uma vida).
  void forgiveMistake() {
    if (_mistakes > 0) _mistakes--;
    _replay.add(saidaReviveCode);
  }

  /// Devolve o último bloco que saiu. Erros não são desfeitos.
  void undo() {
    if (_history.isEmpty) return;
    final (cell, b) = _history.removeLast();
    final shown = _blocks[cell];
    if (shown != null) (_under[cell] ??= []).insert(0, shown);
    _blocks[cell] = b;
    _exits--;
    _replay.add(-1);
  }

  /// Item "Misturar": novas setas para todos os blocos que sobraram, com
  /// saída garantida. Não dá para desfazer o que veio antes.
  bool mix() {
    if (_blocks.isEmpty) return false;
    final rng = Pcg32(puzzle.cellCount * 7919 + _replay.length, 0x5A1E + _mixes++);
    final layers = {for (final c in _blocks.keys) c: 1 + stackBelow(c)};
    final rotating = {
      for (final c in _blocks.keys)
        c: [_blocks[c]!.rotating, for (final b in _under[c] ?? const <SaidaBlock>[]) b.rotating],
    };
    final built = _assign(puzzle.width, puzzle.height, layers, rng, exitsSoFar: _exits,
        rotatingOf: (c, layer) => rotating[c]![layer]);
    _blocks
      ..clear()
      ..addAll(built.top);
    _under
      ..clear()
      ..addAll(built.under);
    _history.clear();
    _replay.add(saidaMixCode);
    return true;
  }

  static SaidaGame replayed(SaidaPuzzle p, List<int> replay) {
    final g = SaidaGame(p);
    for (final v in replay) {
      if (v == -1) {
        g.undo();
      } else if (v == saidaReviveCode) {
        g.forgiveMistake();
      } else if (v == saidaMixCode) {
        g.mix();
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

/// Código do reviver no replay.
const saidaReviveCode = -2;

/// Código do item "Misturar" no replay.
const saidaMixCode = -3;

/// Versão do gerador (suba ao mudar o algoritmo).
const int saidaGeneratorVersion = 2;

class SaidaSpec {
  const SaidaSpec({
    required this.width,
    required this.height,
    this.stackShare = 0,
    this.rotatingShare = 0,
  });

  final int width;
  final int height;

  /// Parte das casas com um segundo bloco embaixo.
  final double stackShare;
  final double rotatingShare;
}

/// Monta o tabuleiro de trás para a frente, de dentro para fora: cada bloco
/// novo aponta para um lado ainda livre. Tirar na ordem inversa da montagem
/// sempre funciona, então toda fase tem solução, e o tabuleiro sai cheio.
SaidaPuzzle generateSaida(SaidaSpec spec, int seed) {
  final rng = Pcg32(seed, 0x5A1D);
  final cells = spec.width * spec.height;
  final stackPer = (spec.stackShare * 1000).round();
  final rotPer = (spec.rotatingShare * 1000).round();
  final layers = {for (var c = 0; c < cells; c++) c: rng.nextInt(1000) < stackPer ? 2 : 1};
  final rot = <(int, int), bool>{};
  final built = _assign(spec.width, spec.height, layers, rng, rotatingOf: (c, layer) {
    return rot[(c, layer)] ??= rng.nextInt(1000) < rotPer;
  });
  return SaidaPuzzle(
    width: spec.width,
    height: spec.height,
    blocks: built.top,
    under: built.under,
    solution: built.solution,
  );
}

/// Dá setas para [layers] (blocos por casa). [exitsSoFar] conta saídas que
/// já aconteceram (para a direção dos giratórios).
({Map<int, SaidaBlock> top, Map<int, List<SaidaBlock>> under, List<int> solution}) _assign(
  int w,
  int h,
  Map<int, int> layers,
  Pcg32 rng, {
  int exitsSoFar = 0,
  required bool Function(int cell, int layer) rotatingOf,
}) {
  int depth(int c) {
    final x = c % w, y = c ~/ w;
    final a = x < w - 1 - x ? x : w - 1 - x;
    final b = y < h - 1 - y ? y : h - 1 - y;
    return a < b ? a : b;
  }

  for (var attempt = 0; attempt < 6; attempt++) {
    final noise = attempt < 5 ? 1.5 * (1 - attempt / 5) : 0.0;
    final keyed = [
      for (final c in layers.keys) (c, -depth(c) + rng.nextUint32() / 0x100000000 * noise),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    final placed = <int>{};
    // Montagem: (casa, direção de saída, camada); camada 0 = a de cima.
    final steps = <(int, Dir, int)>[];
    var ok = true;
    for (final (c, _) in keyed) {
      final free = [
        for (var d = 0; d < 4; d++)
          if (saidaRay(w, h, c, d).every((r) => !placed.contains(r))) d,
      ];
      if (free.isEmpty) {
        ok = false;
        break;
      }
      placed.add(c);
      final n = layers[c]!;
      // Camadas da casa: de baixo (montada primeiro) para cima.
      for (var layer = n - 1; layer >= 0; layer--) {
        steps.add((c, free[rng.nextInt(free.length)], layer));
      }
    }
    if (!ok) continue;
    final total = steps.length;
    final top = <int, SaidaBlock>{};
    final under = <int, List<SaidaBlock>>{};
    for (var k = total - 1; k >= 0; k--) {
      final (c, dRemoval, layer) = steps[k];
      final rotating = rotatingOf(c, layer);
      final exitsBefore = exitsSoFar + (total - 1 - k);
      final b = SaidaBlock(
        rotating ? ((dRemoval - exitsBefore) % 4 + 4) % 4 : dRemoval,
        rotating: rotating,
      );
      if (layer == 0) {
        top[c] = b;
      } else {
        (under[c] ??= []).add(b);
      }
    }
    return (top: top, under: under, solution: [for (final s in steps.reversed) s.$1]);
  }
  throw StateError('Saída: não foi possível montar');
}

/// Fração de blocos que podem sair já no início (quanto menor, mais difícil).
double saidaFreeShare(SaidaPuzzle p) {
  final g = SaidaGame(p);
  final free = p.blocks.keys.where(g.canExit).length;
  return free / p.blocks.length;
}

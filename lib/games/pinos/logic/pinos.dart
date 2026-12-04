/// Pinos: regras puras e gerador. Sem Flutter.
///
/// O tabuleiro tem pranchas empilhadas em camadas. Cada prancha fica presa
/// por um ou mais pinos coloridos. Um pino só sai se nenhuma prancha mais
/// alta cobrir a casa dele. Quando a prancha perde o último pino, ela cai e
/// libera o que estava embaixo. Os pinos retirados vão para uma bandeja com
/// poucos espaços; três da mesma cor na bandeja somem. Bandeja cheia é
/// derrota. O objetivo é derrubar todas as pranchas.
library;

import '../../../core/random/pcg32.dart';

/// Mude ao alterar o gerador: as fases da campanha mudariam.
const pinosGeneratorVersion = 1;

/// Pinos iguais que somem juntos da bandeja.
const pinosMatch = 3;

/// Prancha reta: de [cells.first] a [cells.last], na camada [layer]
/// (maior = mais alta).
class PinosPlank {
  const PinosPlank({required this.cells, required this.layer});
  final List<int> cells;
  final int layer;
}

/// Pino na casa [cell], prendendo a prancha [plank], com a cor [color].
class PinosPin {
  const PinosPin({required this.cell, required this.plank, required this.color});
  final int cell;
  final int plank;
  final int color;
}

class PinosPuzzle {
  const PinosPuzzle({
    required this.width,
    required this.height,
    required this.planks,
    required this.pins,
    required this.traySize,
    required this.colors,
    required this.solution,
  });

  final int width, height;
  final List<PinosPlank> planks;
  final List<PinosPin> pins;
  final int traySize;
  final int colors;

  /// Uma ordem de retirada (índices de [pins]) que resolve a fase.
  final List<int> solution;

  int get cellCount => width * height;
}

/// Resultado de um toque.
enum PinosTap { none, blocked, removed }

/// Estado de uma partida.
class PinosGame {
  PinosGame(this.puzzle) : _pinIn = List.filled(puzzle.pins.length, true) {
    _plankPins = List.generate(puzzle.planks.length, (_) => 0);
    for (final p in puzzle.pins) {
      _plankPins[p.plank]++;
    }
  }

  final PinosPuzzle puzzle;
  final List<bool> _pinIn;
  late final List<int> _plankPins;
  final List<int> _tray = []; // índices de pinos
  final List<_Step> _history = [];
  final List<int> replay = [];
  int moves = 0;
  int undos = 0;

  List<int> get tray => List.unmodifiable(_tray);
  bool pinIn(int i) => _pinIn[i];
  bool plankUp(int i) => _plankPins[i] > 0;
  int get pinsLeft => _pinIn.where((e) => e).length;
  int get planksLeft => _plankPins.where((e) => e > 0).length;
  bool get isSolved => planksLeft == 0;
  bool get isFailed => _tray.length >= puzzle.traySize;
  bool get canUndo => _history.isNotEmpty && !isSolved;

  /// Pino [i] está livre se nenhuma prancha mais alta, ainda no lugar,
  /// cobre a casa dele.
  bool isFree(int i) {
    if (!_pinIn[i]) return false;
    final pin = puzzle.pins[i];
    final layer = puzzle.planks[pin.plank].layer;
    for (var k = 0; k < puzzle.planks.length; k++) {
      final q = puzzle.planks[k];
      if (q.layer > layer && plankUp(k) && q.cells.contains(pin.cell)) return false;
    }
    return true;
  }

  /// O pino que o jogador vê por cima na casa [cell], se houver.
  int? topPinAt(int cell) {
    int? best;
    var bestLayer = -1;
    for (var i = 0; i < puzzle.pins.length; i++) {
      final p = puzzle.pins[i];
      if (!_pinIn[i] || p.cell != cell) continue;
      final l = puzzle.planks[p.plank].layer;
      if (l > bestLayer) {
        best = i;
        bestLayer = l;
      }
    }
    return best;
  }

  /// Prancha mais alta, ainda no lugar, que cobre [cell].
  int? topPlankAt(int cell) {
    int? best;
    var bestLayer = -1;
    for (var k = 0; k < puzzle.planks.length; k++) {
      final q = puzzle.planks[k];
      if (plankUp(k) && q.cells.contains(cell) && q.layer > bestLayer) {
        best = k;
        bestLayer = q.layer;
      }
    }
    return best;
  }

  /// Último pino retirado e prancha que caiu com ele (para animar).
  int? lastPin;
  int? lastFallen;
  List<int> lastCleared = const [];

  /// Toque na casa [cell].
  PinosTap tap(int cell) {
    if (isSolved || isFailed) return PinosTap.none;
    final i = topPinAt(cell);
    if (i == null) return PinosTap.none;
    if (!isFree(i)) return PinosTap.blocked;
    remove(i);
    return PinosTap.removed;
  }

  /// Retira o pino [i] (precisa estar livre).
  void remove(int i) {
    assert(isFree(i));
    final pin = puzzle.pins[i];
    final trayBefore = List<int>.of(_tray);
    _pinIn[i] = false;
    _plankPins[pin.plank]--;
    _tray.add(i);
    final same = _tray.where((t) => puzzle.pins[t].color == pin.color).toList();
    if (same.length >= pinosMatch) {
      lastCleared = same.take(pinosMatch).toList();
      _tray.removeWhere(lastCleared.contains);
    } else {
      lastCleared = const [];
    }
    lastPin = i;
    lastFallen = _plankPins[pin.plank] == 0 ? pin.plank : null;
    _history.add(_Step(i, trayBefore));
    replay.add(i);
    moves++;
  }

  void undo() {
    if (!canUndo) return;
    final s = _history.removeLast();
    final pin = puzzle.pins[s.pin];
    _pinIn[s.pin] = true;
    _plankPins[pin.plank]++;
    _tray
      ..clear()
      ..addAll(s.trayBefore);
    lastPin = null;
    lastFallen = null;
    lastCleared = const [];
    replay.add(-1);
    undos++;
  }

  /// Reaplica um [replay] gravado (-1 = desfazer).
  static PinosGame replayed(PinosPuzzle p, List<int> steps) {
    final g = PinosGame(p);
    for (final s in steps) {
      if (s < 0) {
        g.undo();
      } else if (g.isFree(s)) {
        g.remove(s);
      }
    }
    return g;
  }
}

class _Step {
  _Step(this.pin, this.trayBefore);
  final int pin;
  final List<int> trayBefore;
}

/// Parâmetros de geração.
class PinosSpec {
  const PinosSpec({
    required this.width,
    required this.height,
    required this.planks,
    required this.colors,
    required this.traySize,
    required this.overlap,
    required this.mixing,
  });

  final int width, height;
  final int planks;
  final int colors;
  final int traySize;

  /// Chance (0..1) de cada prancha nova cobrir uma que já existe.
  final double overlap;

  /// Quanto as cores se misturam na ordem de solução (0..1). Mais mistura
  /// exige mais planejamento para não encher a bandeja.
  final double mixing;
}

/// Gera uma fase sempre solucionável.
///
/// 1. Coloca as pranchas uma a uma, cada uma numa camada acima das
///    anteriores, preferindo cobrir pranchas já postas.
/// 2. Põe pinos nas pontas e ajusta o total para um múltiplo de 3.
/// 3. Acha uma ordem válida de retirada (só pinos livres).
/// 4. Pinta os pinos seguindo essa ordem, em trincas, misturando as cores
///    só enquanto a bandeja da solução nunca encher.
PinosPuzzle generatePinos(PinosSpec spec, int seed) {
  final rng = Pcg32(seed, 0x9105);
  final w = spec.width, h = spec.height;

  // 1. Pranchas.
  final planks = <PinosPlank>[];
  final cover = List<int>.filled(w * h, 0); // quantas pranchas cobrem a casa
  for (var n = 0; n < spec.planks; n++) {
    List<int>? best;
    var bestScore = -1000000; // sem deslocamento de bits: no web eles viram sem sinal
    final wantOverlap = rng.nextInt(1000) < spec.overlap * 1000;
    for (var attempt = 0; attempt < 24; attempt++) {
      final horizontal = rng.nextInt(2) == 0;
      final maxLen = horizontal ? w : h;
      final len = 2 + rng.nextInt(maxLen >= 4 ? 3 : maxLen - 1); // 2..4
      if (len > maxLen) continue;
      final x = rng.nextInt(horizontal ? w - len + 1 : w);
      final y = rng.nextInt(horizontal ? h : h - len + 1);
      final cells = [for (var k = 0; k < len; k++) horizontal ? y * w + x + k : (y + k) * w + x];
      final covered = cells.where((c) => cover[c] > 0).length;
      // Prefere cobrir em parte (cria dependências) sem empilhar demais.
      final stack = cells.map((c) => cover[c]).fold(0, (a, b) => a > b ? a : b);
      var score = wantOverlap ? (covered > 0 && covered < len ? 10 : 0) : (covered == 0 ? 10 : 0);
      score -= stack * 3;
      score += rng.nextInt(4);
      if (score > bestScore) {
        bestScore = score;
        best = cells;
      }
    }
    if (best == null) continue;
    for (final c in best) {
      cover[c]++;
    }
    planks.add(PinosPlank(cells: best, layer: n));
  }

  // 2. Pinos nas pontas; pranchas de 2 casas às vezes só com um.
  final pinCells = <(int cell, int plank)>[];
  for (var k = 0; k < planks.length; k++) {
    final c = planks[k].cells;
    pinCells.add((c.first, k));
    if (c.length > 2 || rng.nextInt(3) > 0) pinCells.add((c.last, k));
  }
  // Ajusta para múltiplo de 3: tira pinos extras ou põe no meio.
  while (pinCells.length % pinosMatch != 0) {
    final twoPin = <int>[];
    for (var k = 0; k < planks.length; k++) {
      if (pinCells.where((e) => e.$2 == k).length >= 2) twoPin.add(k);
    }
    if (pinCells.length % pinosMatch == 1 && twoPin.isNotEmpty) {
      final k = twoPin[rng.nextInt(twoPin.length)];
      pinCells.remove(pinCells.lastWhere((e) => e.$2 == k));
    } else {
      // Põe um pino numa casa ainda sem pino desta prancha.
      final options = <(int, int)>[];
      for (var k = 0; k < planks.length; k++) {
        for (final c in planks[k].cells) {
          if (!pinCells.contains((c, k))) options.add((c, k));
        }
      }
      if (options.isEmpty) break;
      pinCells.add(options[rng.nextInt(options.length)]);
    }
  }

  // 3. Ordem válida de retirada.
  final probe = PinosPuzzle(
    width: w,
    height: h,
    planks: planks,
    pins: [for (final e in pinCells) PinosPin(cell: e.$1, plank: e.$2, color: 0)],
    traySize: 1 << 20,
    colors: 1,
    solution: const [],
  );
  final g = PinosGame(probe);
  final order = <int>[];
  while (!g.isSolved) {
    final free = [
      for (var i = 0; i < probe.pins.length; i++)
        if (g.isFree(i)) i,
    ];
    final i = free[rng.nextInt(free.length)];
    g.remove(i);
    order.add(i);
  }

  // 4. Cores em trincas ao longo da ordem, com mistura controlada.
  final triples = order.length ~/ pinosMatch;
  final colorSeq = <int>[];
  for (var t = 0; t < triples; t++) {
    final c = t % spec.colors;
    colorSeq.addAll([c, c, c]);
  }
  // Embaralha a ordem das trincas para as cores não seguirem um padrão.
  final blocks = [for (var t = 0; t < triples; t++) colorSeq.sublist(t * 3, t * 3 + 3)];
  rng.shuffle(blocks);
  final seq = [for (final b in blocks) ...b];
  final swaps = (seq.length * spec.mixing * 2).round();
  for (var s = 0; s < swaps; s++) {
    final a = rng.nextInt(seq.length);
    final b = (a + 1 + rng.nextInt(3)).clamp(0, seq.length - 1);
    if (seq[a] == seq[b]) continue;
    final trial = List<int>.of(seq);
    trial[a] = seq[b];
    trial[b] = seq[a];
    if (_peakTray(trial) < spec.traySize) seq.setAll(0, trial);
  }

  final colors = List<int>.filled(probe.pins.length, 0);
  for (var k = 0; k < order.length; k++) {
    colors[order[k]] = seq[k];
  }
  return PinosPuzzle(
    width: w,
    height: h,
    planks: planks,
    pins: [
      for (var i = 0; i < probe.pins.length; i++)
        PinosPin(cell: probe.pins[i].cell, plank: probe.pins[i].plank, color: colors[i]),
    ],
    traySize: spec.traySize,
    colors: spec.colors,
    solution: order,
  );
}

/// Maior ocupação da bandeja ao retirar os pinos nesta sequência de cores.
int _peakTray(List<int> colors) {
  final count = <int, int>{};
  var size = 0, peak = 0;
  for (final c in colors) {
    final n = (count[c] ?? 0) + 1;
    size++;
    if (n == pinosMatch) {
      count[c] = 0;
      size -= pinosMatch;
    } else {
      count[c] = n;
    }
    if (size > peak) peak = size;
  }
  return peak;
}

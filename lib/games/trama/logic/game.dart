import 'puzzle.dart';

/// Estado de uma partida de Trama e as regras de cada toque.
///
/// Uma "jogada" é um traço: do dedo encostar ao dedo soltar. Traços que não
/// mudam nada não contam. Todo traço vai para o replay, então a partida
/// inteira pode ser reexecutada e conferida.
class TramaGame {
  TramaGame(this.puzzle)
      : _paths = List.generate(puzzle.colorCount, (_) => <int>[]),
        _owner = List<int>.filled(puzzle.cellCount, -1);

  final TramaPuzzle puzzle;

  /// Caminho de cada cor, sempre começando numa ponta da cor.
  final List<List<int>> _paths;

  /// Cor que ocupa cada célula, ou -1.
  final List<int> _owner;

  int _moves = 0;
  final List<List<List<int>>> _undo = [];
  final List<int> _replay = [];

  // Estado do traço em andamento.
  int? _strokeColor;
  List<List<int>>? _strokeStart;
  final List<int> _strokeCells = [];

  int get moves => _moves;
  List<int> get replay => List.unmodifiable(_replay);
  List<int> path(int color) => List.unmodifiable(_paths[color]);
  int owner(int cell) => _owner[cell];
  int? get activeColor => _strokeColor;
  bool get canUndo => _undo.isNotEmpty;

  bool isConnected(int color) {
    final p = _paths[color];
    if (p.length < 2) return false;
    final pair = puzzle.pairs[color];
    return (p.first == pair.a && p.last == pair.b) ||
        (p.first == pair.b && p.last == pair.a);
  }

  int get connectedCount {
    var n = 0;
    for (var c = 0; c < puzzle.colorCount; c++) {
      if (isConnected(c)) n++;
    }
    return n;
  }

  int get filledCells => _owner.where((o) => o >= 0).length;

  bool get isSolved =>
      connectedCount == puzzle.colorCount && filledCells == puzzle.cellCount;

  /// Começa um traço. Retorna `false` se a célula não pertence a nenhuma cor.
  bool beginStroke(int cell) {
    endStroke();
    final endpoint = puzzle.endpointColor(cell);
    final int color;
    if (endpoint >= 0) {
      color = endpoint;
    } else if (_owner[cell] >= 0) {
      color = _owner[cell];
    } else {
      return false;
    }
    _strokeStart = _snapshot();
    _strokeColor = color;
    _strokeCells
      ..clear()
      ..add(cell);
    final p = _paths[color];
    if (endpoint >= 0) {
      final continuing = p.isNotEmpty && p.last == cell && !isConnected(color);
      if (!continuing) {
        // Recomeça o caminho a partir desta ponta.
        _truncate(color, 0);
        p.add(cell);
        _owner[cell] = color;
      }
    } else {
      // Toque no meio do caminho: corta ali e continua dali.
      _truncate(color, p.indexOf(cell) + 1);
    }
    return true;
  }

  /// Arrasta até uma célula vizinha da cabeça do caminho.
  void dragTo(int cell) {
    final color = _strokeColor;
    if (color == null) return;
    final p = _paths[color];
    if (p.isEmpty) return;
    final head = p.last;
    if (cell == head) return;
    final idx = p.indexOf(cell);
    if (idx >= 0) {
      // Voltou por cima do próprio caminho: encolhe.
      _truncate(color, idx + 1);
      _restoreOthers(color);
      _strokeCells.add(cell);
      return;
    }
    if (!puzzle.adjacent(head, cell)) return;
    if (isConnected(color)) return; // caminho completo: só pode voltar
    final ep = puzzle.endpointColor(cell);
    if (ep >= 0 && ep != color) return; // ponta de outra cor bloqueia
    if (ep == color && cell == p.first) return;
    // Célula de outra cor: corta aquele caminho.
    final other = _owner[cell];
    if (other >= 0 && other != color) {
      final op = _paths[other];
      _truncate(other, op.indexOf(cell));
    }
    p.add(cell);
    _owner[cell] = color;
    _strokeCells.add(cell);
  }

  /// Termina o traço; conta a jogada se algo mudou.
  void endStroke() {
    final color = _strokeColor;
    final start = _strokeStart;
    if (color == null || start == null) return;
    _strokeColor = null;
    _strokeStart = null;
    // Só a ponta, sem caminho: não é um caminho.
    if (_paths[color].length == 1) _truncate(color, 0);
    if (!_sameAs(start)) {
      _moves++;
      _undo.add(start);
      _replay
        ..add(_strokeCells.length)
        ..addAll(_strokeCells);
    }
    _strokeCells.clear();
  }

  /// Desfaz o último traço. Desfazer também conta no replay (valor 0).
  void undo() {
    endStroke();
    if (_undo.isEmpty) return;
    _restore(_undo.removeLast());
    _replay.add(0);
  }

  /// Aplica um replay a uma partida nova. Usado para validar resultados.
  static TramaGame replayed(TramaPuzzle puzzle, List<int> replay) {
    final g = TramaGame(puzzle);
    var i = 0;
    while (i < replay.length) {
      final n = replay[i++];
      if (n == 0) {
        g.undo();
        continue;
      }
      if (n < 0 || i + n > replay.length) {
        throw const FormatException('replay inválido');
      }
      final cells = replay.sublist(i, i + n);
      i += n;
      if (cells.any((c) => c < 0 || c >= puzzle.cellCount)) {
        throw const FormatException('célula fora do tabuleiro');
      }
      if (!g.beginStroke(cells.first)) continue;
      for (final c in cells.skip(1)) {
        g.dragTo(c);
      }
      g.endStroke();
    }
    return g;
  }

  // ---- internos ----

  void _truncate(int color, int keep) {
    final p = _paths[color];
    if (keep < 0) keep = 0;
    for (var i = keep; i < p.length; i++) {
      _owner[p[i]] = -1;
    }
    if (keep < p.length) p.removeRange(keep, p.length);
  }

  /// Durante o traço, caminhos cortados voltam se o traço recuar.
  void _restoreOthers(int color) {
    final start = _strokeStart;
    if (start == null) return;
    for (var c = 0; c < puzzle.colorCount; c++) {
      if (c == color) continue;
      final original = start[c];
      if (original.length <= _paths[c].length) continue;
      // Recoloca as células originais até a primeira ocupada.
      final p = _paths[c];
      for (var i = p.length; i < original.length; i++) {
        final cell = original[i];
        if (_owner[cell] >= 0) break;
        p.add(cell);
        _owner[cell] = c;
      }
    }
  }

  List<List<int>> _snapshot() => [for (final p in _paths) List<int>.of(p)];

  bool _sameAs(List<List<int>> snap) {
    for (var c = 0; c < _paths.length; c++) {
      final a = _paths[c], b = snap[c];
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
    }
    return true;
  }

  void _restore(List<List<int>> snap) {
    for (var c = 0; c < _paths.length; c++) {
      _truncate(c, 0);
      for (final cell in snap[c]) {
        _paths[c].add(cell);
        _owner[cell] = c;
      }
    }
  }
}

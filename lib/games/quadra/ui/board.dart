import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/quadra.dart';

const quadraColor = Color(0xFF7B3FA0);

class QuadraController extends ChangeNotifier {
  QuadraController(this.game, {this.feedback = GameFeedback.none});

  /// Redesenha depois de um item ou reviver.
  void refresh() => notifyListeners();

  final QuadraGame game;
  final GameFeedback feedback;
  int? selected;
  bool notesMode = false;

  /// Último erro, para piscar em vermelho.
  ({int cell, int value})? wrong;
  int wrongSerial = 0;
  int doneSerial = 0;

  void select(int cell) {
    selected = cell;
    notifyListeners();
  }

  void toggleNotes() {
    notesMode = !notesMode;
    notifyListeners();
  }

  /// Casas cujas anotações não incluem a resposta certa (marcadas por uma
  /// dica). Somem na próxima jogada.
  Set<int> wrongNotes = const {};

  void showWrongNotes(Set<int> cells) {
    wrongNotes = cells;
    notifyListeners();
  }

  void press(int v) {
    wrongNotes = const {};
    final c = selected;
    if (c == null || game.isOver) return;
    if (notesMode) {
      game.toggleNote(c, v);
      notifyListeners();
      return;
    }
    switch (game.enter(c, v)) {
      case QuadraEntry.placed:
        if (game.lastCompleted.isNotEmpty) {
          doneSerial++;
          feedback(Sfx.link);
        } else {
          feedback(Sfx.tap);
        }
      case QuadraEntry.wrong:
        wrong = (cell: c, value: v);
        wrongSerial++;
        feedback(Sfx.error);
      case QuadraEntry.ignored:
        return;
    }
    notifyListeners();
  }

  void erase() {
    final c = selected;
    if (c == null) return;
    game.clearNotes(c);
    notifyListeners();
  }
}

class QuadraBoard extends StatefulWidget {
  const QuadraBoard({super.key, required this.controller, this.enabled = true, this.hint = false});

  final QuadraController controller;
  final bool enabled;

  /// Mostra a mãozinha numa casa fácil (primeira partida). Com uma casa
  /// vazia escolhida, a mãozinha vai para o teclado ([QuadraControls]).
  final bool hint;

  @override
  State<QuadraBoard> createState() => _QuadraBoardState();
}

class _QuadraBoardState extends State<QuadraBoard> with TickerProviderStateMixin {
  late final AnimationController _wrong = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );
  late final AnimationController _done = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    value: 1,
  );
  int _w = 0, _d = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _wrong.dispose();
    _done.dispose();
    super.dispose();
  }

  void _changed() {
    final c = widget.controller;
    if (c.wrongSerial != _w) {
      _w = c.wrongSerial;
      _wrong.forward(from: 0);
    }
    if (c.doneSerial != _d) {
      _d = c.doneSerial;
      _done.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = widget.controller.game.n;
    final board = AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) {
          final s = box.maxWidth / n;
          final c = widget.controller;
          final sel = c.selected;
          final target = !widget.hint || (sel != null && c.game.value(sel) == 0)
              ? null
              : c.game.easiestCell();
          return HintHand.over(
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: widget.enabled
                  ? (d) {
                      final x = (d.localPosition.dx / s).floor().clamp(0, n - 1);
                      final y = (d.localPosition.dy / s).floor().clamp(0, n - 1);
                      widget.controller.select(y * n + x);
                    }
                  : null,
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size.square(box.maxWidth),
                  painter: _QuadraPainter(widget.controller, _wrong, _done, scheme: scheme),
                ),
              ),
            ),
            target == null ? null : [Offset((target % n + 0.5) * s, (target ~/ n + 0.5) * s)],
            size: max(40, min(64, s * 1.2)),
          );
        },
      ),
    );
    if (n < 12) return board;
    // Tabuleiros massivos: pinça para aproximar.
    return InteractiveViewer(
      maxScale: n >= 20 ? 4 : 3,
      child: Center(child: board),
    );
  }
}

class _QuadraPainter extends CustomPainter {
  _QuadraPainter(this.c, this.wrong, this.done, {required this.scheme})
    : super(repaint: Listenable.merge([c, wrong, done]));

  final QuadraController c;
  final Animation<double> wrong;
  final Animation<double> done;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final p = g.puzzle;
    final n = g.n;
    final s = size.width / n;
    final sel = c.selected;
    final selVal = sel == null ? 0 : g.value(sel);
    int box(int cell) => (cell ~/ n) ~/ p.boxRows * 100 + (cell % n) ~/ p.boxCols;

    canvas.drawRect(Offset.zero & size, Paint()..color = scheme.surfaceContainerLowest);
    final related = Paint()..color = scheme.primary.withValues(alpha: 0.07);
    final same = Paint()..color = scheme.primary.withValues(alpha: 0.2);
    final selPaint = Paint()..color = scheme.primary.withValues(alpha: 0.32);
    for (var i = 0; i < n * n; i++) {
      final r = Rect.fromLTWH((i % n) * s, (i ~/ n) * s, s, s);
      if (i == sel) {
        canvas.drawRect(r, selPaint);
      } else if (selVal != 0 && g.value(i) == selVal) {
        canvas.drawRect(r, same);
      } else if (sel != null && (i % n == sel % n || i ~/ n == sel ~/ n || box(i) == box(sel))) {
        canvas.drawRect(r, related);
      }
    }

    // Unidades recém-completadas brilham.
    if (done.value < 1) {
      final paint = Paint()..color = scheme.tertiary.withValues(alpha: 0.35 * (1 - done.value));
      for (final unit in g.lastCompleted) {
        for (final cell in unit) {
          canvas.drawRect(Rect.fromLTWH((cell % n) * s, (cell ~/ n) * s, s, s), paint);
        }
      }
    }

    // Grade: finas entre casas, grossas entre blocos.
    final thin = Paint()
      ..color = scheme.outlineVariant
      ..strokeWidth = max(0.5, s * 0.02);
    final thick = Paint()
      ..color = scheme.onSurfaceVariant
      ..strokeWidth = max(1.5, s * 0.06);
    for (var k = 0; k <= n; k++) {
      final isBoxRow = k % p.boxRows == 0;
      final isBoxCol = k % p.boxCols == 0;
      canvas.drawLine(Offset(0, k * s), Offset(size.width, k * s), isBoxRow ? thick : thin);
      canvas.drawLine(Offset(k * s, 0), Offset(k * s, size.height), isBoxCol ? thick : thin);
    }

    final given = TextStyle(
      color: scheme.onSurface,
      fontSize: s * (n >= 12 ? 0.5 : 0.58),
      fontWeight: FontWeight.w600,
    );
    final mine = given.copyWith(color: scheme.primary, fontWeight: FontWeight.w500);
    for (var i = 0; i < n * n; i++) {
      final v = g.value(i);
      final o = Offset((i % n) * s, (i ~/ n) * s);
      if (v != 0) {
        _text(canvas, quadraSymbol(v), o + Offset(s / 2, s / 2), g.isGiven(i) ? given : mine);
      } else if (g.notes[i] != 0) {
        if (c.wrongNotes.contains(i)) {
          canvas.drawRect(
            (o & Size(s, s)).deflate(s * 0.04),
            Paint()
              ..color = scheme.error
              ..style = PaintingStyle.stroke
              ..strokeWidth = max(1.5, s * 0.06),
          );
          canvas.drawRect(o & Size(s, s), Paint()..color = scheme.error.withValues(alpha: 0.12));
        }
        // Anotações em miniatura, no formato do bloco.
        final cols = p.boxCols, rows = p.boxRows;
        final note = TextStyle(color: scheme.onSurfaceVariant, fontSize: s / max(cols, rows) * 0.8);
        for (var k = 1; k <= n; k++) {
          if (g.notes[i] & (1 << (k - 1)) == 0) continue;
          final cx = (k - 1) % cols, cy = (k - 1) ~/ cols;
          _text(
            canvas,
            quadraSymbol(k),
            o + Offset((cx + 0.5) * s / cols, (cy + 0.5) * s / rows),
            note,
          );
        }
      }
    }

    final w = c.wrong;
    if (w != null && wrong.value < 1) {
      final a = 1 - wrong.value;
      final o = Offset((w.cell % n) * s, (w.cell ~/ n) * s);
      canvas.drawRect(o & Size(s, s), Paint()..color = scheme.error.withValues(alpha: 0.25 * a));
      _text(
        canvas,
        quadraSymbol(w.value),
        o + Offset(s / 2, s / 2),
        given.copyWith(color: scheme.error.withValues(alpha: a)),
      );
    }
  }

  void _text(Canvas canvas, String t, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_QuadraPainter old) => old.c != c || old.scheme != scheme;
}

/// Teclado de símbolos e o botão de anotações.
class QuadraControls extends StatelessWidget {
  const QuadraControls({
    super.key,
    required this.controller,
    required this.enabled,
    required this.notesLabel,
    required this.eraseLabel,
    this.hint = false,
  });

  final QuadraController controller;
  final bool enabled;

  /// Mostra a mãozinha na tecla certa da casa escolhida (primeira partida).
  final bool hint;
  final String notesLabel;
  final String eraseLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final g = controller.game;
        final n = g.n;
        final sel = controller.selected;
        final hintKey = hint && !controller.notesMode && sel != null && g.value(sel) == 0
            ? g.puzzle.solution[sel]
            : null;
        final perRow = n <= 9 ? n : (n / (n / 9).ceil()).ceil();
        final rows = <List<int>>[
          for (var start = 1; start <= n; start += perRow)
            [for (var v = start; v < start + perRow && v <= n; v++) v],
        ];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilterChip(
                    avatar: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(notesLabel),
                    selected: controller.notesMode,
                    onSelected: enabled ? (_) => controller.toggleNotes() : null,
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.backspace_outlined, size: 18),
                    label: Text(eraseLabel),
                    onPressed: enabled ? controller.erase : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final row in rows)
                Row(
                  children: [
                    for (var i = 0; i < perRow; i++)
                      Expanded(
                        child: i >= row.length
                            ? const SizedBox()
                            : Padding(
                                padding: const EdgeInsets.all(2),
                                child: _Key(
                                  hint: row[i] == hintKey,
                                  label: quadraSymbol(row[i]),
                                  done: g.countOf(row[i]) >= n,
                                  notes: controller.notesMode,
                                  color: scheme.primary,
                                  onTap: enabled ? () => controller.press(row[i]) : null,
                                ),
                              ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.done,
    required this.notes,
    required this.color,
    this.onTap,
    this.hint = false,
  });

  final bool hint;
  final String label;
  final bool done;
  final bool notes;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final key = Material(
      color: color.withValues(alpha: done ? 0.03 : 0.1),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: done ? null : onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: (notes ? t.titleSmall : t.titleLarge)?.copyWith(
                color: color.withValues(alpha: done ? 0.25 : 1),
                fontStyle: notes ? FontStyle.italic : null,
              ),
            ),
          ),
        ),
      ),
    );
    if (!hint) return key;
    return LayoutBuilder(
      builder: (context, box) => HintHand.over(key, [Offset(box.maxWidth / 2, 22)], size: 44),
    );
  }
}

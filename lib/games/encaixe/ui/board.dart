import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../logic/encaixe.dart';

const encaixeColor = Color(0xFF0072B2);

const encaixePalette = [
  Color(0xFF0072B2),
  Color(0xFFE69F00),
  Color(0xFF009E73),
  Color(0xFFCC79A7),
  Color(0xFF56B4E9),
  Color(0xFFD55E00),
  Color(0xFF7B3FA0),
  Color(0xFFB8A600),
];

class EncaixeController extends ChangeNotifier {
  EncaixeController(this.game, {this.feedback = GameFeedback.none});

  /// Redesenha depois de um item ou reviver.
  void refresh() => notifyListeners();

  final EncaixeGame game;
  final GameFeedback feedback;
  int clearSerial = 0;

  bool place(int slot, int x, int y) {
    if (!game.place(slot, x, y)) return false;
    if (game.lastRows.isNotEmpty || game.lastCols.isNotEmpty) {
      clearSerial++;
      feedback(Sfx.link);
    } else {
      feedback(Sfx.tap);
    }
    notifyListeners();
    return true;
  }

  void rotate(int slot) {
    if (game.rotate(slot)) {
      feedback(Sfx.tap);
    } else {
      feedback(Sfx.error);
    }
    notifyListeners();
  }
}

class _Drag {
  _Drag(this.slot, this.finger);
  final int slot;
  Offset finger;
}

class EncaixeBoard extends StatefulWidget {
  const EncaixeBoard({super.key, required this.controller, this.enabled = true, this.hint = false});

  final EncaixeController controller;
  final bool enabled;

  /// Mostra a mãozinha arrastando uma peça para um lugar onde ela cabe
  /// (primeira partida).
  final bool hint;

  /// Primeira peça da mão e o primeiro lugar onde ela cabe.
  static ({int slot, int x, int y})? hintMove(EncaixeGame g) {
    for (var k = 0; k < g.hand.length; k++) {
      final p = g.hand[k];
      if (p == null) continue;
      for (var y = g.size - p.height; y >= 0; y--) {
        for (var x = 0; x + p.width <= g.size; x++) {
          if (g.fits(p, x, y)) return (slot: k, x: x, y: y);
        }
      }
    }
    return null;
  }

  @override
  State<EncaixeBoard> createState() => _EncaixeBoardState();
}

class _EncaixeBoardState extends State<EncaixeBoard> with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );
  final _drag = ValueNotifier<_Drag?>(null);
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _flash.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _changed() {
    if (widget.controller.clearSerial != _seen) {
      _seen = widget.controller.clearSerial;
      _flash.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final bw = min(box.maxWidth, box.maxHeight / 1.3);
        final geo = _Geo(widget.controller.game, bw);
        int? slotAt(Offset p) {
          if (p.dy < geo.trayTop) return null;
          final i = (p.dx / (bw / 3)).floor();
          if (i < 0 || i > 2 || widget.controller.game.hand[i] == null) return null;
          return i;
        }

        List<Offset>? hintPath;
        final move = widget.hint ? EncaixeBoard.hintMove(widget.controller.game) : null;
        if (move != null) {
          final p = widget.controller.game.hand[move.slot]!;
          final c = geo.cell;
          final from = Offset(move.slot * bw / 3 + bw / 6, geo.trayTop + geo.trayHeight / 2);
          final to =
              Offset(move.x * c, move.y * c) +
              Offset(p.width * c / 2, p.height * c + max(c * 1.2, 36));
          hintPath = [from, to];
        }
        return HintHand.over(
          SizedBox(
            width: bw,
            height: geo.height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: widget.enabled
                  ? (d) {
                      final s = slotAt(d.localPosition);
                      if (s != null) widget.controller.rotate(s);
                    }
                  : null,
              onPanStart: widget.enabled
                  ? (d) {
                      final s = slotAt(d.localPosition);
                      if (s != null) _drag.value = _Drag(s, d.localPosition);
                    }
                  : null,
              onPanUpdate: (d) {
                final dr = _drag.value;
                if (dr == null) return;
                dr.finger = d.localPosition;
                _drag.value = _Drag(dr.slot, d.localPosition);
              },
              onPanEnd: (_) {
                final dr = _drag.value;
                _drag.value = null;
                if (dr == null) return;
                final p = widget.controller.game.hand[dr.slot];
                if (p == null) return;
                final a = geo.anchor(p, dr.finger);
                if (!widget.controller.place(dr.slot, a.x, a.y)) {
                  widget.controller.feedback(Sfx.error);
                }
              },
              onPanCancel: () => _drag.value = null,
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(bw, geo.height),
                  painter: _EncaixePainter(
                    widget.controller,
                    _drag,
                    _flash,
                    geo,
                    empty: scheme.surfaceContainerHigh,
                    background: scheme.surfaceContainerLow,
                    invalid: scheme.error,
                    flash: scheme.surface,
                    text: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
          hintPath,
          drag: true,
        );
      },
    );
  }
}

/// Medidas do tabuleiro e da mão de peças.
class _Geo {
  _Geo(this.game, this.width);
  final EncaixeGame game;
  final double width;

  double get cell => width / game.size;
  double get trayTop => width + 10;
  double get trayHeight => width * 0.28;
  double get height => trayTop + trayHeight;

  /// Canto da peça arrastada: ela fica acima do dedo, para ser vista.
  Offset pieceOrigin(EncaixePiece p, Offset finger) {
    final c = cell;
    return finger - Offset(p.width * c / 2, p.height * c + max(c * 1.2, 36));
  }

  Cell2 anchor(EncaixePiece p, Offset finger) {
    final o = pieceOrigin(p, finger);
    return (x: (o.dx / cell).round(), y: (o.dy / cell).round());
  }

  double trayCell(EncaixePiece p) {
    final slot = width / 3;
    return min(min(slot * 0.8 / max(p.width, 3), trayHeight * 0.8 / max(p.height, 3)), cell);
  }
}

class _EncaixePainter extends CustomPainter {
  _EncaixePainter(
    this.c,
    this.drag,
    this.flashAnim,
    this.geo, {
    required this.empty,
    required this.background,
    required this.invalid,
    required this.flash,
    required this.text,
  }) : super(repaint: Listenable.merge([c, drag, flashAnim]));

  final EncaixeController c;
  final ValueNotifier<_Drag?> drag;
  final Animation<double> flashAnim;
  final _Geo geo;
  final Color empty, background, invalid, flash, text;

  void _cell(Canvas canvas, Offset o, double s, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx + s * 0.05, o.dy + s * 0.05, s * 0.9, s * 0.9),
        Radius.circular(s * 0.18),
      ),
      Paint()..color = color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final g = c.game;
    final n = g.size;
    final s = geo.cell;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, geo.width, geo.width), Radius.circular(s * 0.3)),
      Paint()..color = background,
    );
    // Divisões discretas a cada 4 casas ajudam a mirar em tabuleiros grandes.
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final v = g.at(x, y);
        final band = n >= 12 && ((x ~/ 4) + (y ~/ 4)).isOdd;
        _cell(
          canvas,
          Offset(x * s, y * s),
          s,
          v >= 0
              ? encaixePalette[v % encaixePalette.length]
              : band
              ? Color.lerp(empty, background, 0.5)!
              : empty,
        );
      }
    }

    // Linhas limpas: um brilho que some.
    if (flashAnim.value < 1) {
      final a = (1 - flashAnim.value) * 0.85;
      final p = Paint()..color = flash.withValues(alpha: a);
      for (final r in g.lastRows) {
        canvas.drawRect(Rect.fromLTWH(0, r * s, geo.width, s), p);
      }
      for (final col in g.lastCols) {
        canvas.drawRect(Rect.fromLTWH(col * s, 0, s, geo.width), p);
      }
      final tp = TextPainter(
        text: TextSpan(
          text: '+${g.lastGain}',
          style: TextStyle(
            color: text.withValues(alpha: 1 - flashAnim.value),
            fontSize: max(22, geo.width * 0.08),
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          geo.width / 2 - tp.width / 2,
          geo.width / 2 - tp.height / 2 - flashAnim.value * s * 2,
        ),
      );
    }

    final dr = drag.value;
    // Prévia de onde a peça vai cair.
    if (dr != null) {
      final p = g.hand[dr.slot];
      if (p != null) {
        final a = geo.anchor(p, dr.finger);
        final ok = g.fits(p, a.x, a.y);
        final col = encaixePalette[p.shape % encaixePalette.length];
        if (ok) {
          for (final cc in p.cells) {
            _cell(
              canvas,
              Offset((a.x + cc.x) * s, (a.y + cc.y) * s),
              s,
              col.withValues(alpha: 0.35),
            );
          }
        }
      }
    }

    // Mão de peças.
    for (var i = 0; i < 3; i++) {
      final p = g.hand[i];
      if (p == null || dr?.slot == i) continue;
      final ts = geo.trayCell(p);
      final center = Offset(geo.width / 6 * (2 * i + 1), geo.trayTop + geo.trayHeight / 2);
      final o = center - Offset(p.width * ts / 2, p.height * ts / 2);
      final fits = g.fitsAnywhere(p);
      final col = encaixePalette[p.shape % encaixePalette.length].withValues(alpha: fits ? 1 : 0.3);
      for (final cc in p.cells) {
        _cell(canvas, o + Offset(cc.x * ts, cc.y * ts), ts, col);
      }
    }

    // Peça sendo arrastada, no tamanho do tabuleiro.
    if (dr != null) {
      final p = g.hand[dr.slot];
      if (p != null) {
        final o = geo.pieceOrigin(p, dr.finger);
        final a = geo.anchor(p, dr.finger);
        final ok = g.fits(p, a.x, a.y);
        final col = encaixePalette[p.shape % encaixePalette.length];
        for (final cc in p.cells) {
          _cell(
            canvas,
            o + Offset(cc.x * s, cc.y * s),
            s,
            ok ? col : Color.lerp(col, invalid, 0.4)!,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_EncaixePainter old) =>
      old.c != c || old.geo.width != geo.width || old.empty != empty;
}

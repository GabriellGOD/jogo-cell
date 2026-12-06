import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/play/feedback.dart';
import '../../../core/play/hint_hand.dart';
import '../../../core/play/item_aim.dart';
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

  /// Redesenha depois de um item ou reviver ([animate]: anima o que sumiu).
  void refresh({bool animate = false}) {
    if (animate) clearSerial++;
    notifyListeners();
  }

  /// Muda a cada peça colocada (para o "encaixe" animado).
  int placeSerial = 0;

  final EncaixeGame game;
  final GameFeedback feedback;
  int clearSerial = 0;

  bool place(int slot, int x, int y) {
    if (!game.place(slot, x, y)) return false;
    placeSerial++;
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
  const EncaixeBoard({
    super.key,
    required this.controller,
    this.enabled = true,
    this.hint = false,
    this.aim,
  });

  final EncaixeController controller;
  final bool enabled;

  /// Mira de item: toques no tabuleiro escolhem a casa.
  final ItemAim? aim;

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

class _EncaixeBoardState extends State<EncaixeBoard> with TickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    value: 1,
  );
  final _drag = ValueNotifier<_Drag?>(null);
  int _seen = 0;
  int _seenPlace = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _flash.dispose();
    _snap.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _changed() {
    if (widget.controller.clearSerial != _seen) {
      _seen = widget.controller.clearSerial;
      _flash.forward(from: 0);
    }
    if (widget.controller.placeSerial != _seenPlace) {
      _seenPlace = widget.controller.placeSerial;
      _snap.forward(from: 0);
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
              onTapUp: widget.aim != null
                  ? (d) {
                      final n = widget.controller.game.size;
                      final x = (d.localPosition.dx / geo.cell).floor();
                      final y = (d.localPosition.dy / geo.cell).floor();
                      if (x >= 0 && y >= 0 && x < n && y < n) widget.aim!.pick(y * n + x);
                    }
                  : widget.enabled
                  ? (d) {
                      final s = slotAt(d.localPosition);
                      if (s != null) widget.controller.rotate(s);
                    }
                  : null,
              onPanStart: widget.enabled && widget.aim == null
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
                    _snap,
                    geo,
                    aim: widget.aim,
                    aimColor: aimColor(scheme),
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
    this.snapAnim,
    this.geo, {
    required this.empty,
    required this.background,
    required this.invalid,
    required this.flash,
    required this.text,
    required this.aimColor,
    this.aim,
  }) : super(repaint: Listenable.merge([c, drag, flashAnim, snapAnim, ?aim]));

  final EncaixeController c;
  final ValueNotifier<_Drag?> drag;
  final Animation<double> flashAnim;
  final Animation<double> snapAnim;
  final ItemAim? aim;
  final Color aimColor;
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
    final placed = snapAnim.value < 1 ? g.lastPlaced.toSet() : const <int>{};
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final v = g.at(x, y);
        final band = n >= 12 && ((x ~/ 4) + (y ~/ 4)).isOdd;
        final base = band ? Color.lerp(empty, background, 0.5)! : empty;
        if (v >= 0 && placed.contains(y * n + x)) {
          // A peça "assenta": começa um pouco maior e encaixa.
          _cell(canvas, Offset(x * s, y * s), s, base);
          final k = 1 + 0.12 * (1 - Curves.easeOut.transform(snapAnim.value));
          final o = Offset(x * s, y * s) - Offset(s * (k - 1) / 2, s * (k - 1) / 2);
          _cell(canvas, o, s * k, encaixePalette[v % encaixePalette.length]);
          continue;
        }
        _cell(
          canvas,
          Offset(x * s, y * s),
          s,
          v >= 0 ? encaixePalette[v % encaixePalette.length] : base,
        );
      }
    }

    // Casas limpas: os blocos encolhem e somem em onda, a partir do centro
    // da linha (antes era um brilho branco por cima das casas já vazias).
    if (flashAnim.value < 1) {
      for (final e in g.lastCleared.entries) {
        final x = e.key % n, y = e.key ~/ n;
        final mid = (n - 1) / 2;
        final delay = (max((x - mid).abs(), (y - mid).abs()) / n) * 0.35;
        final t = ((flashAnim.value - delay) / 0.55).clamp(0.0, 1.0);
        final k = 1 - Curves.easeInBack.transform(t).clamp(0.0, 1.0);
        if (k <= 0) continue;
        final o = Offset(x * s, y * s) + Offset(s * (1 - k) / 2, s * (1 - k) / 2);
        final col = encaixePalette[e.value % encaixePalette.length];
        _cell(canvas, o, s * k, Color.lerp(col, flash, t * 0.6)!);
      }
    }
    if (flashAnim.value < 1 && g.lastGain > 0 && g.lastCleared.isNotEmpty) {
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

    _paintAim(canvas, s);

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

  void _paintAim(Canvas canvas, double s) {
    final a = aim;
    if (a == null) return;
    final n = c.game.size;
    for (final cell in a.reach) {
      _cell(canvas, Offset((cell % n) * s, (cell ~/ n) * s), s, aimColor.withValues(alpha: 0.18));
    }
    for (final cell in a.area) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH((cell % n) * s + s * 0.08, (cell ~/ n) * s + s * 0.08, s * 0.84, s * 0.84),
          Radius.circular(s * 0.16),
        ),
        Paint()
          ..color = aimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(2, s * 0.08),
      );
    }
  }

  @override
  bool shouldRepaint(_EncaixePainter old) =>
      old.aim != aim || old.c != c || old.geo.width != geo.width || old.empty != empty;
}

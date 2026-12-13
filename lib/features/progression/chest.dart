import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/services.dart';
import 'progression_texts.dart';

enum ChestState { locked, ready, opened }

/// Baú desenhado em código: cinza e com cadeado enquanto falta presença,
/// dourado e balançando quando pronto, aberto depois.
class ChestIcon extends StatefulWidget {
  const ChestIcon({super.key, required this.state, this.size = 48, this.big = false});

  final ChestState state;
  final double size;

  /// Baú do mês (mais enfeitado).
  final bool big;

  @override
  State<ChestIcon> createState() => _ChestIconState();
}

class _ChestIconState extends State<ChestIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _wobble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ChestIcon old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final animate = widget.state == ChestState.ready && !_reduceMotion;
    if (animate && !_wobble.isAnimating) _wobble.repeat();
    if (!animate && _wobble.isAnimating) _wobble.stop();
  }

  bool get _reduceMotion =>
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  @override
  void dispose() {
    _wobble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _wobble,
      builder: (context, _) {
        // Balança no começo de cada ciclo e descansa no resto.
        final t = _wobble.value;
        final angle = t < 0.3 ? sin(t / 0.3 * pi * 4) * 0.08 * (1 - t / 0.3) : 0.0;
        return Transform.rotate(
          angle: angle,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: ChestPainter(
              open: widget.state == ChestState.opened ? 1 : 0,
              locked: widget.state == ChestState.locked,
              big: widget.big,
            ),
          ),
        );
      },
    );
  }
}

class ChestPainter extends CustomPainter {
  ChestPainter({required this.open, this.locked = false, this.big = false, this.glow = 0});

  /// 0 fechado … 1 tampa aberta.
  final double open;
  final bool locked;
  final bool big;
  final double glow;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final wood = locked ? const Color(0xFFA7ABB1) : const Color(0xFFB9763E);
    final band = locked
        ? const Color(0xFF8A8F96)
        : (big ? const Color(0xFF8E5BD8) : const Color(0xFFE2B33C));
    final dark = Color.lerp(wood, Colors.black, 0.3)!;
    if (glow > 0) {
      canvas.drawCircle(
        Offset(w / 2, h * 0.45),
        w * 0.55 * glow,
        Paint()
          ..color = const Color(0xFFFFE08A).withValues(alpha: 0.6 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    final body = RRect.fromLTRBR(w * 0.1, h * 0.45, w * 0.9, h * 0.92, Radius.circular(w * 0.06));
    canvas.drawRRect(body, Paint()..color = wood);
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..color = dark,
    );
    canvas.drawRect(Rect.fromLTRB(w * 0.1, h * 0.55, w * 0.9, h * 0.62), Paint()..color = band);
    // Tampa: gira em torno da dobradiça de trás.
    canvas.save();
    canvas.translate(w * 0.5, h * 0.45);
    canvas.transform((Matrix4.identity()..scaleByDouble(1, 1 - 1.6 * open, 1, 1)).storage);
    final lid = RRect.fromLTRBAndCorners(
      -w * 0.42,
      -h * 0.22,
      w * 0.42,
      0,
      topLeft: Radius.circular(w * 0.2),
      topRight: Radius.circular(w * 0.2),
    );
    canvas.drawRRect(lid, Paint()..color = Color.lerp(wood, Colors.white, 0.08)!);
    canvas.drawRRect(
      lid,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..color = dark,
    );
    canvas.drawRect(Rect.fromLTRB(-w * 0.06, -h * 0.22, w * 0.06, 0), Paint()..color = band);
    canvas.restore();
    // Fecho ou cadeado.
    final c = Offset(w * 0.5, h * 0.6);
    if (locked) {
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(0, -h * 0.05), width: w * 0.14, height: h * 0.16),
        pi,
        pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.03
          ..color = const Color(0xFF5E636A),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c.translate(0, h * 0.03), width: w * 0.18, height: h * 0.13),
          Radius.circular(w * 0.02),
        ),
        Paint()..color = const Color(0xFF5E636A),
      );
    } else if (open < 0.5) {
      canvas.drawCircle(c, w * 0.06, Paint()..color = band);
      canvas.drawCircle(c, w * 0.025, Paint()..color = dark);
    }
  }

  @override
  bool shouldRepaint(ChestPainter old) =>
      old.open != open || old.locked != locked || old.glow != glow || old.big != big;
}

/// Abre o baú com animação (balança, tampa sobe, brilho) e mostra o prêmio.
Future<void> showChestOpening(BuildContext context, ClaimResult result, {bool big = false}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _ChestDialog(result: result, big: big),
    );

class _ChestDialog extends StatefulWidget {
  const _ChestDialog({required this.result, required this.big});
  final ClaimResult result;
  final bool big;

  @override
  State<_ChestDialog> createState() => _ChestDialogState();
}

class _ChestDialogState extends State<_ChestDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final lines = [
      ...prizeLines(context, widget.result.prize ?? const Prize()),
      ...gainLines(context, widget.result.gain),
    ];
    return AlertDialog(
      content: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final shake = t < 0.45 ? sin(t / 0.45 * pi * 6) * 0.1 * (1 - t / 0.45) : 0.0;
          final open = ((t - 0.45) / 0.2).clamp(0.0, 1.0);
          final reveal = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: shake,
                child: CustomPaint(
                  size: const Size(120, 120),
                  painter: ChestPainter(
                    open: Curves.easeOutBack.transform(open).clamp(0.0, 1.0),
                    big: widget.big,
                    glow: reveal,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Opacity(
                opacity: reveal,
                child: Column(
                  children: [
                    Text(l.prizeTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    for (final s in lines)
                      Text(s, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

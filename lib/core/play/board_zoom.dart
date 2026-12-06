import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';

/// Pinça para dar zoom no tabuleiro: dois dedos aproximam e arrastam a
/// vista; um dedo continua jogando normalmente. Lê os toques direto (sem
/// disputar gestos com o tabuleiro). Com zoom, aparece um botão para
/// voltar ao tamanho normal.
class BoardZoom extends StatefulWidget {
  const BoardZoom({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<BoardZoom> createState() => _BoardZoomState();
}

class _BoardZoomState extends State<BoardZoom> {
  static const _maxScale = 5.0;
  final _points = <int, Offset>{};
  double _scale = 1;
  Offset _offset = Offset.zero;
  Size _size = Size.zero;

  // Início da pinça atual.
  double? _startDist;
  double _startScale = 1;
  Offset _startOffset = Offset.zero;
  Offset _startFocal = Offset.zero;

  void _begin() {
    if (_points.length < 2) {
      _startDist = null;
      return;
    }
    final p = _points.values.take(2).toList();
    _startDist = max(1, (p[0] - p[1]).distance);
    _startFocal = (p[0] + p[1]) / 2;
    _startScale = _scale;
    _startOffset = _offset;
  }

  void _move() {
    final d0 = _startDist;
    if (d0 == null || _points.length < 2) return;
    final p = _points.values.take(2).toList();
    final focal = (p[0] + p[1]) / 2;
    final scale = (_startScale * (p[0] - p[1]).distance / d0).clamp(1.0, _maxScale);
    // O ponto do tabuleiro sob os dedos no começo fica sob os dedos.
    final content = (_startFocal - _startOffset) / _startScale;
    var off = focal - content * scale;
    off = Offset(
      off.dx.clamp(_size.width * (1 - scale), 0.0),
      off.dy.clamp(_size.height * (1 - scale), 0.0),
    );
    setState(() {
      _scale = scale;
      _offset = off;
    });
  }

  void _reset() => setState(() {
    _scale = 1;
    _offset = Offset.zero;
    _begin();
  });

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return LayoutBuilder(
      builder: (context, box) {
        _size = box.biggest;
        return Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (e) {
                  _points[e.pointer] = e.localPosition;
                  _begin();
                },
                onPointerMove: (e) {
                  if (!_points.containsKey(e.pointer)) return;
                  _points[e.pointer] = e.localPosition;
                  _move();
                },
                onPointerUp: (e) {
                  _points.remove(e.pointer);
                  _begin();
                },
                onPointerCancel: (e) {
                  _points.remove(e.pointer);
                  _begin();
                },
                child: ClipRect(
                  child: Transform(
                    transform: Matrix4.identity()
                      ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
                      ..scaleByDouble(_scale, _scale, 1, 1),
                    child: Center(child: widget.child),
                  ),
                ),
              ),
            ),
            if (_scale > 1.02)
              Positioned(
                right: 0,
                top: 0,
                child: IconButton.filledTonal(
                  tooltip: context.l10n.zoomReset,
                  icon: const Icon(Icons.zoom_out_map_rounded),
                  onPressed: _reset,
                ),
              ),
          ],
        );
      },
    );
  }
}

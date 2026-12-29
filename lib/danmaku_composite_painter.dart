import 'package:canvas_danmaku/scroll_danmaku_painter.dart';
import 'package:canvas_danmaku/special_danmaku_painter.dart';
import 'package:canvas_danmaku/static_danmaku_painter.dart';
import 'package:flutter/rendering.dart' show Canvas, CustomPainter, Offset, Size;

/// Paints scroll, static and special danmaku in one layer and clips them to
/// the allocated top region.
final class DanmakuCompositePainter extends CustomPainter {
  const DanmakuCompositePainter({
    required this.fullSize,
    required this.scrollPainter,
    required this.staticPainter,
    required this.specialPainter,
    required this.hasContent,
  });

  final Size fullSize;
  final ScrollDanmakuPainter scrollPainter;
  final StaticDanmakuPainter staticPainter;
  final SpecialDanmakuPainter specialPainter;
  final bool hasContent;

  @override
  void paint(Canvas canvas, Size size) {
    if (!hasContent) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    scrollPainter.paint(canvas, fullSize);
    staticPainter.paint(canvas, fullSize);
    specialPainter.paint(canvas, fullSize);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DanmakuCompositePainter oldDelegate) => true;
}

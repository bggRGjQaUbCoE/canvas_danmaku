// ignore_for_file: unused_element_parameter

part of 'danmaku_screen.dart';

typedef _LayoutCallback = void Function(Size size);

class _CustomPaint extends CustomPaint {
  const _CustomPaint({
    super.key,
    super.painter,
    super.foregroundPainter,
    super.size,
    super.isComplex,
    super.willChange,
    super.child,
    required this.layoutCallback,
    required this.fullHeight,
  });

  final _LayoutCallback layoutCallback;
  final double fullHeight;

  @override
  RenderCustomPaint createRenderObject(BuildContext context) {
    return _RenderCustomPaint(
      painter: painter,
      foregroundPainter: foregroundPainter,
      preferredSize: size,
      isComplex: isComplex,
      willChange: willChange,
      layoutCallback: layoutCallback,
      fullHeight: fullHeight,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderCustomPaint renderObject) {
    super.updateRenderObject(context, renderObject);
    final paint = renderObject as _RenderCustomPaint;
    paint.layoutCallback = layoutCallback;
    if (paint.fullHeight != fullHeight) {
      paint.fullHeight = fullHeight;
      paint.markNeedsLayout();
    }
  }
}

class _RenderCustomPaint extends RenderCustomPaint {
  _RenderCustomPaint({
    super.painter,
    super.foregroundPainter,
    super.preferredSize,
    super.isComplex,
    super.willChange,
    super.child,
    required this.layoutCallback,
    required this.fullHeight,
  });

  _LayoutCallback layoutCallback;
  double fullHeight;

  @override
  void performLayout() {
    final constraints = this.constraints;
    final biggest = constraints.biggest;
    layoutCallback(Size(biggest.width, fullHeight));
    size = biggest;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset + const Offset(0.0, 4.0));
  }

  @override
  bool hitTest(_, {required Offset position}) => false;

  @override
  bool hitTestChildren(_, {required Offset position}) => false;

  @override
  bool hitTestSelf(Offset position) => false;
}

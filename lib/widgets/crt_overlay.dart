import 'package:material_ui/material_ui.dart';

/// Paint-only CRT effect above the navigator. IgnorePointer ensures all
/// underlying buttons, lists and dialogs remain fully interactive.
class CrtOverlay extends StatefulWidget {
  const CrtOverlay({
    super.key,
    required this.child,
    required this.enabled,
    required this.scanlines,
    required this.movingBand,
    required this.strength,
  });

  final Widget child;
  final bool enabled;
  final bool scanlines;
  final bool movingBand;
  final double strength;

  @override
  State<CrtOverlay> createState() => _CrtOverlayState();
}

class _CrtOverlayState extends State<CrtOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant CrtOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimation();
  }

  void _updateAnimation() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.enabled && widget.movingBand && !reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || (!widget.scanlines && !widget.movingBand)) {
      return widget.child;
    }
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _CrtPainter(
                  animation: _controller,
                  scanlines: widget.scanlines,
                  movingBand: widget.movingBand && !reduceMotion,
                  strength: widget.strength,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CrtPainter extends CustomPainter {
  _CrtPainter({
    required this.animation,
    required this.scanlines,
    required this.movingBand,
    required this.strength,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final bool scanlines;
  final bool movingBand;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = strength.clamp(0.0, 1.0);
    if (scanlines) {
      final paint = Paint()
        ..color = const Color(0xFF000000).withValues(alpha: 0.21 * opacity)
        ..strokeWidth = 1;
      for (double y = 0; y < size.height; y += 5) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
    if (movingBand) {
      // A gentle 80-pixel phosphor sweep, kept below readable text contrast.
      const bandHeight = 90.0;
      final top = (size.height + bandHeight) * animation.value - bandHeight;
      final bounds = Rect.fromLTWH(0, top, size.width, bandHeight);
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFC7D96A).withValues(alpha: 0),
            const Color(0xFFC7D96A).withValues(alpha: 0.065 * opacity),
            const Color(0xFFC7D96A).withValues(alpha: 0.12 * opacity),
            const Color(0xFFC7D96A).withValues(alpha: 0),
          ],
          stops: const [0, 0.4, 0.6, 1],
        ).createShader(bounds);
      canvas.drawRect(bounds, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrtPainter oldDelegate) =>
      oldDelegate.scanlines != scanlines ||
      oldDelegate.movingBand != movingBand ||
      oldDelegate.strength != strength ||
      oldDelegate.animation != animation;
}

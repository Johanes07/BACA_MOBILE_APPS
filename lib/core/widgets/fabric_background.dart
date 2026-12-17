import 'package:flutter/material.dart';

class FabricBackground extends StatelessWidget {
  const FabricBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEEF1F6), // soft cool grey
                  Color(0xFFE1E9F6), // grey-blue transition
                  Color(0xFFD2E0F5), // soft denim/linen blue
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _FabricWeavePainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Draws a subtle woven linen/fabric cross-hatch texture over the gradient.
class _FabricWeavePainter extends CustomPainter {
  const _FabricWeavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const step = 6.0;

    final horizontalThread = Paint()
      ..color = const Color(0xFF1E3A8A).withValues(alpha: 0.028)
      ..strokeWidth = 1.0;

    final verticalThread = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.0;

    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), horizontalThread);
    }

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), verticalThread);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

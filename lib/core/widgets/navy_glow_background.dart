import 'package:flutter/material.dart';

/// Smooth deep-navy gradient background with soft, wide radial glows.
class NavyGlowBackground extends StatelessWidget {
  const NavyGlowBackground({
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
                  Color(0xFF071128),
                  Color(0xFF0B1C44),
                  Color(0xFF102A63),
                  Color(0xFF163B85),
                ],
                stops: [0.0, 0.35, 0.72, 1.0],
              ),
            ),
          ),
        ),
        // Wide, ultra-soft radial glow top-right
        Positioned(
          top: -120,
          right: -100,
          child: IgnorePointer(
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3B82F6).withValues(alpha: 0.24),
                    const Color(0xFF2563EB).withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ),
        // Wide, ultra-soft radial glow behind wallet
        Positioned(
          top: 90,
          left: -110,
          child: IgnorePointer(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF1D4ED8).withValues(alpha: 0.20),
                    const Color(0xFF1E40AF).withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

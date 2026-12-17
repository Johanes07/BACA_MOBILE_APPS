import 'dart:math' as math;

import 'package:flutter/cupertino.dart'
    show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Custom pull-to-refresh sliver using the BACA mobile logo with an orbiting
/// progress ring and smooth scale/pulse animation.
class BacaLogoRefreshControl extends StatelessWidget {
  const BacaLogoRefreshControl({
    super.key,
    required this.onRefresh,
    this.isDarkBackground = false,
  });

  final RefreshCallback onRefresh;
  final bool isDarkBackground;

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      refreshTriggerPullDistance: 96,
      refreshIndicatorExtent: 76,
      onRefresh: onRefresh,
      builder: (
        context,
        refreshState,
        pulledExtent,
        refreshTriggerPullDistance,
        refreshIndicatorExtent,
      ) {
        final progress =
            (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
        final isRefreshing = refreshState == RefreshIndicatorMode.refresh ||
            refreshState == RefreshIndicatorMode.armed;
        final isDone = refreshState == RefreshIndicatorMode.done;

        return _BacaRefreshHeader(
          progress: progress,
          pulledExtent: pulledExtent,
          isRefreshing: isRefreshing,
          isDone: isDone,
          isDarkBackground: isDarkBackground,
        );
      },
    );
  }
}

class _BacaRefreshHeader extends StatefulWidget {
  const _BacaRefreshHeader({
    required this.progress,
    required this.pulledExtent,
    required this.isRefreshing,
    required this.isDone,
    required this.isDarkBackground,
  });

  final double progress;
  final double pulledExtent;
  final bool isRefreshing;
  final bool isDone;
  final bool isDarkBackground;

  @override
  State<_BacaRefreshHeader> createState() => _BacaRefreshHeaderState();
}

class _BacaRefreshHeaderState extends State<_BacaRefreshHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isRefreshing) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _BacaRefreshHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!widget.isRefreshing && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pulledExtent < 4) {
      return const SizedBox.shrink();
    }

    final opacity = (widget.pulledExtent / 42).clamp(0.0, 1.0);
    final scale = (0.65 + 0.35 * widget.progress).clamp(0.65, 1.0);
    final ringColor =
        widget.isDarkBackground ? const Color(0xFF38BDF8) : AppColors.primaryBlue;
    final trackColor = widget.isDarkBackground
        ? Colors.white.withValues(alpha: 0.16)
        : AppColors.primaryBlue.withValues(alpha: 0.14);
    final labelColor = widget.isDarkBackground
        ? Colors.white.withValues(alpha: 0.9)
        : AppColors.textSecondary;

    final String statusText;
    if (widget.isDone) {
      statusText = 'Data diperbarui';
    } else if (widget.isRefreshing) {
      statusText = 'Memperbarui data...';
    } else if (widget.progress >= 0.95) {
      statusText = 'Lepaskan untuk memuat ulang';
    } else {
      statusText = 'Tarik untuk memperbarui';
    }

    return SizedBox(
      height: widget.pulledExtent,
      child: Center(
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _spinController,
                  builder: (context, child) {
                    final pulse = widget.isRefreshing
                        ? 1.0 +
                            0.05 *
                                math.sin(_spinController.value * 2 * math.pi)
                        : 1.0;

                    return SizedBox(
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(44, 44),
                            painter: _OrbitRingPainter(
                              progress: widget.isRefreshing
                                  ? 0.72
                                  : widget.progress,
                              rotation: widget.isRefreshing
                                  ? _spinController.value * 2 * math.pi
                                  : -math.pi / 2 + widget.progress * math.pi,
                              ringColor: ringColor,
                              trackColor: trackColor,
                            ),
                          ),
                          Transform.scale(
                            scale: pulse,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryBlue
                                        .withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: Image.asset(
                                  'assets/logo/logo.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                Text(
                  statusText,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitRingPainter extends CustomPainter {
  const _OrbitRingPainter({
    required this.progress,
    required this.rotation,
    required this.ringColor,
    required this.trackColor,
  });

  final double progress;
  final double rotation;
  final Color ringColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 2.2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    canvas.drawCircle(center, radius, trackPaint);

    final sweepAngle = (2 * math.pi * progress).clamp(0.15, 2 * math.pi);
    final arcPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      rotation,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.rotation != rotation ||
        oldDelegate.ringColor != ringColor;
  }
}

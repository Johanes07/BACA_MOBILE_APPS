import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/theme/app_theme.dart';

class HomeNotchedBottomBar extends StatelessWidget {
  const HomeNotchedBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTabTap,
    required this.onCenterTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabTap;
  final VoidCallback onCenterTap;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    const barHeight = 66.0;

    return SizedBox(
      height: barHeight + 30 + bottomPadding,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Curved navy-to-royal-blue notched bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barHeight + bottomPadding,
            child: CustomPaint(
              painter: _NotchedBarPainter(),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: _BottomNavItem(
                        icon: PhosphorIconsBold.house,
                        activeIcon: PhosphorIconsFill.house,
                        label: 'Beranda',
                        isActive: selectedIndex == 0,
                        onTap: () => onTabTap(0),
                      ),
                    ),
                    Expanded(
                      child: _BottomNavItem(
                        icon: PhosphorIconsBold.clockCounterClockwise,
                        activeIcon: PhosphorIconsFill.clockCounterClockwise,
                        label: 'Mutasi',
                        isActive: selectedIndex == 1,
                        onTap: () => onTabTap(1),
                      ),
                    ),
                    const SizedBox(width: 74),
                    Expanded(
                      child: _BottomNavItem(
                        icon: PhosphorIconsBold.creditCard,
                        activeIcon: PhosphorIconsFill.creditCard,
                        label: 'Kartu',
                        isActive: selectedIndex == 2,
                        onTap: () => onTabTap(2),
                      ),
                    ),
                    Expanded(
                      child: _BottomNavItem(
                        icon: PhosphorIconsBold.user,
                        activeIcon: PhosphorIconsFill.user,
                        label: 'Profil',
                        isActive: selectedIndex == 3,
                        onTap: () => onTabTap(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Center floating QRIS button with bright cyan-to-blue gradient & white ring
          Positioned(
            bottom: barHeight + bottomPadding - 28,
            child: GestureDetector(
              onTap: onCenterTap,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF38BDF8),
                      Color(0xFF0066E6),
                      AppColors.primaryBlue,
                    ],
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0052CC).withValues(alpha: 0.42),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.qrCode,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.white : const Color(0xFFDBEAFE);

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PhosphorIcon(
            isActive ? activeIcon : icon,
            color: color,
            size: 23,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: isActive ? 16 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotchedBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final path = Path()
      ..moveTo(0, 20)
      ..quadraticBezierTo(0, 0, 20, 0)
      ..lineTo(cx - 58, 0)
      ..cubicTo(cx - 35, 0, cx - 35, 40, cx, 40)
      ..cubicTo(cx + 35, 40, cx + 35, 0, cx + 58, 0)
      ..lineTo(w - 20, 0)
      ..quadraticBezierTo(w, 0, w, 20)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(
      path,
      const Color(0xFF071330).withValues(alpha: 0.30),
      16,
      true,
    );

    final gradientPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A1E52),
          Color(0xFF003B99),
          Color(0xFF0052CC),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, gradientPaint);

    // Subtle top edge highlight for glass/premium depth
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(path, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

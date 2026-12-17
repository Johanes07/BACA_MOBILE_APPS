import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/theme/app_theme.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({
    super.key,
    required this.isIndonesian,
    required this.onToggleLanguage,
    required this.onSupportTap,
  });

  final bool isIndonesian;
  final VoidCallback onToggleLanguage;
  final VoidCallback onSupportTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/logo/logo.png',
              width: 36,
              height: 36,
            ),
          ),
          const SizedBox(width: 10),
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'BACA',
                  style: TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 0.4,
                  ),
                ),
                TextSpan(
                  text: ' mobile',
                  style: TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 1,
            shadowColor: Colors.black12,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onSupportTap,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: PhosphorIcon(
                  PhosphorIconsDuotone.headset,
                  color: AppColors.darkBlue,
                  duotoneSecondaryColor: Color(0xFF38BDF8),
                  duotoneSecondaryOpacity: 0.35,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            elevation: 1,
            shadowColor: Colors.black12,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onToggleLanguage,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _FlagBadge(isIndonesian: isIndonesian),
                    const SizedBox(width: 6),
                    Text(
                      isIndonesian ? 'ID' : 'EN',
                      style: const TextStyle(
                        color: AppColors.darkBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagBadge extends StatelessWidget {
  const _FlagBadge({required this.isIndonesian});

  final bool isIndonesian;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFCBD5E1), width: 0.8),
      ),
      child: ClipOval(
        child: CustomPaint(
          size: const Size(18, 18),
          painter: _FlagPainter(isIndonesian: isIndonesian),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter({required this.isIndonesian});

  final bool isIndonesian;

  @override
  void paint(Canvas canvas, Size size) {
    if (isIndonesian) {
      final redPaint = Paint()..color = const Color(0xFFCE1126);
      final whitePaint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height / 2),
        redPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2),
        whitePaint,
      );
      return;
    }

    // UK (Union Jack) flag for English
    final bluePaint = Paint()..color = const Color(0xFF012169);
    final whiteStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.22
      ..style = PaintingStyle.stroke;
    final redDiagonalStroke = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = size.width * 0.09
      ..style = PaintingStyle.stroke;
    final whiteCross = Paint()..color = Colors.white;
    final redCross = Paint()..color = const Color(0xFFC8102E);

    canvas.drawRect(Offset.zero & size, bluePaint);

    // Diagonal white & red saltires
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), whiteStroke);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), whiteStroke);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      redDiagonalStroke,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      redDiagonalStroke,
    );

    // Center white cross
    final cw = size.width * 0.30;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width,
        height: cw,
      ),
      whiteCross,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: cw,
        height: size.height,
      ),
      whiteCross,
    );

    // Center red cross
    final cr = size.width * 0.16;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width,
        height: cr,
      ),
      redCross,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: cr,
        height: size.height,
      ),
      redCross,
    );
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) {
    return oldDelegate.isIndonesian != isIndonesian;
  }
}

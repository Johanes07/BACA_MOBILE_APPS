import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/bank_card_model.dart';

class AnimatedBalanceText extends StatelessWidget {
  const AnimatedBalanceText({
    super.key,
    required this.amount,
    required this.hideBalance,
    required this.style,
    this.duration = const Duration(milliseconds: 850),
  });

  final int amount;
  final bool hideBalance;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (hideBalance) {
      return Text('Rp •••••••••', style: style);
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(amount),
      tween: Tween<double>(begin: 0, end: amount.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(
          BankCardModel.formatRupiah(value.round()),
          style: style,
        );
      },
    );
  }
}

class WalletCardVisual extends StatelessWidget {
  const WalletCardVisual({
    super.key,
    required this.assetPath,
    required this.imageScale,
    required this.depthIndex,
    this.card,
    this.overlayOpacity = 0,
    this.hideBalance = false,
  });

  final String assetPath;
  final double imageScale;
  final int depthIndex;
  final BankCardModel? card;
  final double overlayOpacity;
  final bool hideBalance;

  @override
  Widget build(BuildContext context) {
    final shadow = [
      Shadow(
        color: Colors.black.withValues(alpha: 0.45),
        blurRadius: 6,
        offset: const Offset(0, 1),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: imageScale,
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
              ),
            ),
            if (depthIndex > 0)
              ColoredBox(
                color: Colors.black.withValues(alpha: depthIndex * 0.07),
              ),
            if (card != null && overlayOpacity > 0.01)
              Positioned(
                left: 16,
                right: 78,
                bottom: 12,
                child: Opacity(
                  opacity: overlayOpacity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '••••  ••••  ••••  ${card!.lastFourDigits}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                          shadows: shadow,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Saldo • Valid ${card!.validThru}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          shadows: shadow,
                        ),
                      ),
                      const SizedBox(height: 1),
                      AnimatedBalanceText(
                        amount: card!.balanceAmount,
                        hideBalance: hideBalance,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          shadows: shadow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WalletPocketControls extends StatelessWidget {
  const WalletPocketControls({
    super.key,
    required this.activeCard,
    required this.hideBalance,
    required this.showSwipeHint,
    required this.onToggleHideBalance,
    required this.onAddBalanceTap,
    required this.onQuickTransferTap,
  });

  final BankCardModel activeCard;
  final bool hideBalance;
  final bool showSwipeHint;
  final VoidCallback onToggleHideBalance;
  final VoidCallback onAddBalanceTap;
  final VoidCallback onQuickTransferTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    showSwipeHint ? '↑ Geser ke atas' : 'Total Saldo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${activeCard.cardName} •••• ${activeCard.lastFourDigits}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            AnimatedBalanceText(
              amount: activeCard.balanceAmount,
              hideBalance: hideBalance,
              duration: const Duration(milliseconds: 650),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Row(
          children: [
            _PocketPillButton(
              icon: PhosphorIconsRegular.plus,
              label: 'Tambah Saldo',
              onTap: onAddBalanceTap,
            ),
            const Spacer(),
            _PocketCircleButton(
              icon: PhosphorIconsRegular.arrowsLeftRight,
              onTap: onQuickTransferTap,
            ),
            const SizedBox(width: 8),
            _PocketCircleButton(
              icon: hideBalance
                  ? PhosphorIconsRegular.eye
                  : PhosphorIconsRegular.eyeSlash,
              onTap: onToggleHideBalance,
            ),
          ],
        ),
      ],
    );
  }
}

class WalletFrontPocketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final sideY = size.height * 0.345;
    final centerDipY = size.height * 0.435;

    path.moveTo(0, sideY);
    path.quadraticBezierTo(size.width * 0.5, centerDipY, size.width, sideY);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class PocketLipShadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sideY = size.height * 0.345;
    final centerDipY = size.height * 0.435;

    final path = Path()
      ..moveTo(size.width * 0.08, sideY)
      ..quadraticBezierTo(
        size.width * 0.5,
        centerDipY,
        size.width * 0.92,
        sideY,
      );

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    canvas.drawPath(path, shadowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PocketPillButton extends StatelessWidget {
  const _PocketPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(icon, color: Colors.white, size: 15),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PocketCircleButton extends StatelessWidget {
  const _PocketCircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: PhosphorIcon(icon, color: Colors.white, size: 17),
        ),
      ),
    );
  }
}

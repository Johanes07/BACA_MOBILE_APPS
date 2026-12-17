import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';

class LoginQuickActions extends StatelessWidget {
  const LoginQuickActions({
    super.key,
    required this.isIndonesian,
    required this.onCardTap,
    required this.onFlazzTap,
    required this.onQrisTransferTap,
    required this.onScanQrisTap,
  });

  final bool isIndonesian;
  final VoidCallback onCardTap;
  final VoidCallback onFlazzTap;
  final VoidCallback onQrisTransferTap;
  final VoidCallback onScanQrisTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ShadCard(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        radius: BorderRadius.circular(20),
        border: ShadBorder.all(
          color: AppColors.borderBlue,
          radius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        shadows: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        child: Row(
          children: [
            Expanded(
              child: _QuickActionItem(
                imagePath: 'assets/logo/cardless.png',
                label: 'Cardless',
                onTap: onCardTap,
              ),
            ),
            Expanded(
              child: _QuickActionItem(
                imagePath: 'assets/logo/flazz.png',
                label: 'Flazz',
                onTap: onFlazzTap,
              ),
            ),
            Expanded(
              child: _QuickActionItem(
                imagePath: 'assets/logo/order.png',
                label: 'Order & Dine',
                onTap: onQrisTransferTap,
              ),
            ),
            Expanded(
              child: _QuickActionItem(
                imagePath: 'assets/logo/QRIS.png',
                label: 'Scan QRIS',
                onTap: onScanQrisTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.imagePath,
    required this.label,
    required this.onTap,
  });

  final String imagePath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              imagePath,
              width: 50,
              height: 50,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
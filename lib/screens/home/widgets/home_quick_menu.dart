import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/theme/app_theme.dart';

class HomeQuickMenu extends StatelessWidget {
  const HomeQuickMenu({
    super.key,
    required this.onActionTap,
  });

  final ValueChanged<String> onActionTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: _CompactMenuTile(
              icon: PhosphorIconsFill.paperPlaneTilt,
              label: 'Transfer',
              onTap: () => onActionTap('Transfer'),
            ),
          ),
          Expanded(
            child: _CompactMenuTile(
              icon: PhosphorIconsFill.receipt,
              label: 'Bayar',
              onTap: () => onActionTap('Bayar & Beli'),
            ),
          ),
          Expanded(
            child: _CompactMenuTile(
              icon: PhosphorIconsFill.qrCode,
              label: 'QRIS',
              onTap: () => onActionTap('QRIS'),
            ),
          ),
          Expanded(
            child: _CompactMenuTile(
              icon: PhosphorIconsFill.wallet,
              label: 'E-Wallet',
              onTap: () => onActionTap('E-Wallet'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMenuTile extends StatelessWidget {
  const _CompactMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.24),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: PhosphorIcon(
                  icon,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

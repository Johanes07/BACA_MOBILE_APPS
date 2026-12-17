import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/models/transaction_model.dart';
import 'transaction_item_card.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required TransactionModel transaction,
  VoidCallback? onShareReceipt,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.55),
    builder: (sheetContext) {
      return _TransactionDetailSheet(
        transaction: transaction,
        onShareReceipt: onShareReceipt,
      );
    },
  );
}

class _TransactionDetailSheet extends StatelessWidget {
  const _TransactionDetailSheet({
    required this.transaction,
    this.onShareReceipt,
  });

  final TransactionModel transaction;
  final VoidCallback? onShareReceipt;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final shadText = ShadTheme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(22, 12, 22, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 22),
          TransactionAvatarBadge(
            transaction: transaction,
            size: 62,
            radius: 18,
            showMiniBadge: false,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'TRANSAKSI BERHASIL',
              style: shadText.small.copyWith(
                color: const Color(0xFF059669),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            transaction.title,
            textAlign: TextAlign.center,
            style: shadText.h4.copyWith(
              color: AppColors.textPrimary,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            transaction.formattedSignedAmount,
            style: shadText.h2.copyWith(
              color: transaction.isIncome
                  ? const Color(0xFF059669)
                  : AppColors.textPrimary,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Column(
              children: [
                _DetailRow(
                  label: 'Waktu Transaksi',
                  value: transaction.fullDateTime,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Metode / Sumber',
                  value: transaction.cardSourceLabel,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Kategori',
                  value: transaction.category,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Biaya Admin',
                  value: transaction.adminFeeFormatted,
                  valueColor: transaction.adminFee == 0
                      ? const Color(0xFF059669)
                      : AppColors.textPrimary,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'No. Referensi',
                  value: transaction.referenceNo,
                  isMono: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onShareReceipt?.call();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Bagikan Resi',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Selesai',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isMono = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: isMono
                ? GoogleFonts.jetBrainsMono(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  )
                : TextStyle(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../mutasi/widgets/transaction_item_card.dart';
import '../models/transaction_model.dart';
import 'adaptive_section_header.dart';

class HomeRecentTransactions extends StatelessWidget {
  const HomeRecentTransactions({
    super.key,
    required this.scrollController,
    required this.onSeeAllTap,
    required this.onTransactionTap,
  });

  final ScrollController scrollController;
  final VoidCallback onSeeAllTap;
  final ValueChanged<TransactionModel> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final items = TransactionModel.sampleTransactions.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdaptiveSectionHeader(
            title: 'Transaksi Terakhir',
            trailingLabel: 'Lihat Semua',
            scrollController: scrollController,
            onTrailingTap: onSeeAllTap,
            trailingDarkBgColor: const Color(0xFFDBEAFE),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < items.length; i++) ...[
            TransactionItemCard(
              transaction: items[i],
              subtitle: items[i].homeSubtitle,
              onTap: () => onTransactionTap(items[i]),
            ),
            if (i < items.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

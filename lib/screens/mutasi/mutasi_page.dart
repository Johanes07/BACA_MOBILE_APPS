import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/baca_logo_refresh_control.dart';
import '../home/models/bank_card_model.dart';
import '../home/models/transaction_model.dart';
import 'widgets/transaction_detail_sheet.dart';
import 'widgets/transaction_item_card.dart';

class MutasiPage extends StatefulWidget {
  const MutasiPage({
    super.key,
    required this.onShowToast,
  });

  final ValueChanged<String> onShowToast;

  @override
  State<MutasiPage> createState() => _MutasiPageState();
}

class _MutasiPageState extends State<MutasiPage> {
  int _selectedCardIndex = 0; // 0 = Semua Kartu, 1..n = BankCardModel.sampleCards
  int _selectedCategoryIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<String> _categoryFilters = [
    'Semua',
    'Uang Masuk',
    'Uang Keluar',
    'QRIS',
    'Transfer',
    'Tagihan',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    AppToast.success(context, 'Mutasi rekening berhasil diperbarui.');
  }

  List<String> get _cardChips => [
        'Semua Kartu',
        ...BankCardModel.sampleCards
            .map((c) => '${c.cardName} •••• ${c.lastFourDigits}'),
      ];

  List<TransactionModel> get _cardFilteredTransactions {
    if (_selectedCardIndex == 0) {
      return TransactionModel.sampleTransactions;
    }
    final card = BankCardModel.sampleCards[_selectedCardIndex - 1];
    return TransactionModel.sampleTransactions
        .where((tx) => tx.cardLastFour == card.lastFourDigits)
        .toList();
  }

  List<TransactionModel> get _visibleTransactions {
    final query = _searchQuery.trim().toLowerCase();
    final filter = _categoryFilters[_selectedCategoryIndex];

    return _cardFilteredTransactions.where((tx) {
      if (filter == 'Uang Masuk' && !tx.isIncome) return false;
      if (filter == 'Uang Keluar' && tx.isIncome) return false;
      if (filter == 'QRIS' && tx.category != 'QRIS') return false;
      if (filter == 'Transfer' && tx.category != 'TRANSFER') return false;
      if (filter == 'Tagihan' && tx.category != 'TAGIHAN') return false;

      if (query.isNotEmpty) {
        final matchTitle = tx.title.toLowerCase().contains(query);
        final matchCategory = tx.category.toLowerCase().contains(query);
        final matchCard = tx.cardSourceLabel.toLowerCase().contains(query);
        final matchRef = tx.referenceNo.toLowerCase().contains(query);
        if (!matchTitle && !matchCategory && !matchCard && !matchRef) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Map<String, List<TransactionModel>> _groupByDate(
    List<TransactionModel> items,
  ) {
    final grouped = <String, List<TransactionModel>>{};
    for (final tx in items) {
      grouped.putIfAbsent(tx.dateGroup, () => []).add(tx);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final shadText = ShadTheme.of(context).textTheme;

    final cardTx = _cardFilteredTransactions;
    final totalIncome = cardTx
        .where((t) => t.isIncome)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final totalExpense = cardTx
        .where((t) => !t.isIncome)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final totalVolume = totalIncome + totalExpense;

    final incomeSharePct =
        totalVolume > 0 ? ((totalIncome / totalVolume) * 100).round() : 0;
    final isSurplus = totalIncome >= totalExpense;

    final foodSum = cardTx
        .where(
            (t) => !t.isIncome && t.spendingBucket == SpendingBucket.foodCoffee)
        .fold<int>(0, (s, t) => s + t.amount);
    final billSum = cardTx
        .where((t) => !t.isIncome && t.spendingBucket == SpendingBucket.bills)
        .fold<int>(0, (s, t) => s + t.amount);

    final foodPct =
        totalExpense > 0 ? ((foodSum / totalExpense) * 100).round() : 0;
    final billPct =
        totalExpense > 0 ? ((billSum / totalExpense) * 100).round() : 0;
    final travelPct =
        totalExpense > 0 ? (100 - foodPct - billPct).clamp(0, 100) : 0;

    final visibleTx = _visibleTransactions;
    final groupedTx = _groupByDate(visibleTx);

    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Pinned navy curved header — stays fixed at the top when scrolling
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(0, topPadding + 14, 0, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF07173E),
                  Color(0xFF0A2159),
                  Color(0xFF0E2C70),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(26),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x2207173E),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mutasi Rekening',
                              style: shadText.h3.copyWith(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Riwayat transaksi real-time',
                              style: shadText.small.copyWith(
                                color: const Color(0xFF93C5FD),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => widget.onShowToast(
                            'Mengunduh e-Statement Desember 2026 (PDF)...',
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: PhosphorIcon(
                              PhosphorIconsRegular.downloadSimple,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _cardChips.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 9),
                    itemBuilder: (context, index) {
                      final isSelected = _selectedCardIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedCardIndex = index;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _cardChips[index],
                            style: TextStyle(
                              color: isSelected
                                  ? const Color(0xFF0A1E52)
                                  : Colors.white.withValues(alpha: 0.9),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Scrollable content with BACA logo pull-to-refresh animation
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                BacaLogoRefreshControl(
                  onRefresh: _handleRefresh,
                  isDarkBackground: false,
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(0, 16, 0, 112 + bottomPadding),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _CashFlowCard(
                          totalIncome: totalIncome,
                          totalExpense: totalExpense,
                          incomeSharePct: incomeSharePct,
                          isSurplus: isSurplus,
                          foodPct: foodPct,
                          billPct: billPct,
                          travelPct: travelPct,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Search Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A)
                                    .withValues(alpha: 0.03),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'Cari transaksi, nama kontak, atau merchant...',
                              hintStyle: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 14, right: 8),
                                child: PhosphorIcon(
                                  PhosphorIconsRegular.magnifyingGlass,
                                  color: Color(0xFF94A3B8),
                                  size: 19,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const PhosphorIcon(
                                        PhosphorIconsBold.x,
                                        color: Color(0xFF94A3B8),
                                        size: 16,
                                      ),
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Category Filter Pills
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _categoryFilters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final isSelected = _selectedCategoryIndex == index;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _selectedCategoryIndex = index;
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _categoryFilters[index],
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Grouped Transaction List
                      if (groupedTx.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                          child: Center(
                            child: Column(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: AppColors.softBlueSurface,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Center(
                                    child: PhosphorIcon(
                                      PhosphorIconsRegular.receipt,
                                      color: AppColors.primaryBlue,
                                      size: 26,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Transaksi tidak ditemukan',
                                  style: shadText.small.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Coba ubah filter kartu, kategori, atau kata kunci pencarian.',
                                  textAlign: TextAlign.center,
                                  style: shadText.muted.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: groupedTx.entries.map((entry) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 2, bottom: 10),
                                      child: Text(
                                        entry.key,
                                        style: const TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ),
                                    for (int i = 0;
                                        i < entry.value.length;
                                        i++) ...[
                                      TransactionItemCard(
                                        transaction: entry.value[i],
                                        subtitle: entry.value[i].mutasiSubtitle,
                                        onTap: () => showTransactionDetailSheet(
                                          context,
                                          transaction: entry.value[i],
                                          onShareReceipt: () =>
                                              AppToast.success(
                                            context,
                                            'Resi ${entry.value[i].referenceNo} siap dibagikan.',
                                          ),
                                        ),
                                      ),
                                      if (i < entry.value.length - 1)
                                        const SizedBox(height: 10),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({
    required this.totalIncome,
    required this.totalExpense,
    required this.incomeSharePct,
    required this.isSurplus,
    required this.foodPct,
    required this.billPct,
    required this.travelPct,
  });

  final int totalIncome;
  final int totalExpense;
  final int incomeSharePct;
  final bool isSurplus;
  final int foodPct;
  final int billPct;
  final int travelPct;

  @override
  Widget build(BuildContext context) {
    final total = totalIncome + totalExpense;
    final incomeFlex = total > 0 ? ((totalIncome / total) * 100).round() : 50;
    final expenseFlex = total > 0 ? (100 - incomeFlex) : 50;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A1E52).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Arus Kas • Desember 2026',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isSurplus
                      ? const Color(0xFFECFDF5)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isSurplus
                      ? 'Surplus +$incomeSharePct%'
                      : 'Pengeluaran ${100 - incomeSharePct}%',
                  style: TextStyle(
                    color: isSurplus
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _FlowMetricBox(
                  dotColor: const Color(0xFF10B981),
                  label: 'Pemasukan',
                  value: '+${BankCardModel.formatRupiah(totalIncome)}',
                  valueColor: const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FlowMetricBox(
                  dotColor: AppColors.primaryBlue,
                  label: 'Pengeluaran',
                  value: '-${BankCardModel.formatRupiah(totalExpense)}',
                  valueColor: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 8,
            child: Row(
              children: [
                if (incomeFlex > 0)
                  Expanded(
                    flex: incomeFlex,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                if (incomeFlex > 0 && expenseFlex > 0) const SizedBox(width: 4),
                if (expenseFlex > 0)
                  Expanded(
                    flex: expenseFlex,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BreakdownLabel(label: 'Makan & Kopi', pct: foodPct),
              _BreakdownLabel(label: 'Tagihan', pct: billPct),
              _BreakdownLabel(label: 'Travel & Belanja', pct: travelPct),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowMetricBox extends StatelessWidget {
  const _FlowMetricBox({
    required this.dotColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final Color dotColor;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownLabel extends StatelessWidget {
  const _BreakdownLabel({
    required this.label,
    required this.pct,
  });

  final String label;
  final int pct;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: '$pct%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

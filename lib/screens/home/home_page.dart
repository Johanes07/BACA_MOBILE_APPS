import 'package:flutter/material.dart';

import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/baca_logo_refresh_control.dart';
import '../../core/widgets/logout_confirm_dialog.dart';
import '../kartu/kartu_page.dart';
import '../mutasi/mutasi_page.dart';
import '../mutasi/widgets/transaction_detail_sheet.dart';
import 'models/bank_card_model.dart';
import 'widgets/home_header.dart';
import 'widgets/home_lifestyle_privileges.dart';
import 'widgets/home_notched_bottom_bar.dart';
import 'widgets/home_quick_menu.dart';
import 'widgets/home_quick_transfer.dart';
import 'widgets/home_recent_transactions.dart';
import 'widgets/wallet_card_pocket.dart';
import '../profil/profil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.username,
  });

  final String username;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedNav = 0;
  final ScrollController _berandaScrollController = ScrollController();

  @override
  void dispose() {
    _berandaScrollController.dispose();
    super.dispose();
  }

  void _showToast(
    String message, {
    String? title,
    AppToastType type = AppToastType.info,
  }) {
    AppToast.show(context, message, title: title, type: type);
  }

  void _switchToTab(int index) {
    if (index >= 0 && index <= 3) {
      setState(() => _selectedNav = index);
      return;
    }
  }

  Future<void> _handleBerandaRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    AppToast.success(context, 'Saldo dan transaksi terbaru diperbarui.');
  }

  Widget _buildBerandaBody(double bottomPadding) {
    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeHeader(
              username: widget.username,
              onNotificationTap: () =>
                  _showToast('Belum ada notifikasi baru.'),
              onLogoutTap: () => showLogoutConfirmDialog(context),
            ),
            Expanded(
              child: CustomScrollView(
                controller: _berandaScrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  BacaLogoRefreshControl(
                    onRefresh: _handleBerandaRefresh,
                    isDarkBackground: true,
                  ),
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: 112 + bottomPadding),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 8),
                        WalletCardPocket(
                          cards: BankCardModel.sampleCards,
                          onAddBalanceTap: (card) => _showToast(
                            'Top up untuk ${card.cardName} (•••• ${card.lastFourDigits})',
                          ),
                          onQuickTransferTap: (card) => _showToast(
                            'Transfer cepat dari ${card.cardName}',
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: HomeQuickMenu(
                            onActionTap: (menu) =>
                                _showToast('Menu $menu segera tersedia.'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        HomeQuickTransfer(
                          onContactTap: (contact) => _showToast(
                            'Transfer instan ke ${contact.fullName} (${contact.bankName} ${contact.accountNumber})',
                          ),
                          onAllContactsTap: () =>
                              _showToast('Membuka daftar kontak tersimpan...'),
                        ),
                        const SizedBox(height: 22),
                        HomeRecentTransactions(
                          scrollController: _berandaScrollController,
                          onSeeAllTap: () => _switchToTab(1),
                          onTransactionTap: (tx) => showTransactionDetailSheet(
                            context,
                            transaction: tx,
                            onShareReceipt: () => AppToast.success(
                              context,
                              'Resi ${tx.referenceNo} siap dibagikan.',
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        HomeLifestylePrivileges(
                          scrollController: _berandaScrollController,
                          onItemTap: (item) => _showToast(
                            '${item.title} — ${item.subtitle}',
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedNav,
            children: [
              _buildBerandaBody(bottomPadding),
              MutasiPage(onShowToast: _showToast),
              KartuPage(username: widget.username),
              ProfilPage(username: widget.username),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: HomeNotchedBottomBar(
              selectedIndex: _selectedNav,
              onTabTap: _switchToTab,
              onCenterTap: () => _showToast('Membuka pemindai QRIS...'),
            ),
          ),
        ],
      ),
    );
  }
}

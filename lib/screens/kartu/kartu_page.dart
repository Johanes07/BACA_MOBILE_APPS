import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/baca_logo_refresh_control.dart';
import '../home/models/bank_card_model.dart';
import 'widgets/animated_bank_card_3d.dart';
import 'widgets/interactive_card_deck_3d.dart';

class KartuPage extends StatefulWidget {
  const KartuPage({
    super.key,
    required this.username,
  });

  final String username;

  @override
  State<KartuPage> createState() => _KartuPageState();
}

class _KartuPageState extends State<KartuPage> {
  late final List<ManagedCardState> _cards;
  int _selectedIndex = 0;
  bool _revealDetails = false;

  @override
  void initState() {
    super.initState();
    _cards = ManagedCardState.createDefaults();
  }

  ManagedCardState get _activeCard => _cards[_selectedIndex];

  void _selectCard(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
      _revealDetails = false;
    });
  }

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    AppToast.success(context, 'Status dan limit kartu berhasil diperbarui.');
  }

  void _toggleRevealDetails() {
    setState(() {
      _revealDetails = !_revealDetails;
    });
    AppToast.info(
      context,
      _revealDetails
          ? 'Nomor kartu & CVV ${_activeCard.card.cardName} ditampilkan.'
          : 'Nomor kartu & CVV disembunyikan kembali.',
    );
  }

  void _toggleFreezeCard() {
    setState(() {
      _activeCard.isFrozen = !_activeCard.isFrozen;
    });
    if (_activeCard.isFrozen) {
      AppToast.warning(
        context,
        '${_activeCard.card.cardName} (•••• ${_activeCard.card.lastFourDigits}) diblokir sementara.',
        title: 'Kartu Diblokir',
      );
    } else {
      AppToast.success(
        context,
        '${_activeCard.card.cardName} (•••• ${_activeCard.card.lastFourDigits}) kembali aktif.',
        title: 'Kartu Diaktifkan',
      );
    }
  }

  void _openLimitSheet() {
    final active = _activeCard;
    double tempLimit = active.maxDailyLimit.toDouble();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.52),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).padding.bottom;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final minLimit = active.usedDailyLimit < 2000000
                ? 2000000.0
                : active.usedDailyLimit.toDouble();
            final maxLimit = active.limitCeiling.toDouble();
            final presets = [
              (maxLimit * 0.25).round(),
              (maxLimit * 0.5).round(),
              (maxLimit * 0.75).round(),
              maxLimit.round(),
            ];

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(22, 12, 22, 20 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Atur Limit Harian',
                    style: ShadTheme.of(context).textTheme.h4.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${active.card.cardName} •••• ${active.card.lastFourDigits}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      BankCardModel.formatRupiah(tempLimit.round()),
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primaryBlue,
                      inactiveTrackColor: const Color(0xFFE2E8F0),
                      thumbColor: AppColors.primaryBlue,
                      overlayColor:
                          AppColors.primaryBlue.withValues(alpha: 0.14),
                      trackHeight: 6,
                    ),
                    child: Slider(
                      value: tempLimit.clamp(minLimit, maxLimit),
                      min: minLimit,
                      max: maxLimit,
                      divisions: 20,
                      onChanged: (v) => setModalState(() {
                        tempLimit = (v / 500000).round() * 500000.0;
                      }),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        BankCardModel.formatRupiah(minLimit.round()),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        BankCardModel.formatRupiah(maxLimit.round()),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: presets.map((preset) {
                      final selected = (tempLimit.round() - preset).abs() < 600000;
                      return GestureDetector(
                        onTap: () => setModalState(() {
                          tempLimit = preset.toDouble();
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.softBlueSurface
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primaryBlue
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            BankCardModel.formatRupiah(preset),
                            style: TextStyle(
                              color: selected
                                  ? AppColors.primaryBlue
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          active.maxDailyLimit = tempLimit.round();
                        });
                        Navigator.of(sheetContext).pop();
                        AppToast.success(
                          this.context,
                          'Limit harian diubah menjadi ${BankCardModel.formatRupiah(active.maxDailyLimit)}.',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Simpan Limit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openChangePinSheet() {
    AppToast.info(
      context,
      'Verifikasi biometrik diperlukan untuk mengubah PIN ${_activeCard.card.cardName}.',
      title: 'Ubah PIN Kartu',
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final shadText = ShadTheme.of(context).textTheme;
    final active = _activeCard;

    final usedRatio = active.maxDailyLimit > 0
        ? (active.usedDailyLimit / active.maxDailyLimit).clamp(0.03, 1.0)
        : 0.0;

    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          // Pinned Navy Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 18),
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
              boxShadow: [
                BoxShadow(
                  color: Color(0x1E07173E),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manajemen Kartu',
                            style: shadText.h3.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(
                                '${_cards.length} Kartu Terdaftar • ',
                                style: shadText.small.copyWith(
                                  color: const Color(0xFF93C5FD),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                active.isFrozen
                                    ? 'Status Diblokir'
                                    : 'Status Aktif',
                                style: shadText.small.copyWith(
                                  color: active.isFrozen
                                      ? const Color(0xFFFCA5A5)
                                      : const Color(0xFF6EE7B7),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => AppToast.info(
                          context,
                          'Pengajuan kartu fisik & virtual baru segera tersedia.',
                          title: 'Kartu Baru',
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Text(
                            '+ Kartu Baru',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Segmented Card Selector Pill Bar
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Row(
                    children: List.generate(_cards.length, (index) {
                      final item = _cards[index];
                      final isSelected = _selectedIndex == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _selectCard(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : const [],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${item.shortLabel} •• ${item.card.lastFourDigits}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF0A1E52)
                                    : Colors.white.withValues(alpha: 0.85),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Content with BACA Logo Pull-to-Refresh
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
                  padding: EdgeInsets.only(top: 18, bottom: 116 + bottomPadding),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 3D Depth-Stacked Interactive Card Deck
                      InteractiveCardDeck3D(
                        cards: _cards,
                        selectedIndex: _selectedIndex,
                        holderName: '${widget.username} Pratama',
                        revealDetails: _revealDetails,
                        onIndexChanged: _selectCard,
                      ),

                      const SizedBox(height: 12),

                      // Animated Page Indicator Dots (matches header blue)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_cards.length, (index) {
                          final isActive = index == _selectedIndex;
                          return GestureDetector(
                            onTap: () => _selectCard(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 24 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0xFF0A2159)
                                    : const Color(0xFFCBD5E1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 18),

                      // 4 Quick Action Buttons Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.045),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _CardActionItem(
                                icon: _revealDetails
                                    ? PhosphorIconsRegular.eyeSlash
                                    : PhosphorIconsRegular.eye,
                                label: _revealDetails
                                    ? 'Sembunyikan'
                                    : 'Lihat Nomor',
                                bgColor: AppColors.primaryBlue,
                                onTap: _toggleRevealDetails,
                              ),
                            ),
                            Expanded(
                              child: _CardActionItem(
                                icon: active.isFrozen
                                    ? PhosphorIconsRegular.lockOpen
                                    : PhosphorIconsRegular.lock,
                                label: active.isFrozen ? 'Aktifkan' : 'Blokir',
                                bgColor: active.isFrozen
                                    ? const Color(0xFFDC2626)
                                    : AppColors.primaryBlue,
                                onTap: _toggleFreezeCard,
                              ),
                            ),
                            Expanded(
                              child: _CardActionItem(
                                icon: PhosphorIconsRegular.slidersHorizontal,
                                label: 'Atur Limit',
                                bgColor: AppColors.primaryBlue,
                                onTap: _openLimitSheet,
                              ),
                            ),
                            Expanded(
                              child: _CardActionItem(
                                icon: PhosphorIconsRegular.key,
                                label: 'Ubah PIN',
                                bgColor: AppColors.primaryBlue,
                                onTap: _openChangePinSheet,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Daily Transaction Limit Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.045),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Limit Transaksi Harian',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _openLimitSheet,
                                  behavior: HitTestBehavior.opaque,
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 2),
                                    child: Text(
                                      'Ubah Limit',
                                      style: TextStyle(
                                        color: AppColors.primaryBlue,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Terpakai: ',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      TextSpan(
                                        text: BankCardModel.formatRupiah(
                                          active.usedDailyLimit,
                                        ),
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'dari ${BankCardModel.formatRupiah(active.maxDailyLimit)}',
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return Container(
                                  height: 8,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(end: usedRatio),
                                    duration: const Duration(milliseconds: 450),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, _) {
                                      return Container(
                                        width: constraints.maxWidth * value,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.primaryBlue,
                                              Color(0xFF2563EB),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Card Permission Settings
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.045),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pengaturan Izin Kartu',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _PermissionSwitchRow(
                              title: 'Transaksi Online & E-Commerce',
                              subtitle:
                                  'Pembayaran aplikasi & merchant online',
                              value: active.allowOnline,
                              onChanged: (v) {
                                setState(() => active.allowOnline = v);
                                AppToast.info(
                                  context,
                                  v
                                      ? 'Transaksi Online diaktifkan.'
                                      : 'Transaksi Online dinonaktifkan.',
                                );
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            _PermissionSwitchRow(
                              title: 'Pembayaran Contactless (NFC)',
                              subtitle:
                                  'Tap kartu di mesin EDC berlogo contactless',
                              value: active.allowContactless,
                              onChanged: (v) {
                                setState(() => active.allowContactless = v);
                                AppToast.info(
                                  context,
                                  v
                                      ? 'Pembayaran Contactless diaktifkan.'
                                      : 'Pembayaran Contactless dinonaktifkan.',
                                );
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            _PermissionSwitchRow(
                              title: 'Transaksi Internasional',
                              subtitle:
                                  'Pembayaran mata uang asing & luar negeri',
                              value: active.allowInternational,
                              onChanged: (v) {
                                setState(() => active.allowInternational = v);
                                AppToast.info(
                                  context,
                                  v
                                      ? 'Transaksi Internasional diaktifkan.'
                                      : 'Transaksi Internasional dinonaktifkan.',
                                );
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFF1F5F9)),
                            _PermissionSwitchRow(
                              title: 'Tarik Tunai ATM',
                              subtitle:
                                  'Penarikan tunai di jaringan ATM domestik',
                              value: active.allowAtm,
                              onChanged: (v) {
                                setState(() => active.allowAtm = v);
                                AppToast.info(
                                  context,
                                  v
                                      ? 'Tarik Tunai ATM diaktifkan.'
                                      : 'Tarik Tunai ATM dinonaktifkan.',
                                );
                              },
                            ),
                          ],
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

class _CardActionItem extends StatelessWidget {
  const _CardActionItem({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: bgColor.withValues(alpha: 0.26),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: PhosphorIcon(
                icon,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionSwitchRow extends StatelessWidget {
  const _PermissionSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value
                    ? AppColors.primaryBlue
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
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

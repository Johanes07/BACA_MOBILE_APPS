import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'bank_card_model.dart';

class QuickContactModel {
  const QuickContactModel({
    required this.name,
    required this.fullName,
    required this.bankName,
    required this.accountNumber,
    required this.initials,
    required this.avatarUrl,
    required this.fallbackColor,
  });

  final String name;
  final String fullName;
  final String bankName;
  final String accountNumber;
  final String initials;
  final String avatarUrl;
  final Color fallbackColor;

  static const List<QuickContactModel> sampleContacts = [
    QuickContactModel(
      name: 'Budi S.',
      fullName: 'Budi Santoso',
      bankName: 'BACA',
      accountNumber: '8820 1940 2218',
      initials: 'BS',
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&crop=faces',
      fallbackColor: Color(0xFF1D4ED8),
    ),
    QuickContactModel(
      name: 'Nadya P.',
      fullName: 'Nadya Putri',
      bankName: 'BACA',
      accountNumber: '8820 5512 9043',
      initials: 'NP',
      avatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&h=200&fit=crop&crop=faces',
      fallbackColor: Color(0xFFBE185D),
    ),
    QuickContactModel(
      name: 'Raka P.',
      fullName: 'Raka Pratama',
      bankName: 'BACA',
      accountNumber: '8820 3304 1189',
      initials: 'RP',
      avatarUrl:
          'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&h=200&fit=crop&crop=faces',
      fallbackColor: Color(0xFF0F766E),
    ),
    QuickContactModel(
      name: 'Sinta D.',
      fullName: 'Sinta Dewi',
      bankName: 'BACA',
      accountNumber: '8820 7741 6630',
      initials: 'SD',
      avatarUrl:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&h=200&fit=crop&crop=faces',
      fallbackColor: Color(0xFF4338CA),
    ),
    QuickContactModel(
      name: 'Dimas W.',
      fullName: 'Dimas Wijaya',
      bankName: 'BACA',
      accountNumber: '8820 6190 4821',
      initials: 'DW',
      avatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&h=200&fit=crop&crop=faces',
      fallbackColor: Color(0xFF334155),
    ),
  ];
}

enum SpendingBucket {
  foodCoffee,
  bills,
  travelShopping,
  none,
}

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.homeSubtitle,
    required this.timeLabel,
    required this.dateGroup,
    required this.fullDateTime,
    required this.amount,
    required this.isIncome,
    required this.category,
    required this.cardName,
    required this.cardLastFour,
    required this.adminFee,
    required this.referenceNo,
    required this.icon,
    this.avatarUrl,
    this.avatarInitials,
    this.spendingBucket = SpendingBucket.none,
  });

  final String id;
  final String title;
  final String homeSubtitle;
  final String timeLabel;
  final String dateGroup;
  final String fullDateTime;
  final int amount;
  final bool isIncome;
  final String category;
  final String cardName;
  final String cardLastFour;
  final int adminFee;
  final String referenceNo;
  final IconData icon;
  final String? avatarUrl;
  final String? avatarInitials;
  final SpendingBucket spendingBucket;

  String get formattedSignedAmount {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${BankCardModel.formatRupiah(amount)}';
  }

  String get cardSourceLabel => '$cardName •••• $cardLastFour';

  String get mutasiSubtitle => '$timeLabel • •••• $cardLastFour';

  String get adminFeeFormatted =>
      adminFee == 0 ? 'Gratis (Rp 0)' : BankCardModel.formatRupiah(adminFee);

  static const List<TransactionModel> sampleTransactions = [
    TransactionModel(
      id: 'tx_001',
      title: 'Kopi Kenangan QRIS',
      homeSubtitle: 'Hari Ini • 10:24',
      timeLabel: '10:24',
      dateGroup: 'HARI INI • 11 DES',
      fullDateTime: '11 Des 2026 • 10:24 WIB',
      amount: 28000,
      isIncome: false,
      category: 'QRIS',
      cardName: 'BACA Debit',
      cardLastFour: '6678',
      adminFee: 0,
      referenceNo: 'BC261211102489',
      icon: PhosphorIconsRegular.coffee,
      spendingBucket: SpendingBucket.foodCoffee,
    ),
    TransactionModel(
      id: 'tx_002',
      title: 'Transfer Masuk • Budi S.',
      homeSubtitle: 'Kemarin • 18:05',
      timeLabel: '18:05',
      dateGroup: 'KEMARIN • 10 DES',
      fullDateTime: '10 Des 2026 • 18:05 WIB',
      amount: 1250000,
      isIncome: true,
      category: 'TRANSFER',
      cardName: 'BACA Debit',
      cardLastFour: '6678',
      adminFee: 0,
      referenceNo: 'BC261210884120',
      icon: PhosphorIconsBold.arrowsLeftRight,
      avatarUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&crop=faces',
      avatarInitials: 'BS',
    ),
    TransactionModel(
      id: 'tx_003',
      title: 'Token Listrik PLN',
      homeSubtitle: '08 Des 2026 • 09:12',
      timeLabel: '09:12',
      dateGroup: '08 DES 2026',
      fullDateTime: '08 Des 2026 • 09:12 WIB',
      amount: 202500,
      isIncome: false,
      category: 'TAGIHAN',
      cardName: 'BACA Debit',
      cardLastFour: '6678',
      adminFee: 0,
      referenceNo: 'BC261208091244',
      icon: PhosphorIconsBold.lightning,
      spendingBucket: SpendingBucket.bills,
    ),
    TransactionModel(
      id: 'tx_004',
      title: 'Garuda Indonesia Travel',
      homeSubtitle: '06 Des 2026 • 14:40',
      timeLabel: '14:40',
      dateGroup: '06 DES 2026',
      fullDateTime: '06 Des 2026 • 14:40 WIB',
      amount: 1850000,
      isIncome: false,
      category: 'TRAVEL',
      cardName: 'BACA Platinum',
      cardLastFour: '4412',
      adminFee: 0,
      referenceNo: 'BC261206144019',
      icon: PhosphorIconsBold.airplaneTilt,
      spendingBucket: SpendingBucket.travelShopping,
    ),
    TransactionModel(
      id: 'tx_005',
      title: 'Bistro Dining QRIS',
      homeSubtitle: '05 Des 2026 • 19:30',
      timeLabel: '19:30',
      dateGroup: '05 DES 2026',
      fullDateTime: '05 Des 2026 • 19:30 WIB',
      amount: 490000,
      isIncome: false,
      category: 'QRIS',
      cardName: 'BACA Virtual',
      cardLastFour: '9031',
      adminFee: 0,
      referenceNo: 'BC261205193072',
      icon: PhosphorIconsBold.forkKnife,
      spendingBucket: SpendingBucket.foodCoffee,
    ),
    TransactionModel(
      id: 'tx_006',
      title: 'Tagihan Internet & Air',
      homeSubtitle: '03 Des 2026 • 11:15',
      timeLabel: '11:15',
      dateGroup: '03 DES 2026',
      fullDateTime: '03 Des 2026 • 11:15 WIB',
      amount: 1007500,
      isIncome: false,
      category: 'TAGIHAN',
      cardName: 'BACA Debit',
      cardLastFour: '6678',
      adminFee: 0,
      referenceNo: 'BC261203111566',
      icon: PhosphorIconsBold.receipt,
      spendingBucket: SpendingBucket.bills,
    ),
    TransactionModel(
      id: 'tx_007',
      title: 'Belanja Tokopedia',
      homeSubtitle: '02 Des 2026 • 20:08',
      timeLabel: '20:08',
      dateGroup: '02 DES 2026',
      fullDateTime: '02 Des 2026 • 20:08 WIB',
      amount: 742500,
      isIncome: false,
      category: 'BELANJA',
      cardName: 'BACA Platinum',
      cardLastFour: '4412',
      adminFee: 0,
      referenceNo: 'BC261202200831',
      icon: PhosphorIconsBold.shoppingBag,
      spendingBucket: SpendingBucket.travelShopping,
    ),
    TransactionModel(
      id: 'tx_008',
      title: 'Payroll • PT BACA Digital',
      homeSubtitle: '01 Des 2026 • 08:00',
      timeLabel: '08:00',
      dateGroup: '01 DES 2026',
      fullDateTime: '01 Des 2026 • 08:00 WIB',
      amount: 13500000,
      isIncome: true,
      category: 'TRANSFER',
      cardName: 'BACA Debit',
      cardLastFour: '6678',
      adminFee: 0,
      referenceNo: 'BC261201080001',
      icon: PhosphorIconsBold.arrowDownLeft,
    ),
  ];
}

class LifestylePrivilegeModel {
  const LifestylePrivilegeModel({
    required this.assetPath,
    required this.badgeLabel,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.title,
    required this.subtitle,
  });

  final String assetPath;
  final String badgeLabel;
  final Color badgeColor;
  final Color badgeTextColor;
  final String title;
  final String subtitle;

  static const List<LifestylePrivilegeModel> sampleItems = [
    LifestylePrivilegeModel(
      assetPath: 'assets/kebutuhan_gambar_konten/konten1.png',
      badgeLabel: 'QRIS DINING',
      badgeColor: Color(0xFF0EA5E9),
      badgeTextColor: Colors.white,
      title: 'Cashback 50% Kopi Favorit',
      subtitle: 'Bayar pakai BACA QRIS setiap pagi',
    ),
    LifestylePrivilegeModel(
      assetPath: 'assets/kebutuhan_gambar_konten/konten2.png',
      badgeLabel: 'BACA PLATINUM',
      badgeColor: Color(0xFFF5B82E),
      badgeTextColor: Color(0xFF0F172A),
      title: 'Akses Gratis Resort & Lounge',
      subtitle: 'Tunjukkan kartu BACA Platinum Anda',
    ),
    LifestylePrivilegeModel(
      assetPath: 'assets/kebutuhan_gambar_konten/konten3.png',
      badgeLabel: 'TRAVEL REWARD',
      badgeColor: Color(0xFF6366F1),
      badgeTextColor: Colors.white,
      title: 'Promo Liburan ke Jepang',
      subtitle: 'Nikmati kurs spesial & cicilan 0%',
    ),
    LifestylePrivilegeModel(
      assetPath: 'assets/kebutuhan_gambar_konten/konten4.png',
      badgeLabel: 'KPR BACA',
      badgeColor: Color(0xFF10B981),
      badgeTextColor: Colors.white,
      title: 'Bunga KPR Fix 3,99% p.a.',
      subtitle: 'Wujudkan hunian impian bersama BACA',
    ),
  ];
}

class BankCardModel {
  const BankCardModel({
    required this.assetPath,
    required this.cardName,
    required this.lastFourDigits,
    required this.validThru,
    required this.balanceAmount,
    required this.imageScale,
  });

  final String assetPath;
  final String cardName;
  final String lastFourDigits;
  final String validThru;
  final int balanceAmount;
  final double imageScale;

  String get balanceFormatted => formatRupiah(balanceAmount);

  static String formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

    

  static const List<BankCardModel> sampleCards = [
    BankCardModel(
      assetPath: 'assets/homepage/kartu1.png',
      cardName: 'BACA Debit',
      lastFourDigits: '6678',
      validThru: '05/29',
      balanceAmount: 25867400,
      imageScale: 1.75,
    ),
    BankCardModel(
      assetPath: 'assets/homepage/kartu2.png',
      cardName: 'BACA Platinum',
      lastFourDigits: '4412',
      validThru: '11/28',
      balanceAmount: 64150000,
      imageScale: 1.74,
    ),
    BankCardModel(
      assetPath: 'assets/homepage/kartu3.png',
      cardName: 'BACA Virtual',
      lastFourDigits: '9031',
      validThru: '08/30',
      balanceAmount: 8420500,
      imageScale: 1.56,
    ),
  ];
}

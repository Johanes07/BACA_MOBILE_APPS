import 'package:flutter_test/flutter_test.dart';

import 'package:baca_mobile/main.dart';

void main() {
  testWidgets('Login page transitions smoothly to HomePage on Masuk tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Nikmati nyamannya dunia BACA mobile'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Registrasi Sekarang'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.text('Transaksi Terakhir'), findsOneWidget);
  });
}

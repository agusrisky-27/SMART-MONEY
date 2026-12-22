import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_money/main.dart';
import 'package:smart_money/providers/finance_provider.dart';
import 'package:smart_money/screens/main_screen.dart';
import 'package:smart_money/screens/pin_lock_screen.dart';
import 'package:smart_money/screens/profile_screen.dart';

Future<void> ketik(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> bukaProfil(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(500, 2500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ChangeNotifierProvider(
    create: (_) => FinanceProvider(),
    child: const MaterialApp(home: ProfileScreen()),
  ));
  await tester.pumpAndSettle();
}

Future<void> isiPin(WidgetTester tester, String pin, String ulang) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'PIN baru'), pin);
  await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi PIN'), ulang);
  await tester.tap(find.text('Simpan PIN'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('PIN salah ditolak, PIN benar membuka aplikasi', (tester) async {
    SharedPreferences.setMockInitialValues({'pin_code': '1234'});
    await tester.pumpWidget(const SmartMoneyApp(isPinEnabled: true));

    await ketik(tester, '9999');
    expect(find.byType(PinLockScreen), findsOneWidget);
    expect(find.text('PIN salah, coba lagi'), findsOneWidget);

    await ketik(tester, '1234');
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(PinLockScreen), findsNothing);
  });

  testWidgets('Kunci baru aktif setelah PIN dibuat dan diulang sama', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await bukaProfil(tester);
    final prefs = await SharedPreferences.getInstance();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await isiPin(tester, '1234', '1235');
    expect(prefs.getString('pin_code'), isNull);
    expect(find.text('PIN tidak sama'), findsOneWidget);

    await isiPin(tester, '1234', '1234');
    expect(prefs.getString('pin_code'), '1234');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('Batal membuat PIN tidak mengaktifkan kunci', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await bukaProfil(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect((await SharedPreferences.getInstance()).getString('pin_code'), isNull);
  });
}

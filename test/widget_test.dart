import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:findit/app.dart';

void main() {
  testWidgets('FindIt Feed Screen, Search Bar, and Filter Chips smoke test', (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // 2. Verify that the App Bar title FindIt is displayed
    expect(find.text('FindIt'), findsOneWidget);

    // 3. Verify toggle tabs are present
    expect(find.text('Barang Hilang'), findsOneWidget);
    expect(find.text('Barang Ditemukan'), findsOneWidget);

    // 4. Verify Search Bar is present
    expect(find.byType(TextField), findsOneWidget);

    // 5. Verify Filter Chips are present
    expect(find.widgetWithText(ChoiceChip, 'Semua'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Elektronik'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Kartu/Dompet'), findsOneWidget);

    // 6. Test Searching
    await tester.enterText(find.byType(TextField), 'ktm');
    await tester.pumpAndSettle();

    // Results should match 'ktm'
    expect(find.textContaining('KTM'), findsWidgets);

    // 7. Test Empty Search (Case negative US02-AC2)
    await tester.enterText(find.byType(TextField), 'barangtidakada12345');
    await tester.pumpAndSettle();
    expect(find.text('Laporan tidak ditemukan'), findsOneWidget);
  });
}

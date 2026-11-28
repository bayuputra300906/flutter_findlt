import 'package:flutter_test/flutter_test.dart';
import 'package:findit/app.dart';

void main() {
  testWidgets('FindIt Feed Screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the App Bar title FindIt is displayed
    expect(find.text('FindIt'), findsOneWidget);

    // Verify toggle tabs are present
    expect(find.text('Barang Hilang'), findsOneWidget);
    expect(find.text('Barang Ditemukan'), findsOneWidget);
  });
}

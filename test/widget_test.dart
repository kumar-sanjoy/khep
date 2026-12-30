import 'package:flutter_test/flutter_test.dart';
import 'package:khep/main.dart';

void main() {
  testWidgets('khep app renders home dashboard', (tester) async {
    await tester.pumpWidget(const TuitionLedgerApp());
    expect(find.text('Total Outstanding'), findsOneWidget);
    expect(find.text('Rahim'), findsOneWidget);
  });
}

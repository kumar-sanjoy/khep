import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_ledger_ui/main.dart';

void main() {
  testWidgets('Tuition Ledger app renders home dashboard', (tester) async {
    await tester.pumpWidget(const TuitionLedgerApp());
    expect(find.text('Tuition Ledger'), findsOneWidget);
    expect(find.text('Total Outstanding'), findsOneWidget);
    expect(find.text('Rahim'), findsOneWidget);
  });
}

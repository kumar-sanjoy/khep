import 'package:flutter_test/flutter_test.dart';
import 'package:khep/core/ledger_controller.dart';

void main() {
  group('Student default time and upcoming reminders', () {
    test('student stores default class time', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final s = ledger.addStudent(
        name: 'Rahim',
        classAndSubjects: 'Class 10 · Physics',
        shortClass: 'Class 10 · Science',
        phone: '',
        institution: '',
        ratePerClass: 200,
        cycleClasses: 12,
        defaultTimeMinutes: 18 * 60 + 15,
      );
      expect(ledger.findStudent(s.id)!.defaultTimeMinutes, 1095);
    });

    test('scheduled class is a reminder and does not add due', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final s = ledger.addStudent(
        name: 'Rahim',
        classAndSubjects: 'Class 10 · Physics',
        shortClass: 'Class 10 · Science',
        phone: '',
        institution: '',
        ratePerClass: 200,
        cycleClasses: 12,
      );

      final scheduled = ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 12, 31, 16, 30),
        durationMinutes: 90,
        subject: 'Physics',
        scheduled: true,
      );

      expect(ledger.summaryFor(s.id).classesTaken, 0);
      expect(ledger.summaryFor(s.id).outstanding, 0);
      expect(ledger.scheduledClasses.map((c) => c.id), [scheduled.id]);

      ledger.markClassCompleted(scheduled.id);
      final summary = ledger.summaryFor(s.id);
      expect(summary.classesTaken, 1);
      expect(summary.totalEarned, 200);
      expect(summary.outstanding, 200);
      expect(ledger.scheduledClasses, isEmpty);
    });
  });
}

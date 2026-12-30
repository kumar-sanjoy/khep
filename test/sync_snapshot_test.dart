import 'package:flutter_test/flutter_test.dart';
import 'package:khep/core/ledger_controller.dart';

void main() {
  group('Sync snapshot and tombstones', () {
    test('export/apply roundtrip preserves records', () {
      final source = LedgerController(seedIfEmpty: false);
      final student = source.addStudent(
        name: 'Rahim',
        classAndSubjects: 'Class 10 · Physics',
        shortClass: 'Class 10',
        phone: '01700000000',
        institution: 'BUET',
        ratePerClass: 200,
      );
      source.recordClass(
        studentId: student.id,
        dateTime: DateTime(2026, 12, 1, 16),
        durationMinutes: 60,
        subject: 'Physics',
      );
      source.recordPayment(
        studentId: student.id,
        amount: 200,
        date: DateTime(2026, 12, 2),
        method: 'Cash',
      );

      final snapshot = source.exportSyncSnapshot();
      final target = LedgerController(seedIfEmpty: false);
      target.applySyncSnapshot(snapshot);

      expect(target.students.length, 1);
      expect(target.students.first.name, 'Rahim');
      expect(target.activeClasses.length, 1);
      expect(target.payments.length, 1);
      expect(target.settings.currencyCode, source.settings.currencyCode);
    });

    test('deleting a student creates tombstones kept in sync snapshot', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final student = ledger.addStudent(
        name: 'Karim',
        classAndSubjects: 'Class 9 · Math',
        shortClass: 'Class 9',
        phone: '',
        institution: '',
        ratePerClass: 200,
      );
      ledger.recordClass(
        studentId: student.id,
        dateTime: DateTime(2026, 12, 1, 16),
        durationMinutes: 60,
        subject: 'Math',
      );
      ledger.recordPayment(
        studentId: student.id,
        amount: 100,
        date: DateTime(2026, 12, 2),
        method: 'Cash',
      );

      ledger.deleteStudent(student.id);

      expect(ledger.students, isEmpty);
      expect(ledger.activeClasses, isEmpty);
      expect(ledger.payments, isEmpty);

      final snapshot = ledger.exportSyncSnapshot();
      final students = snapshot['students'] as Map<String, dynamic>;
      final classes = snapshot['classes'] as Map<String, dynamic>;
      final payments = snapshot['payments'] as Map<String, dynamic>;
      expect(students[student.id]['deleted'], true);
      expect(classes.values.every((c) => c['deleted'] == true), true);
      expect(payments.values.every((p) => p['deleted'] == true), true);

      // Applying the tombstoned snapshot on another device hides them too.
      final other = LedgerController(seedIfEmpty: false);
      other.applySyncSnapshot(snapshot);
      expect(other.students, isEmpty);
      expect(other.activeClasses, isEmpty);
      expect(other.payments, isEmpty);
    });
  });
}

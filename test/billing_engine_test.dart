import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_ledger_ui/core/ledger_controller.dart';

void main() {
  group('Tuition Ledger billing acceptance tests', () {
    test('12 classes x 200 = 2,400 earned', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final s = ledger.addStudent(
        name: 'Rahim',
        classAndSubjects: 'Class 10 · Physics',
        shortClass: 'Class 10 · Science',
        phone: '01700000000',
        institution: 'BUET',
        ratePerClass: 200,
        cycleClasses: 12,
      );

      for (var i = 0; i < 12; i++) {
        ledger.recordClass(
          studentId: s.id,
          dateTime: DateTime(2026, 12, i + 1, 16, 0),
          durationMinutes: 60,
          subject: 'Physics',
        );
      }

      final summary = ledger.summaryFor(s.id);
      expect(summary.classesTaken, 12);
      expect(summary.totalEarned, 2400);
      expect(summary.outstanding, 2400);
      expect(summary.advanceCredit, 0);
    });

    test('14 classes x 200 = 2,800 earned & 2,800 outstanding with no payment', () {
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

      for (var i = 0; i < 14; i++) {
        ledger.recordClass(
          studentId: s.id,
          dateTime: DateTime(2026, 12, i + 1, 16, 0),
          durationMinutes: 60,
          subject: 'Physics',
        );
      }

      final summary = ledger.summaryFor(s.id);
      expect(summary.classesTaken, 14);
      expect(summary.extraClasses, 2);
      expect(summary.totalEarned, 2800);
      expect(summary.outstanding, 2800);
    });

    test('14 classes, 2,000 paid = 800 outstanding and class count stays 14', () {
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

      for (var i = 0; i < 14; i++) {
        ledger.recordClass(
          studentId: s.id,
          dateTime: DateTime(2026, 12, i + 1, 16, 0),
          durationMinutes: 60,
          subject: 'Physics',
        );
      }

      ledger.recordPayment(
        studentId: s.id,
        amount: 2000,
        date: DateTime(2026, 12, 30),
        method: 'Cash',
        note: 'Partial payment',
      );

      final summary = ledger.summaryFor(s.id);
      expect(summary.classesTaken, 14);
      expect(summary.totalEarned, 2800);
      expect(summary.totalReceived, 2000);
      expect(summary.outstanding, 800);
      expect(summary.advanceCredit, 0);
    });

    test('14 classes, 3,000 paid = 2,800 earned, 3,000 received, 200 advance credit', () {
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

      for (var i = 0; i < 14; i++) {
        ledger.recordClass(
          studentId: s.id,
          dateTime: DateTime(2026, 12, i + 1, 16, 0),
          durationMinutes: 60,
          subject: 'Physics',
        );
      }

      ledger.recordPayment(
        studentId: s.id,
        amount: 3000,
        date: DateTime(2026, 12, 30),
        method: 'bKash',
      );

      final summary = ledger.summaryFor(s.id);
      expect(summary.totalEarned, 2800);
      expect(summary.totalReceived, 3000);
      expect(summary.outstanding, 0);
      expect(summary.advanceCredit, 200);
      expect(summary.classesTaken, 14);
    });

    test('New calendar month preserves unpaid balance', () {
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

      ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 11, 28, 16, 0),
        durationMinutes: 60,
        subject: 'Physics',
      );
      ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 12, 2, 16, 0),
        durationMinutes: 60,
        subject: 'Physics',
      );

      final summary = ledger.summaryFor(s.id);
      expect(summary.classesTaken, 2);
      expect(summary.totalEarned, 400);
      expect(summary.outstanding, 400);

      // Monthly report separates earned (class date) from collected (payment date)
      ledger.recordPayment(
        studentId: s.id,
        amount: 200,
        date: DateTime(2026, 12, 5),
        method: 'Cash',
      );
      final nov = ledger.reportForMonth(2026, 11);
      final dec = ledger.reportForMonth(2026, 12);
      expect(nov.totalEarned, 200);
      expect(nov.totalCollected, 0);
      expect(dec.totalEarned, 200);
      expect(dec.totalCollected, 200);
    });

    test('Rate change applies only to future classes', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final s = ledger.addStudent(
        name: 'Karim',
        classAndSubjects: 'Class 9 · Math',
        shortClass: 'Class 9 · Math',
        phone: '',
        institution: '',
        ratePerClass: 200,
        cycleClasses: 12,
      );

      ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 12, 1),
        durationMinutes: 60,
        subject: 'Math',
      );
      ledger.updateStudent(s.copyWith(ratePerClass: 300));
      ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 12, 3),
        durationMinutes: 60,
        subject: 'Math',
      );

      final summary = ledger.summaryFor(s.id);
      expect(summary.totalEarned, 500);
    });

    test('Payment reversal preserves history and restores outstanding balance', () {
      final ledger = LedgerController(seedIfEmpty: false);
      final s = ledger.addStudent(
        name: 'Sakib',
        classAndSubjects: 'Class 11 · Physics',
        shortClass: 'Class 11 · Physics',
        phone: '',
        institution: '',
        ratePerClass: 200,
        cycleClasses: 12,
      );

      ledger.recordClass(
        studentId: s.id,
        dateTime: DateTime(2026, 12, 1),
        durationMinutes: 60,
        subject: 'Physics',
      );
      final payment = ledger.recordPayment(
        studentId: s.id,
        amount: 200,
        date: DateTime(2026, 12, 2),
        method: 'Nagad',
      );
      expect(ledger.summaryFor(s.id).outstanding, 0);

      ledger.reversePayment(payment.id, note: 'Refunded');
      expect(ledger.paymentsForStudent(s.id).length, 2);
      expect(ledger.summaryFor(s.id).outstanding, 200);
    });
  });
}

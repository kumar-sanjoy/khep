import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'ledger_models.dart';

class LedgerController extends ChangeNotifier {
  final List<StudentRecord> _students = [];
  final List<ClassRecord> _classes = [];
  final List<PaymentRecord> _payments = [];
  final List<BillingCycleRecord> _cycles = [];
  AppSettings _settings = const AppSettings();
  int _idCounter = 1000;
  final String? _storagePath;
  int _syncIntervalMinutes = 15;
  DateTime? _lastSyncedAt;

  LedgerController({String? storagePath, bool seedIfEmpty = true})
      : _storagePath = storagePath {
    if (_storagePath != null) {
      final loaded = _loadFromFile(_storagePath);
      if (!loaded && seedIfEmpty) {
        _seedSampleData();
      }
    } else if (seedIfEmpty) {
      _seedSampleData();
    }
  }

  String _nextId(String prefix) {
    _idCounter++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  // Getters
  List<StudentRecord> get students =>
      List.unmodifiable(_students.where((s) => !s.deleted));
  List<StudentRecord> get activeStudents =>
      _students.where((s) => s.active && !s.deleted).toList(growable: false);
  List<ClassRecord> get allClasses => List.unmodifiable(_classes);
  List<ClassRecord> get activeClasses =>
      _classes.where((c) => !c.deleted).toList(growable: false);
  List<PaymentRecord> get payments =>
      List.unmodifiable(_payments.where((p) => !p.deleted));
  List<BillingCycleRecord> get cycles =>
      List.unmodifiable(_cycles.where((c) => !c.deleted));
  AppSettings get settings => _settings;
  int get syncIntervalMinutes => _syncIntervalMinutes;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  // Derived financial calculations — never stored independently.
  StudentLedgerSummary summaryFor(String studentId) {
    final student =
        _students.firstWhere((s) => s.id == studentId && !s.deleted);
    final studentClasses = _classes
        .where(
          (c) => c.studentId == studentId && !c.deleted && !c.scheduled,
        )
        .toList(growable: false);
    final totalEarned =
        studentClasses.fold<int>(0, (sum, c) => sum + c.rateAtTime);
    final totalReceived = _payments
        .where((p) => p.studentId == studentId && !p.deleted)
        .fold<int>(0, (sum, p) => sum + p.amount);
    final outstanding =
        totalEarned > totalReceived ? totalEarned - totalReceived : 0;
    final advanceCredit =
        totalReceived > totalEarned ? totalReceived - totalEarned : 0;

    return StudentLedgerSummary(
      student: student,
      classesTaken: studentClasses.length,
      totalEarned: totalEarned,
      totalReceived: totalReceived,
      outstanding: outstanding,
      advanceCredit: advanceCredit,
    );
  }

  int get totalOutstanding {
    var total = 0;
    for (final s in _students) {
      total += summaryFor(s.id).outstanding;
    }
    return total;
  }

  int get totalReceived {
    var total = 0;
    for (final p in _payments) {
      if (!p.deleted) total += p.amount;
    }
    return total;
  }

  int get totalAdvanceCredit {
    var total = 0;
    for (final s in _students) {
      total += summaryFor(s.id).advanceCredit;
    }
    return total;
  }

  MonthlyReport reportForMonth(int year, int month) {
    final monthClasses = _classes.where(
      (c) =>
          !c.deleted &&
          !c.scheduled &&
          c.dateTime.year == year &&
          c.dateTime.month == month,
    );
    final earned = monthClasses.fold<int>(0, (sum, c) => sum + c.rateAtTime);
    final collected = _payments
        .where(
            (p) => !p.deleted && p.date.year == year && p.date.month == month)
        .fold<int>(0, (sum, p) => sum + p.amount);

    return MonthlyReport(
      year: year,
      month: month,
      totalEarned: earned,
      totalCollected: collected,
      classesCount: monthClasses.length,
    );
  }

  List<ClassRecord> classesForStudent(String studentId) {
    final list =
        _classes.where((c) => c.studentId == studentId && !c.deleted).toList();
    list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  /// Upcoming/scheduled reminder classes across all students, soonest first.
  List<ClassRecord> get scheduledClasses {
    final list = _classes.where((c) => !c.deleted && c.scheduled).toList();
    list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  List<PaymentRecord> paymentsForStudent(String studentId) {
    final list =
        _payments.where((p) => p.studentId == studentId && !p.deleted).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<ClassRecord> classesForMonth(int year, int month) {
    final list = _classes
        .where(
          (c) =>
              !c.deleted &&
              !c.scheduled &&
              c.dateTime.year == year &&
              c.dateTime.month == month,
        )
        .toList();
    list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  List<PaymentRecord> paymentsForMonth(int year, int month) {
    final list = _payments
        .where(
            (p) => !p.deleted && p.date.year == year && p.date.month == month)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  StudentRecord? findStudent(String id) {
    for (final s in _students) {
      if (s.id == id && !s.deleted) return s;
    }
    return null;
  }

  BillingCycleRecord _activeCycleFor(StudentRecord student, DateTime date) {
    for (final c in _cycles.reversed) {
      if (c.studentId == student.id && !c.settled && !c.deleted) return c;
    }
    final created = BillingCycleRecord(
      id: _nextId('cyc'),
      studentId: student.id,
      startDate: date,
      cycleLimit: student.cycleClasses,
      updatedAt: DateTime.now(),
    );
    _cycles.add(created);
    return created;
  }

  // Student CRUD
  StudentRecord addStudent({
    required String name,
    required String classAndSubjects,
    required String shortClass,
    required String phone,
    required String institution,
    required int ratePerClass,
    int? cycleClasses,
    int? defaultTimeMinutes,
    String? defaultSubject,
    String notes = '',
  }) {
    final student = StudentRecord(
      id: _nextId('stu'),
      name: name.trim(),
      classAndSubjects: classAndSubjects.trim(),
      shortClass: shortClass.trim().isNotEmpty
          ? shortClass.trim()
          : classAndSubjects.trim(),
      phone: phone.trim(),
      institution: institution.trim(),
      ratePerClass: ratePerClass,
      cycleClasses: cycleClasses ?? _settings.defaultCycleClasses,
      defaultTimeMinutes: defaultTimeMinutes ?? 990,
      defaultSubject: (defaultSubject ?? '').trim().isEmpty
          ? 'Physics'
          : defaultSubject!.trim(),
      notes: notes.trim(),
      colorIndex: _students.length,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _students.add(student);
    _cycles.add(BillingCycleRecord(
      id: _nextId('cyc'),
      studentId: student.id,
      startDate: student.createdAt,
      cycleLimit: student.cycleClasses,
      updatedAt: DateTime.now(),
    ));
    _persist();
    notifyListeners();
    return student;
  }

  void updateStudent(StudentRecord updated) {
    final idx = _students.indexWhere((s) => s.id == updated.id);
    if (idx == -1) return;
    _students[idx] = updated.copyWith(updatedAt: DateTime.now());
    _persist();
    notifyListeners();
  }

  void toggleStudentActive(String studentId, bool active) {
    final student = findStudent(studentId);
    if (student == null) return;
    updateStudent(student.copyWith(active: active));
  }

  void deleteStudent(String studentId) {
    final now = DateTime.now();
    final idx = _students.indexWhere((s) => s.id == studentId);
    if (idx != -1) {
      _students[idx] = _students[idx].copyWith(deleted: true, updatedAt: now);
    }
    for (var i = 0; i < _classes.length; i++) {
      if (_classes[i].studentId == studentId && !_classes[i].deleted) {
        _classes[i] = _classes[i].copyWith(deleted: true, updatedAt: now);
      }
    }
    for (var i = 0; i < _payments.length; i++) {
      if (_payments[i].studentId == studentId && !_payments[i].deleted) {
        _payments[i] = _payments[i].copyWith(deleted: true, updatedAt: now);
      }
    }
    for (var i = 0; i < _cycles.length; i++) {
      if (_cycles[i].studentId == studentId && !_cycles[i].deleted) {
        _cycles[i] = _cycles[i].copyWith(deleted: true, updatedAt: now);
      }
    }
    _persist();
    notifyListeners();
  }

  // Class CRUD (preserves historical rate & soft-deletes for audit safety)
  ClassRecord recordClass({
    required String studentId,
    required DateTime dateTime,
    required int durationMinutes,
    required String subject,
    String notes = '',
    bool scheduled = false,
  }) {
    final student = _students.firstWhere((s) => s.id == studentId);
    final cycle = _activeCycleFor(student, dateTime);
    final record = ClassRecord(
      id: _nextId('cls'),
      studentId: studentId,
      dateTime: dateTime,
      durationMinutes: durationMinutes,
      subject: subject,
      notes: notes,
      rateAtTime: student.ratePerClass,
      billingCycleId: cycle.id,
      scheduled: scheduled,
      updatedAt: DateTime.now(),
    );
    _classes.add(record);
    _persist();
    notifyListeners();
    return record;
  }

  void updateClassRecord(ClassRecord updated) {
    final idx = _classes.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _classes[idx] = updated.copyWith(updatedAt: DateTime.now());
    _persist();
    notifyListeners();
  }

  void deleteClassRecord(String classId) {
    final idx = _classes.indexWhere((c) => c.id == classId);
    if (idx == -1) return;
    _classes[idx] = _classes[idx].copyWith(deleted: true);
    _persist();
    notifyListeners();
  }

  /// Confirms a scheduled reminder as an actually completed class.
  void markClassCompleted(String classId) {
    final idx = _classes.indexWhere((c) => c.id == classId);
    if (idx == -1) return;
    final record = _classes[idx];
    final student = findStudent(record.studentId);
    _classes[idx] = record.copyWith(
      scheduled: false,
      rateAtTime: student?.ratePerClass ?? record.rateAtTime,
      updatedAt: DateTime.now(),
    );
    _persist();
    notifyListeners();
  }

  // Payment recording & reversals (never deletes payment records)
  PaymentRecord recordPayment({
    required String studentId,
    required int amount,
    required DateTime date,
    required String method,
    String note = '',
    String reference = '',
  }) {
    final payment = PaymentRecord(
      id: _nextId('pay'),
      studentId: studentId,
      amount: amount,
      date: date,
      method: method,
      note: note,
      reference: reference,
      updatedAt: DateTime.now(),
    );
    _payments.add(payment);

    // If fully settled, mark active cycle as settled and open next cycle.
    // Extra classes are never discarded because earned/class counts are computed from ClassRecord rows.
    final summary = summaryFor(studentId);
    if (summary.outstanding == 0) {
      final activeIdx = _cycles.lastIndexWhere(
        (c) => c.studentId == studentId && !c.settled,
      );
      if (activeIdx != -1) {
        _cycles[activeIdx] = _cycles[activeIdx].copyWith(
          settled: true,
          settledDate: date,
        );
        _cycles.add(BillingCycleRecord(
          id: _nextId('cyc'),
          studentId: studentId,
          startDate: date,
          cycleLimit: summary.student.cycleClasses,
          updatedAt: DateTime.now(),
        ));
      }
    }

    _persist();
    notifyListeners();
    return payment;
  }

  PaymentRecord reversePayment(String paymentId, {String note = 'Reversal'}) {
    final original = _payments.firstWhere((p) => p.id == paymentId);
    final reversal = PaymentRecord(
      id: _nextId('rev'),
      studentId: original.studentId,
      amount: -original.amount.abs(),
      date: DateTime.now(),
      method: original.method,
      note: note,
      reference: 'REV-${original.id}',
      isReversal: true,
      reversesPaymentId: original.id,
      updatedAt: DateTime.now(),
    );
    _payments.add(reversal);
    _persist();
    notifyListeners();
    return reversal;
  }

  // Settings
  void updateSettings(AppSettings updated) {
    _settings = updated.copyWith(updatedAt: DateTime.now());
    _persist();
    notifyListeners();
  }

  void setSyncIntervalMinutes(int minutes) {
    if (minutes < 1) return;
    _syncIntervalMinutes = minutes;
    _persist();
    notifyListeners();
  }

  void markSynced(DateTime at) {
    _lastSyncedAt = at;
    _persist();
    notifyListeners();
  }

  /// Full snapshot (including tombstones) used by cloud sync.
  Map<String, dynamic> exportSyncSnapshot() => {
        'students': {for (final s in _students) s.id: s.toJson()},
        'classes': {for (final c in _classes) c.id: c.toJson()},
        'payments': {for (final p in _payments) p.id: p.toJson()},
        'cycles': {for (final c in _cycles) c.id: c.toJson()},
        'settings': _settings.toJson(),
      };

  void applySyncSnapshot(Map<String, dynamic> data) {
    Map<String, dynamic> asMap(dynamic v) {
      if (v is Map<String, dynamic>) return v;
      if (v is Map) return v.map((k, val) => MapEntry(k.toString(), val));
      return <String, dynamic>{};
    }

    final studentMap = asMap(data['students']);
    final classMap = asMap(data['classes']);
    final paymentMap = asMap(data['payments']);
    final cycleMap = asMap(data['cycles']);

    final newStudents =
        studentMap.values.map((e) => StudentRecord.fromJson(asMap(e))).toList();
    final newClasses =
        classMap.values.map((e) => ClassRecord.fromJson(asMap(e))).toList();
    final newPayments =
        paymentMap.values.map((e) => PaymentRecord.fromJson(asMap(e))).toList();
    final newCycles = cycleMap.values
        .map((e) => BillingCycleRecord.fromJson(asMap(e)))
        .toList();
    final settingsRaw = data['settings'];
    final newSettings = settingsRaw is Map
        ? AppSettings.fromJson(asMap(settingsRaw))
        : _settings;

    _students
      ..clear()
      ..addAll(newStudents);
    _cycles
      ..clear()
      ..addAll(newCycles);
    _classes
      ..clear()
      ..addAll(newClasses);
    _payments
      ..clear()
      ..addAll(newPayments);
    _settings = newSettings;
    _persist();
    notifyListeners();
  }

  // JSON Backup / Restore
  String exportBackupJson() {
    _settings = _settings.copyWith(
      lastBackupAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'students': _students.map((s) => s.toJson()).toList(),
      'cycles': _cycles.map((c) => c.toJson()).toList(),
      'classes': _classes.map((c) => c.toJson()).toList(),
      'payments': _payments.map((p) => p.toJson()).toList(),
    };
    _persist();
    notifyListeners();
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  void restoreBackupJson(String jsonString) {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final newStudents = (data['students'] as List<dynamic>? ?? [])
        .map((e) => StudentRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    final newCycles = (data['cycles'] as List<dynamic>? ?? [])
        .map((e) => BillingCycleRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    final newClasses = (data['classes'] as List<dynamic>? ?? [])
        .map((e) => ClassRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    final newPayments = (data['payments'] as List<dynamic>? ?? [])
        .map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    final newSettings = data['settings'] is Map<String, dynamic>
        ? AppSettings.fromJson(data['settings'] as Map<String, dynamic>)
        : _settings;

    _students
      ..clear()
      ..addAll(newStudents);
    _cycles
      ..clear()
      ..addAll(newCycles);
    _classes
      ..clear()
      ..addAll(newClasses);
    _payments
      ..clear()
      ..addAll(newPayments);
    _settings = newSettings;
    _persist();
    notifyListeners();
  }

  bool _loadFromFile(String path) {
    try {
      final file = File(path);
      if (!file.existsSync()) return false;
      final content = file.readAsStringSync();
      if (content.trim().isEmpty) return false;
      final data = jsonDecode(content);
      if (data is Map<String, dynamic>) {
        _syncIntervalMinutes =
            (data['syncIntervalMinutes'] as num?)?.toInt() ?? 15;
        _lastSyncedAt = data['lastSyncedAt'] != null
            ? DateTime.tryParse(data['lastSyncedAt'] as String)
            : null;
      }
      restoreBackupJson(content);
      return true;
    } catch (_) {
      return false;
    }
  }

  void _persist() {
    if (_storagePath == null) return;
    try {
      final file = File(_storagePath);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      final payload = {
        'version': 1,
        'settings': _settings.toJson(),
        'students': _students.map((s) => s.toJson()).toList(),
        'cycles': _cycles.map((c) => c.toJson()).toList(),
        'classes': _classes.map((c) => c.toJson()).toList(),
        'payments': _payments.map((p) => p.toJson()).toList(),
        'syncIntervalMinutes': _syncIntervalMinutes,
        'lastSyncedAt': _lastSyncedAt?.toIso8601String(),
      };
      file.writeAsStringSync(jsonEncode(payload));
    } catch (_) {
      // Non-fatal in environments without writable filesystem.
    }
  }

  void _seedSampleData() {
    final rahim = StudentRecord(
      id: 'stu_rahim',
      name: 'Rahim',
      classAndSubjects: 'Class 10 · Physics, Chemistry',
      shortClass: 'Class 10 · Science',
      phone: '01XXXXXXXXX',
      institution: 'BUET',
      ratePerClass: 200,
      cycleClasses: 12,
      colorIndex: 0,
      createdAt: DateTime(2026, 11, 15),
    );
    final karim = StudentRecord(
      id: 'stu_karim',
      name: 'Karim',
      classAndSubjects: 'Class 9 · Mathematics',
      shortClass: 'Class 9 · Mathematics',
      phone: '017XXXXXXXX',
      institution: 'Notre Dame',
      ratePerClass: 200,
      cycleClasses: 12,
      colorIndex: 1,
      createdAt: DateTime(2026, 12, 1),
    );
    final sakib = StudentRecord(
      id: 'stu_sakib',
      name: 'Sakib',
      classAndSubjects: 'Class 11 · Physics',
      shortClass: 'Class 11 · Physics',
      phone: '018XXXXXXXX',
      institution: 'Dhaka College',
      ratePerClass: 200,
      cycleClasses: 12,
      colorIndex: 2,
      createdAt: DateTime(2026, 12, 5),
    );

    _students.addAll([rahim, karim, sakib]);
    _cycles.addAll([
      BillingCycleRecord(
        id: 'cyc_rahim_1',
        studentId: rahim.id,
        startDate: DateTime(2026, 11, 15),
        cycleLimit: 12,
      ),
      BillingCycleRecord(
        id: 'cyc_karim_1',
        studentId: karim.id,
        startDate: DateTime(2026, 12, 1),
        cycleLimit: 12,
      ),
      BillingCycleRecord(
        id: 'cyc_sakib_1',
        studentId: sakib.id,
        startDate: DateTime(2026, 12, 5),
        cycleLimit: 12,
      ),
    ]);

    // Rahim: 14 classes * 200 = 2,800 earned, 0 paid -> 2,800 due
    for (var i = 0; i < 14; i++) {
      _classes.add(ClassRecord(
        id: 'cls_rahim_$i',
        studentId: rahim.id,
        dateTime: DateTime(2026, 12, 30 - (i * 2), 16, 30),
        durationMinutes: 90,
        subject: i.isEven ? 'Physics' : 'Chemistry',
        notes: i == 0 ? 'Electromagnetism, exercise solve' : 'Regular class',
        rateAtTime: 200,
        billingCycleId: 'cyc_rahim_1',
      ));
    }

    // Karim: 8 classes * 200 = 1,600 earned, 1,600 paid -> Paid
    for (var i = 0; i < 8; i++) {
      _classes.add(ClassRecord(
        id: 'cls_karim_$i',
        studentId: karim.id,
        dateTime: DateTime(2026, 12, 29 - (i * 3), 17, 0),
        durationMinutes: 60,
        subject: 'Mathematics',
        notes: 'Algebra & geometry',
        rateAtTime: 200,
        billingCycleId: 'cyc_karim_1',
      ));
    }
    _payments.add(PaymentRecord(
      id: 'pay_karim_1',
      studentId: karim.id,
      amount: 1600,
      date: DateTime(2026, 12, 25),
      method: 'bKash',
      note: 'Full payment',
      reference: 'BK-20261225-01',
    ));

    // Sakib: 6 classes * 200 = 1,200 earned, 0 paid -> 1,200 due
    for (var i = 0; i < 6; i++) {
      _classes.add(ClassRecord(
        id: 'cls_sakib_$i',
        studentId: sakib.id,
        dateTime: DateTime(2026, 12, 28 - (i * 4), 18, 0),
        durationMinutes: 90,
        subject: 'Physics',
        notes: 'Mechanics problem solving',
        rateAtTime: 200,
        billingCycleId: 'cyc_sakib_1',
      ));
    }
  }
}

String formatCurrencyAmount(int amount) {
  final negative = amount < 0;
  final s = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final posFromRight = s.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(s[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

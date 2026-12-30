import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StudentRecord {
  final String id;
  final String name;
  final String classAndSubjects;
  final String shortClass;
  final String phone;
  final String institution;
  final int ratePerClass;
  final int cycleClasses;
  final int defaultTimeMinutes;
  final String defaultSubject;
  final bool active;
  final String notes;
  final int colorIndex;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;

  const StudentRecord({
    required this.id,
    required this.name,
    required this.classAndSubjects,
    required this.shortClass,
    required this.phone,
    required this.institution,
    required this.ratePerClass,
    required this.cycleClasses,
    this.defaultTimeMinutes = 990,
    this.defaultSubject = 'Physics',
    this.active = true,
    this.notes = '',
    this.colorIndex = 0,
    required this.createdAt,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? createdAt;

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

  Color get avatarBg {
    switch (colorIndex % 3) {
      case 0:
        return AppColors.redLight;
      case 1:
        return AppColors.greenLight;
      default:
        return AppColors.purpleLight;
    }
  }

  Color get avatarText {
    switch (colorIndex % 3) {
      case 0:
        return AppColors.red;
      case 1:
        return AppColors.green;
      default:
        return AppColors.purple;
    }
  }

  StudentRecord copyWith({
    String? name,
    String? classAndSubjects,
    String? shortClass,
    String? phone,
    String? institution,
    int? ratePerClass,
    int? cycleClasses,
    int? defaultTimeMinutes,
    String? defaultSubject,
    bool? active,
    String? notes,
    int? colorIndex,
    bool? deleted,
    DateTime? updatedAt,
  }) {
    return StudentRecord(
      id: id,
      name: name ?? this.name,
      classAndSubjects: classAndSubjects ?? this.classAndSubjects,
      shortClass: shortClass ?? this.shortClass,
      phone: phone ?? this.phone,
      institution: institution ?? this.institution,
      ratePerClass: ratePerClass ?? this.ratePerClass,
      cycleClasses: cycleClasses ?? this.cycleClasses,
      defaultTimeMinutes: defaultTimeMinutes ?? this.defaultTimeMinutes,
      defaultSubject: defaultSubject ?? this.defaultSubject,
      active: active ?? this.active,
      notes: notes ?? this.notes,
      colorIndex: colorIndex ?? this.colorIndex,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'classAndSubjects': classAndSubjects,
        'shortClass': shortClass,
        'phone': phone,
        'institution': institution,
        'ratePerClass': ratePerClass,
        'cycleClasses': cycleClasses,
        'defaultTimeMinutes': defaultTimeMinutes,
        'defaultSubject': defaultSubject,
        'active': active,
        'notes': notes,
        'colorIndex': colorIndex,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory StudentRecord.fromJson(Map<String, dynamic> json) => StudentRecord(
        id: json['id'] as String,
        name: json['name'] as String,
        classAndSubjects: json['classAndSubjects'] as String? ?? '',
        shortClass: json['shortClass'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        institution: json['institution'] as String? ?? '',
        ratePerClass: (json['ratePerClass'] as num?)?.toInt() ?? 200,
        cycleClasses: (json['cycleClasses'] as num?)?.toInt() ?? 12,
        defaultTimeMinutes:
            (json['defaultTimeMinutes'] as num?)?.toInt() ?? 990,
        defaultSubject: json['defaultSubject'] as String? ?? 'Physics',
        active: json['active'] as bool? ?? true,
        notes: json['notes'] as String? ?? '',
        colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime(2026, 12, 1),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
        deleted: json['deleted'] as bool? ?? false,
      );
}

class ClassRecord {
  final String id;
  final String studentId;
  final DateTime dateTime;
  final int durationMinutes;
  final String subject;
  final String notes;

  /// Historical rate captured when the class was recorded.
  /// Changing the student's rate later never mutates past class earnings.
  final int rateAtTime;
  final String billingCycleId;

  /// Scheduled/upcoming reminder class: excluded from due and earnings until completed.
  final bool scheduled;
  final bool deleted;
  final DateTime updatedAt;

  const ClassRecord({
    required this.id,
    required this.studentId,
    required this.dateTime,
    this.durationMinutes = 90,
    required this.subject,
    this.notes = '',
    required this.rateAtTime,
    required this.billingCycleId,
    this.scheduled = false,
    this.deleted = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? dateTime;

  ClassRecord copyWith({
    DateTime? dateTime,
    int? durationMinutes,
    String? subject,
    String? notes,
    int? rateAtTime,
    String? billingCycleId,
    bool? scheduled,
    bool? deleted,
    DateTime? updatedAt,
  }) {
    return ClassRecord(
      id: id,
      studentId: studentId,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      subject: subject ?? this.subject,
      notes: notes ?? this.notes,
      rateAtTime: rateAtTime ?? this.rateAtTime,
      billingCycleId: billingCycleId ?? this.billingCycleId,
      scheduled: scheduled ?? this.scheduled,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'dateTime': dateTime.toIso8601String(),
        'durationMinutes': durationMinutes,
        'subject': subject,
        'notes': notes,
        'rateAtTime': rateAtTime,
        'billingCycleId': billingCycleId,
        'scheduled': scheduled,
        'deleted': deleted,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ClassRecord.fromJson(Map<String, dynamic> json) => ClassRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 90,
        subject: json['subject'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        rateAtTime: (json['rateAtTime'] as num?)?.toInt() ?? 200,
        billingCycleId: json['billingCycleId'] as String? ?? 'cycle_default',
        scheduled: json['scheduled'] as bool? ?? false,
        deleted: json['deleted'] as bool? ?? false,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class PaymentRecord {
  final String id;
  final String studentId;

  /// Positive for received payments, negative for reversals/refunds.
  final int amount;
  final DateTime date;
  final String method;
  final String note;
  final String reference;
  final bool isReversal;
  final String? reversesPaymentId;
  final DateTime updatedAt;
  final bool deleted;

  const PaymentRecord({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.date,
    required this.method,
    this.note = '',
    this.reference = '',
    this.isReversal = false,
    this.reversesPaymentId,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? date;

  PaymentRecord copyWith({
    int? amount,
    String? note,
    bool? deleted,
    DateTime? updatedAt,
  }) =>
      PaymentRecord(
        id: id,
        studentId: studentId,
        amount: amount ?? this.amount,
        date: date,
        method: method,
        note: note ?? this.note,
        reference: reference,
        isReversal: isReversal,
        reversesPaymentId: reversesPaymentId,
        updatedAt: updatedAt ?? DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'amount': amount,
        'date': date.toIso8601String(),
        'method': method,
        'note': note,
        'reference': reference,
        'isReversal': isReversal,
        'reversesPaymentId': reversesPaymentId,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        amount: (json['amount'] as num).toInt(),
        date: DateTime.parse(json['date'] as String),
        method: json['method'] as String? ?? 'Cash',
        note: json['note'] as String? ?? '',
        reference: json['reference'] as String? ?? '',
        isReversal: json['isReversal'] as bool? ?? false,
        reversesPaymentId: json['reversesPaymentId'] as String?,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
        deleted: json['deleted'] as bool? ?? false,
      );
}

class BillingCycleRecord {
  final String id;
  final String studentId;
  final DateTime startDate;
  final DateTime? settledDate;
  final int cycleLimit;
  final bool settled;
  final bool deleted;
  final DateTime updatedAt;

  const BillingCycleRecord({
    required this.id,
    required this.studentId,
    required this.startDate,
    this.settledDate,
    required this.cycleLimit,
    this.settled = false,
    this.deleted = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? startDate;

  BillingCycleRecord copyWith({
    DateTime? settledDate,
    bool? settled,
    bool? deleted,
    DateTime? updatedAt,
  }) =>
      BillingCycleRecord(
        id: id,
        studentId: studentId,
        startDate: startDate,
        settledDate: settledDate ?? this.settledDate,
        cycleLimit: cycleLimit,
        settled: settled ?? this.settled,
        deleted: deleted ?? this.deleted,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'startDate': startDate.toIso8601String(),
        'settledDate': settledDate?.toIso8601String(),
        'cycleLimit': cycleLimit,
        'settled': settled,
        'deleted': deleted,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BillingCycleRecord.fromJson(Map<String, dynamic> json) =>
      BillingCycleRecord(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        settledDate: json['settledDate'] != null
            ? DateTime.tryParse(json['settledDate'] as String)
            : null,
        cycleLimit: (json['cycleLimit'] as num?)?.toInt() ?? 12,
        settled: json['settled'] as bool? ?? false,
        deleted: json['deleted'] as bool? ?? false,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class AppSettings {
  final int defaultCycleClasses;
  final String cyclePolicy;
  final String currencySymbol;
  final String currencyCode;
  final bool dailyReminders;
  final String whatsappTemplate;
  final DateTime? lastBackupAt;
  final DateTime? updatedAt;

  const AppSettings({
    this.defaultCycleClasses = 12,
    this.cyclePolicy = 'Carry over extra',
    this.currencySymbol = '৳',
    this.currencyCode = 'BDT',
    this.dailyReminders = true,
    this.whatsappTemplate =
        'Hi {name}, your tuition fee of {currency}{due} is pending for {classes} classes. Thank you!',
    this.lastBackupAt,
    this.updatedAt,
  });

  AppSettings copyWith({
    int? defaultCycleClasses,
    String? cyclePolicy,
    String? currencySymbol,
    String? currencyCode,
    bool? dailyReminders,
    String? whatsappTemplate,
    DateTime? lastBackupAt,
    DateTime? updatedAt,
  }) =>
      AppSettings(
        defaultCycleClasses: defaultCycleClasses ?? this.defaultCycleClasses,
        cyclePolicy: cyclePolicy ?? this.cyclePolicy,
        currencySymbol: currencySymbol ?? this.currencySymbol,
        currencyCode: currencyCode ?? this.currencyCode,
        dailyReminders: dailyReminders ?? this.dailyReminders,
        whatsappTemplate: whatsappTemplate ?? this.whatsappTemplate,
        lastBackupAt: lastBackupAt ?? this.lastBackupAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'defaultCycleClasses': defaultCycleClasses,
        'cyclePolicy': cyclePolicy,
        'currencySymbol': currencySymbol,
        'currencyCode': currencyCode,
        'dailyReminders': dailyReminders,
        'whatsappTemplate': whatsappTemplate,
        'lastBackupAt': lastBackupAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        defaultCycleClasses:
            (json['defaultCycleClasses'] as num?)?.toInt() ?? 12,
        cyclePolicy: json['cyclePolicy'] as String? ?? 'Carry over extra',
        currencySymbol: json['currencySymbol'] as String? ?? '৳',
        currencyCode: json['currencyCode'] as String? ?? 'BDT',
        dailyReminders: json['dailyReminders'] as bool? ?? true,
        whatsappTemplate: json['whatsappTemplate'] as String? ??
            'Hi {name}, your tuition fee of {currency}{due} is pending for {classes} classes. Thank you!',
        lastBackupAt: json['lastBackupAt'] != null
            ? DateTime.tryParse(json['lastBackupAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String)
            : null,
      );
}

class StudentLedgerSummary {
  final StudentRecord student;
  final int classesTaken;
  final int totalEarned;
  final int totalReceived;
  final int outstanding;
  final int advanceCredit;

  const StudentLedgerSummary({
    required this.student,
    required this.classesTaken,
    required this.totalEarned,
    required this.totalReceived,
    required this.outstanding,
    required this.advanceCredit,
  });

  bool get isPaid => outstanding <= 0;
  int get extraClasses => classesTaken > student.cycleClasses
      ? classesTaken - student.cycleClasses
      : 0;

  Color get progressColor {
    if (isPaid) return AppColors.green;
    if (outstanding >= 2000 || classesTaken >= student.cycleClasses) {
      return AppColors.red;
    }
    return AppColors.orange;
  }
}

class MonthlyReport {
  final int year;
  final int month;
  final int totalEarned;
  final int totalCollected;
  final int classesCount;

  const MonthlyReport({
    required this.year,
    required this.month,
    required this.totalEarned,
    required this.totalCollected,
    required this.classesCount,
  });

  int get outstanding =>
      totalEarned > totalCollected ? totalEarned - totalCollected : 0;
  double get receivedRatio =>
      totalEarned > 0 ? (totalCollected / totalEarned).clamp(0.0, 1.0) : 0.0;
}

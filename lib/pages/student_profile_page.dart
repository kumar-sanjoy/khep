import 'package:flutter/material.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_models.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';
import '../widgets/default_time_picker_field.dart';
import '../widgets/default_subject_field.dart';
import 'record_class_page.dart';
import 'record_payment_page.dart';

class StudentProfilePage extends StatefulWidget {
  final String studentId;

  const StudentProfilePage({super.key, required this.studentId});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  int _bottomTab = 0;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _formatDate(DateTime d) =>
      '${d.day} ${_monthNames[d.month - 1]} ${d.year}';

  void _openRecordPayment(StudentLedgerSummary summary) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecordPaymentSheet(summary: summary),
    );
  }

  void _openEditStudentDialog(LedgerController ledger, StudentRecord s) {
    final nameCtrl = TextEditingController(text: s.name);
    final subjectsCtrl = TextEditingController(text: s.classAndSubjects);
    final phoneCtrl = TextEditingController(text: s.phone);
    final instCtrl = TextEditingController(text: s.institution);
    final rateCtrl = TextEditingController(text: '${s.ratePerClass}');
    final cycleCtrl = TextEditingController(text: '${s.cycleClasses}');
    final notesCtrl = TextEditingController(text: s.notes);
    var defaultMinutes = s.defaultTimeMinutes;
    var defaultSubject = s.defaultSubject;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: subjectsCtrl,
                decoration:
                    const InputDecoration(labelText: 'Class & Subjects'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: instCtrl,
                decoration: const InputDecoration(labelText: 'Institution'),
              ),
              TextField(
                controller: rateCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rate per class (applies to future classes)',
                ),
              ),
              TextField(
                controller: cycleCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cycle Classes'),
              ),
              const SizedBox(height: 10),
              DefaultTimePickerField(
                initialMinutes: defaultMinutes,
                onChanged: (v) => defaultMinutes = v,
              ),
              const SizedBox(height: 10),
              DefaultSubjectField(
                initialSubject: defaultSubject,
                onChanged: (v) => defaultSubject = v,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final rate = int.tryParse(rateCtrl.text.trim()) ?? s.ratePerClass;
              final cycle =
                  int.tryParse(cycleCtrl.text.trim()) ?? s.cycleClasses;
              ledger.updateStudent(s.copyWith(
                name: nameCtrl.text.trim().isEmpty
                    ? s.name
                    : nameCtrl.text.trim(),
                classAndSubjects: subjectsCtrl.text.trim(),
                shortClass: subjectsCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                institution: instCtrl.text.trim(),
                ratePerClass: rate > 0 ? rate : s.ratePerClass,
                cycleClasses: cycle > 0 ? cycle : s.cycleClasses,
                defaultTimeMinutes: defaultMinutes,
                defaultSubject: defaultSubject,
                notes: notesCtrl.text.trim(),
              ));
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final currency = ledger.settings.currencySymbol;
    final summary = ledger.summaryFor(widget.studentId);
    final s = summary.student;
    final progress = (summary.classesTaken / s.cycleClasses).clamp(0.0, 1.0);
    final classes = ledger.classesForStudent(s.id);
    final payments = ledger.paymentsForStudent(s.id);

    return PopScope(
      canPop: _bottomTab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _bottomTab != 0) {
          setState(() => _bottomTab = 0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: Column(
          children: [
            WaveHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _openEditStudentDialog(ledger, s),
                        icon: const Icon(Icons.edit_outlined,
                            color: Colors.white, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 14),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert,
                            color: Colors.white, size: 22),
                        padding: EdgeInsets.zero,
                        onSelected: (value) {
                          if (value == 'toggle_active') {
                            ledger.toggleStudentActive(s.id, !s.active);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'toggle_active',
                            child: Text(s.active
                                ? 'Mark as Inactive'
                                : 'Mark as Active'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        child: Text(
                          s.initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  s.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                if (!summary.isPaid)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.red,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.error_outline,
                                            color: Colors.white, size: 14),
                                        SizedBox(width: 4),
                                        Text(
                                          'Due',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.green,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      summary.advanceCredit > 0
                                          ? 'Credit $currency${formatCurrencyAmount(summary.advanceCredit)}'
                                          : 'Paid',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              s.shortClass,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '$currency ${formatCurrencyAmount(summary.outstanding)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Outstanding Payment',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeaderMetricBox(
                          icon: Icons.calendar_today_rounded,
                          iconColor: const Color(0xFF64B5F6),
                          value: '${summary.classesTaken}',
                          label: 'Classes Taken',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HeaderMetricBox(
                          icon: Icons.monetization_on_rounded,
                          iconColor: const Color(0xFFFFC857),
                          value:
                              '$currency ${formatCurrencyAmount(summary.totalEarned)}',
                          label: 'Total Earned',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _bottomTab == 0
                  ? _buildOverviewTab(
                      ledger: ledger,
                      currency: currency,
                      summary: summary,
                      progress: progress,
                      classes: classes,
                      payments: payments,
                    )
                  : _bottomTab == 1
                      ? _buildClassesTab(ledger, currency, classes)
                      : _buildPaymentsTab(ledger, currency, payments),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _bottomTab,
          onTap: (i) => setState(() => _bottomTab = i),
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.textSecondary,
          backgroundColor: Colors.white,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'Overview'),
            BottomNavigationBarItem(
                icon: Icon(Icons.access_time), label: 'Classes'),
            BottomNavigationBarItem(
                icon: Icon(Icons.credit_card), label: 'Payments'),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab({
    required LedgerController ledger,
    required String currency,
    required StudentLedgerSummary summary,
    required double progress,
    required List<ClassRecord> classes,
    required List<PaymentRecord> payments,
  }) {
    final s = summary.student;
    final completedClasses =
        classes.where((c) => !c.scheduled).toList(growable: false);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      children: [
        // Phone & Institution card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.phone, color: AppColors.primaryBlue, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Phone',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.5)),
                    Text(s.phone.isEmpty ? 'Not set' : s.phone,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5)),
                  ],
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.divider),
              const SizedBox(width: 14),
              const Icon(Icons.account_balance,
                  color: AppColors.primaryBlue, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Institution',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.5)),
                    Text(s.institution.isEmpty ? 'Not set' : s.institution,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (classes.any((c) => c.scheduled))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_outlined,
                      color: AppColors.orange, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: classes
                          .where((c) => c.scheduled)
                          .take(3)
                          .map((c) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 1),
                                child: Text(
                                  'Upcoming: ${_formatDate(c.dateTime)} · ${formatMinutesAsClock(c.dateTime.hour * 60 + c.dateTime.minute)} · ${c.subject}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),

        // Billing Progress card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Billing Progress',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${summary.classesTaken} / ${s.cycleClasses} classes',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (summary.extraClasses > 0)
                        Text(
                          '${summary.extraClasses} extra',
                          style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation(summary.progressColor),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rate per class: $currency${s.ratePerClass} · Received: $currency${formatCurrencyAmount(summary.totalReceived)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Recent Activity
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _bottomTab = 1),
              child: const Text(
                'View All →',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (completedClasses.isNotEmpty)
          _ActivityTile(
            icon: Icons.check_circle,
            iconBg: AppColors.greenLight,
            iconColor: AppColors.green,
            title: 'Class Completed',
            subtitle:
                '${_formatDate(completedClasses.first.dateTime)} · ${completedClasses.first.subject}',
            amount: '$currency${completedClasses.first.rateAtTime}',
            amountColor: AppColors.textPrimary,
          ),
        if (payments.isNotEmpty)
          _ActivityTile(
            icon: payments.first.isReversal
                ? Icons.undo
                : Icons.account_balance_wallet,
            iconBg: payments.first.isReversal
                ? AppColors.redLight
                : AppColors.infoBg,
            iconColor: payments.first.isReversal
                ? AppColors.red
                : AppColors.primaryBlue,
            title: payments.first.isReversal
                ? 'Payment Reversed'
                : 'Payment Received',
            subtitle:
                '${_formatDate(payments.first.date)} · ${payments.first.method}',
            amount:
                '${payments.first.amount >= 0 ? '+' : ''}$currency${formatCurrencyAmount(payments.first.amount)}',
            amountColor:
                payments.first.amount >= 0 ? AppColors.green : AppColors.red,
          ),
        if (completedClasses.length > 1)
          _ActivityTile(
            icon: Icons.check_circle,
            iconBg: AppColors.greenLight,
            iconColor: AppColors.green,
            title: 'Class Completed',
            subtitle:
                '${_formatDate(completedClasses[1].dateTime)} · ${completedClasses[1].subject}',
            amount: '$currency${completedClasses[1].rateAtTime}',
            amountColor: AppColors.textPrimary,
          ),
        const SizedBox(height: 14),

        // Action Buttons
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RecordClassPage(summary: summary),
                ),
              );
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Add Class',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _openRecordPayment(summary),
            icon: const Icon(Icons.payments_outlined,
                color: AppColors.primaryBlue),
            label: const Text(
              'Record Payment',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.infoBorder, width: 1.5),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDeleteClass(LedgerController ledger, ClassRecord c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.scheduled ? 'Delete Reminder?' : 'Delete Class?'),
        content: Text(
          c.scheduled
              ? 'Remove this upcoming reminder for ${c.subject}?'
              : 'Remove the ${c.subject} class on ${_formatDate(c.dateTime)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ledger.deleteClassRecord(c.id);
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildClassesTab(
    LedgerController ledger,
    String currency,
    List<ClassRecord> classes,
  ) {
    if (classes.isEmpty) {
      return const Center(
        child: Text(
          'No classes recorded yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (_, idx) {
        final c = classes[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.greenLight,
                child:
                    Icon(Icons.check_circle, color: AppColors.green, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.subject,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      '${c.scheduled ? 'Upcoming · ' : ''}${_formatDate(c.dateTime)} · ${c.durationMinutes} min',
                      style: TextStyle(
                          color: c.scheduled
                              ? AppColors.orange
                              : AppColors.textSecondary,
                          fontSize: 12),
                    ),
                    if (c.notes.isNotEmpty)
                      Text(
                        c.notes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.5),
                      ),
                  ],
                ),
              ),
              if (c.scheduled)
                const Text(
                  'Reminder',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                )
              else
                Text(
                  '$currency${c.rateAtTime}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14),
                ),
              if (c.scheduled)
                IconButton(
                  tooltip: 'Mark as completed',
                  icon: const Icon(Icons.check_circle_outline,
                      size: 19, color: AppColors.green),
                  onPressed: () => ledger.markClassCompleted(c.id),
                ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 19, color: AppColors.textSecondary),
                onPressed: () => _confirmDeleteClass(ledger, c),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentsTab(
    LedgerController ledger,
    String currency,
    List<PaymentRecord> payments,
  ) {
    if (payments.isEmpty) {
      return const Center(
        child: Text(
          'No payments recorded yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: payments.length,
      itemBuilder: (_, idx) {
        final p = payments[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    p.isReversal ? AppColors.redLight : AppColors.infoBg,
                child: Icon(
                  p.isReversal ? Icons.undo : Icons.account_balance_wallet,
                  color: p.isReversal ? AppColors.red : AppColors.primaryBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.isReversal ? 'Reversal · ${p.method}' : p.method,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      '${_formatDate(p.date)}${p.note.isNotEmpty ? ' · ${p.note}' : ''}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                '${p.amount >= 0 ? '+' : ''}$currency${formatCurrencyAmount(p.amount)}',
                style: TextStyle(
                  color: p.amount >= 0 ? AppColors.green : AppColors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (!p.isReversal)
                IconButton(
                  tooltip: 'Reverse payment',
                  icon: const Icon(Icons.undo,
                      size: 19, color: AppColors.textSecondary),
                  onPressed: () => ledger.reversePayment(p.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderMetricBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _HeaderMetricBox({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  const _ActivityTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: iconBg,
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
            ),
          ),
        ],
      ),
    );
  }
}

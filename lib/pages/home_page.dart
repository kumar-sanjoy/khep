import 'package:flutter/material.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_models.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';
import '../widgets/default_time_picker_field.dart';
import '../widgets/default_subject_field.dart';
import 'student_profile_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onOpenSettings;

  const HomePage({super.key, this.onOpenSettings});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showSearch = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddStudentSheet(LedgerController ledger) {
    final nameCtrl = TextEditingController();
    final subjectsCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '200');
    final cycleCtrl =
        TextEditingController(text: '${ledger.settings.defaultCycleClasses}');
    var defaultMinutes = 16 * 60 + 30;
    var defaultSubject = 'Physics';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Container(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottomInset),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Student',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Student Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subjectsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Class & Subjects (e.g. Class 10 · Physics)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: rateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Rate (${ledger.settings.currencySymbol})',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: cycleCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cycle Classes',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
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
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: instCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Institution',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;
                      final rate = int.tryParse(rateCtrl.text.trim()) ?? 200;
                      final cycle = int.tryParse(cycleCtrl.text.trim()) ??
                          ledger.settings.defaultCycleClasses;
                      final subj = subjectsCtrl.text.trim();
                      ledger.addStudent(
                        name: name,
                        classAndSubjects:
                            subj.isEmpty ? 'General Tuition' : subj,
                        shortClass: subj.isEmpty ? 'General Tuition' : subj,
                        phone: phoneCtrl.text.trim(),
                        institution: instCtrl.text.trim(),
                        ratePerClass: rate > 0 ? rate : 200,
                        cycleClasses: cycle > 0 ? cycle : 12,
                        defaultTimeMinutes: defaultMinutes,
                        defaultSubject: defaultSubject,
                      );
                      Navigator.of(ctx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Save Student',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openEditStudentDialog(LedgerController ledger, StudentRecord s) {
    final nameCtrl = TextEditingController(text: s.name);
    final subjectsCtrl = TextEditingController(text: s.classAndSubjects);
    final phoneCtrl = TextEditingController(text: s.phone);
    final instCtrl = TextEditingController(text: s.institution);
    final rateCtrl = TextEditingController(text: '${s.ratePerClass}');
    final cycleCtrl = TextEditingController(text: '${s.cycleClasses}');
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
                    labelText: 'Rate per class (future classes)'),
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

  void _showStudentActionsSheet(LedgerController ledger, StudentRecord s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            ListTile(
              leading:
                  const Icon(Icons.edit_outlined, color: AppColors.primaryBlue),
              title: const Text('Edit Student'),
              onTap: () {
                Navigator.of(ctx).pop();
                _openEditStudentDialog(ledger, s);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.red),
              title: const Text(
                'Delete Student',
                style: TextStyle(color: AppColors.red),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                showDialog(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    title: const Text('Delete Student?'),
                    content: Text(
                      'This will remove ${s.name} and their records from khep.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dCtx).pop(),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          ledger.deleteStudent(s.id);
                          Navigator.of(dCtx).pop();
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
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final currency = ledger.settings.currencySymbol;
    final totalOutstanding = ledger.totalOutstanding;
    final totalReceived = ledger.totalReceived;
    final activeCount = ledger.activeStudents.length;
    final reminders = ledger.scheduledClasses;

    final filteredStudents = ledger.students.where((s) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.classAndSubjects.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          WaveHeader(
            bottomRadius: 24,
            contentHeight: 88,
            child: Row(
              children: [
                Expanded(
                  child: _GlassStatCard(
                    icon: Icons.account_balance_wallet_rounded,
                    iconBg: const Color(0xFFE08A3C),
                    label: 'Total Outstanding',
                    value:
                        '$currency ${formatCurrencyAmount(totalOutstanding)}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GlassStatCard(
                    icon: Icons.check_circle_rounded,
                    iconBg: AppColors.green,
                    label: 'Total Received',
                    value: '$currency ${formatCurrencyAmount(totalReceived)}',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                if (reminders.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 19,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Upcoming Reminders',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orangeLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${reminders.length}',
                          style: const TextStyle(
                            color: AppColors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...reminders.take(5).map((c) {
                    final student = ledger.findStudent(c.studentId);
                    if (student == null) return const SizedBox.shrink();
                    final d = c.dateTime;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => StudentProfilePage(
                                  studentId: student.id,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: AppColors.orangeLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.alarm,
                                    size: 18,
                                    color: AppColors.orange,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${student.name} · ${c.subject}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${d.day}/${d.month}/${d.year} · ${formatMinutesAsClock(d.hour * 60 + d.minute)}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    const Text(
                      'Students',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.greenLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$activeCount active',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) {
                            _searchQuery = '';
                            _searchController.clear();
                          }
                        });
                      },
                      child: Icon(
                        _showSearch ? Icons.close : Icons.search_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                if (_showSearch) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'Search students...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ...filteredStudents.map(
                  (student) {
                    final summary = ledger.summaryFor(student.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StudentCard(
                        summary: summary,
                        currency: currency,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  StudentProfilePage(studentId: student.id),
                            ),
                          );
                        },
                        onLongPress: () =>
                            _showStudentActionsSheet(ledger, student),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _openAddStudentSheet(ledger),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Add Student',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final String value;

  const _GlassStatCard({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final StudentLedgerSummary summary;
  final String currency;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _StudentCard({
    required this.summary,
    required this.currency,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final student = summary.student;
    final progress =
        (summary.classesTaken / student.cycleClasses).clamp(0.0, 1.0);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: student.avatarBg,
                child: Text(
                  student.initial,
                  style: TextStyle(
                    color: student.avatarText,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            student.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: summary.isPaid
                                ? AppColors.greenLight
                                : (summary.outstanding >= 2000
                                    ? AppColors.redLight
                                    : AppColors.orangeLight),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            summary.isPaid
                                ? 'Paid'
                                : '$currency ${formatCurrencyAmount(summary.outstanding)} due',
                            style: TextStyle(
                              color: summary.isPaid
                                  ? AppColors.green
                                  : (summary.outstanding >= 2000
                                      ? AppColors.red
                                      : AppColors.orange),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            student.classAndSubjects,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Text(
                          '${summary.classesTaken} / ${student.cycleClasses} classes',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: AppColors.divider,
                        valueColor:
                            AlwaysStoppedAnimation(summary.progressColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

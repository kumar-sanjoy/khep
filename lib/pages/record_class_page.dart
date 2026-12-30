import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/ledger_models.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';
import '../widgets/default_time_picker_field.dart';

class RecordClassPage extends StatefulWidget {
  final StudentLedgerSummary summary;

  const RecordClassPage({super.key, required this.summary});

  @override
  State<RecordClassPage> createState() => _RecordClassPageState();
}

class _RecordClassPageState extends State<RecordClassPage> {
  // Date state
  late DateTime _displayedMonth;
  late DateTime _selectedDate;
  late final DateTime _todayRef;
  final Set<DateTime> _batchDates = {};

  // Time state (initialized from student's default class time)
  int _hour12 = 4; // 1..12
  int _minute = 30; // 0..59
  bool _isPm = true;
  int _durationMinutes = 90; // 60, 90, 120
  bool _saveAsUpcoming = false;

  // Class Details state
  String _selectedSubject = 'Physics';
  final List<String> _subjects = [
    'Physics',
    'Chemistry',
    'Math',
    'Admission',
    'Mathematics',
    'Biology',
    'Higher Math',
  ];
  final TextEditingController _topicsController = TextEditingController();

  int _bottomNavIndex = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _todayRef = DateTime(now.year, now.month, now.day);
    _selectedDate = _todayRef;
    _displayedMonth = DateTime(now.year, now.month, 1);
    final defaultMinutes =
        widget.summary.student.defaultTimeMinutes.clamp(0, 23 * 60 + 59);
    final h24 = defaultMinutes ~/ 60;
    _isPm = h24 >= 12;
    _hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
    _minute = defaultMinutes % 60;
    final defaultSubject = widget.summary.student.defaultSubject.trim();
    if (defaultSubject.isNotEmpty) {
      _selectedSubject = defaultSubject;
      if (!_subjects.contains(defaultSubject)) {
        _subjects.insert(0, defaultSubject);
      }
    }
  }

  @override
  void dispose() {
    _topicsController.dispose();
    super.dispose();
  }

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

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _formatFullDate(DateTime d) {
    final wd = _weekdayNames[d.weekday - 1];
    final mon = _shortMonths[d.month - 1];
    return '$wd, ${d.day} $mon ${d.year}';
  }

  int get _startTotalMinutes {
    final h24 = (_hour12 % 12) + (_isPm ? 12 : 0);
    return h24 * 60 + _minute;
  }

  String _formatMinutesAsTime(int totalMinutes) {
    final wrapped = totalMinutes % (24 * 60);
    final h24 = wrapped ~/ 60;
    final m = wrapped % 60;
    final pm = h24 >= 12;
    final h12 = (h24 % 12 == 0) ? 12 : (h24 % 12);
    final hh = h12.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');
    return '$hh:$mm ${pm ? 'PM' : 'AM'}';
  }

  String get _durationLabel {
    final h = _durationMinutes ~/ 60;
    final m = _durationMinutes % 60;
    if (m == 0) return '${h}h 00m';
    return '${h}h ${m}m';
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
        1,
      );
    });
  }

  void _updateTimeFromClockOffset(Offset localPos, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 6);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    // Snap to 15-minute increments on the 12-hour dial (48 steps)
    final totalQuarterHours = ((angle / (2 * math.pi)) * 48).round() % 48;
    final hours = totalQuarterHours ~/ 4;
    final mins = (totalQuarterHours % 4) * 15;

    setState(() {
      _hour12 = hours == 0 ? 12 : hours;
      _minute = mins;
    });
  }

  String _formatAmount(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  void _editTimeValueDialog({required bool isHour}) {
    final initial = isHour
        ? _hour12.toString().padLeft(2, '0')
        : _minute.toString().padLeft(2, '0');
    final ctrl = TextEditingController(text: initial)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: initial.length,
      );

    void applyValue() {
      final text = ctrl.text.trim();
      if (text.isEmpty) return;
      final v = int.tryParse(text);
      if (v == null) return;
      setState(() {
        if (isHour && v >= 1 && v <= 12) {
          _hour12 = v;
        } else if (!isHour && v >= 0 && v <= 59) {
          _minute = v;
        }
      });
    }

    showDialog(
      context: context,
      builder: (ctx) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ctrl.text.isNotEmpty) {
            ctrl.selection = TextSelection(
              baseOffset: 0,
              extentOffset: ctrl.text.length,
            );
          }
        });
        return AlertDialog(
          title: Text(isHour ? 'Enter Hour (1–12)' : 'Enter Minute (0–59)'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            maxLength: 2,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            onSubmitted: (_) {
              applyValue();
              Navigator.of(ctx).pop();
            },
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              counterText: '',
              hintText: '00',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                applyValue();
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Set'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDigitalWheelPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 150,
            child: GestureDetector(
              onTap: () => _editTimeValueDialog(isHour: true),
              child: ListWheelScrollView.useDelegate(
                key: ValueKey('hour_$_hour12'),
                controller:
                    FixedExtentScrollController(initialItem: _hour12 - 1),
                itemExtent: 48,
                physics: const _AdaptiveWheelScrollPhysics(),
                perspective: 0.003,
                diameterRatio: 1.5,
                onSelectedItemChanged: (idx) {
                  setState(() => _hour12 = idx + 1);
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: 12,
                  builder: (_, idx) {
                    final val = idx + 1;
                    final selected = val == _hour12;
                    return Center(
                      child: Text(
                        val.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: selected ? 34 : 22,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected
                              ? AppColors.primaryBlue
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const Text(
            ':',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(
            width: 72,
            height: 150,
            child: GestureDetector(
              onTap: () => _editTimeValueDialog(isHour: false),
              child: ListWheelScrollView.useDelegate(
                key: ValueKey('min_$_minute'),
                controller: FixedExtentScrollController(initialItem: _minute),
                itemExtent: 48,
                physics: const _AdaptiveWheelScrollPhysics(),
                perspective: 0.003,
                diameterRatio: 1.5,
                onSelectedItemChanged: (idx) {
                  setState(() => _minute = idx);
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: 60,
                  builder: (_, idx) {
                    final selected = idx == _minute;
                    return Center(
                      child: Text(
                        idx.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: selected ? 34 : 22,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected
                              ? AppColors.primaryBlue
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AmPmButton(
                label: 'AM',
                selected: !_isPm,
                onTap: () => setState(() => _isPm = false),
              ),
              const SizedBox(height: 6),
              _AmPmButton(
                label: 'PM',
                selected: _isPm,
                onTap: () => setState(() => _isPm = true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final currency = ledger.settings.currencySymbol;
    final s = widget.summary.student;
    final dueAmount = widget.summary.outstanding;
    final classesTaken = widget.summary.classesTaken;
    final startTimeStr = _formatMinutesAsTime(_startTotalMinutes);
    final endTimeStr =
        _formatMinutesAsTime(_startTotalMinutes + _durationMinutes);
    final yesterdayRef = _todayRef.subtract(const Duration(days: 1));
    final studentClasses =
        ledger.activeClasses.where((c) => c.studentId == s.id).toList();
    final classDates = studentClasses
        .where((c) => !c.scheduled)
        .map((c) => DateTime(
              c.dateTime.year,
              c.dateTime.month,
              c.dateTime.day,
            ))
        .toSet();
    final scheduledDates = studentClasses
        .where((c) => c.scheduled)
        .map((c) => DateTime(
              c.dateTime.year,
              c.dateTime.month,
              c.dateTime.day,
            ))
        .toSet();

    return Scaffold(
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
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Record Class',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.more_vert, color: Colors.white, size: 22),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0xFFEA7A72),
                      child: Text(
                        s.initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.shortClass,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Due: $currency${_formatAmount(dueAmount)} · $classesTaken Classes Taken',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                // 1. Class Date Card
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 19,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Class Date',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22, color: AppColors.divider),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => _changeMonth(-1),
                            icon: const Icon(
                              Icons.chevron_left,
                              color: AppColors.textSecondary,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => _changeMonth(1),
                            icon: const Icon(
                              Icons.chevron_right,
                              color: AppColors.textSecondary,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildCalendarGrid(
                        classDates: classDates,
                        scheduledDates: scheduledDates,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _CalendarLegendDot(
                            color: AppColors.green,
                            label: 'Taken',
                          ),
                          const SizedBox(width: 14),
                          const _CalendarLegendDot(
                            color: AppColors.orange,
                            label: 'Upcoming',
                          ),
                          const Spacer(),
                          const Text(
                            'Long-press to select multiple dates',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (_batchDates.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.infoBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${_batchDates.length} dates selected',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () =>
                                    setState(() => _batchDates.clear()),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                ),
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Divider(height: 22, color: AppColors.divider),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _batchDates.isNotEmpty
                                  ? '${_batchDates.length} dates selected'
                                  : _formatFullDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          _QuickPillChip(
                            label: 'Today',
                            selected: _isSameDay(_selectedDate, _todayRef),
                            onTap: () => setState(() {
                              _selectedDate = _todayRef;
                              _displayedMonth = DateTime(
                                _todayRef.year,
                                _todayRef.month,
                                1,
                              );
                            }),
                          ),
                          const SizedBox(width: 6),
                          _QuickPillChip(
                            label: 'Yesterday',
                            selected: _isSameDay(_selectedDate, yesterdayRef),
                            onTap: () => setState(() {
                              _selectedDate = yesterdayRef;
                              _displayedMonth = DateTime(
                                yesterdayRef.year,
                                yesterdayRef.month,
                                1,
                              );
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Class Time Card (Alarm Clock Dial)
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.alarm,
                            size: 19,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Class Time',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            startTimeStr,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22, color: AppColors.divider),
                      DefaultTimePickerField(
                        initialMinutes: _startTotalMinutes,
                        label: 'Class time',
                        onChanged: (v) {
                          final h24 = v ~/ 60;
                          setState(() {
                            _isPm = h24 >= 12;
                            _hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
                            _minute = v % 60;
                          });
                        },
                      ),
                      const Divider(height: 22, color: AppColors.divider),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$startTimeStr – $endTimeStr',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Duration: $_durationLabel',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _QuickPillChip(
                            label: '1 hour',
                            selected: _durationMinutes == 60,
                            onTap: () => setState(() => _durationMinutes = 60),
                          ),
                          const SizedBox(width: 5),
                          _QuickPillChip(
                            label: '1.5 hours',
                            selected: _durationMinutes == 90,
                            onTap: () => setState(() => _durationMinutes = 90),
                          ),
                          const SizedBox(width: 5),
                          _QuickPillChip(
                            label: '2 hours',
                            selected: _durationMinutes == 120,
                            onTap: () => setState(() => _durationMinutes = 120),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Class Details Card
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Class Details',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSubject,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textSecondary,
                            ),
                            items: _subjects
                                .map(
                                  (subj) => DropdownMenuItem(
                                    value: subj,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.science_outlined,
                                          size: 19,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          subj,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedSubject = v);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _topicsController,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Topics covered...',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.divider),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.divider),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Upcoming reminder toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color:
                        _saveAsUpcoming ? AppColors.orangeLight : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _saveAsUpcoming
                          ? AppColors.orange
                          : AppColors.divider,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        size: 19,
                        color: _saveAsUpcoming
                            ? AppColors.orange
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upcoming class / reminder',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              "Won't add to due until completed",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _saveAsUpcoming,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.orange,
                        onChanged: (v) => setState(() => _saveAsUpcoming = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Save Button
                Builder(
                  builder: (_) {
                    final dates = _batchDates.isNotEmpty
                        ? (_batchDates.toList()..sort())
                        : <DateTime>[_selectedDate];
                    final count = dates.length;
                    final h24 = (_hour12 % 12) + (_isPm ? 12 : 0);
                    final String label;
                    if (_saveAsUpcoming) {
                      label = count > 1
                          ? 'Schedule $count Reminders'
                          : 'Schedule Reminder';
                    } else {
                      label = count > 1 ? 'Save $count Classes' : 'Save Class';
                    }
                    return SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          for (final d in dates) {
                            final classDateTime = DateTime(
                              d.year,
                              d.month,
                              d.day,
                              h24,
                              _minute,
                            );
                            ledger.recordClass(
                              studentId: s.id,
                              dateTime: classDateTime,
                              durationMinutes: _durationMinutes,
                              subject: _selectedSubject,
                              notes: _topicsController.text.trim(),
                              scheduled: _saveAsUpcoming,
                            );
                          }
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _saveAsUpcoming
                                    ? '$count reminder${count > 1 ? 's' : ''} scheduled for ${s.name} ($_selectedSubject · $startTimeStr)'
                                    : 'Class${count > 1 ? 'es' : ''} recorded for ${s.name} ($count × $_selectedSubject · $startTimeStr)',
                              ),
                            ),
                          );
                        },
                        icon: Icon(
                          _saveAsUpcoming
                              ? Icons.notifications_active_outlined
                              : Icons.check_circle_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                        label: Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _saveAsUpcoming
                              ? AppColors.orange
                              : AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (i) {
          setState(() => _bottomNavIndex = i);
          if (i == 0) Navigator.of(context).pop();
        },
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textSecondary,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.access_time), label: 'History'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }

  void _toggleBatchDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (_batchDates.contains(normalized)) {
      _batchDates.remove(normalized);
    } else {
      _batchDates.add(normalized);
    }
    _selectedDate = normalized;
  }

  Widget _buildCalendarGrid({
    required Set<DateTime> classDates,
    required Set<DateTime> scheduledDates,
  }) {
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1; // Monday = 1 -> 0 blanks
    final totalCells = leadingBlanks + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: [
        Row(
          children: weekdays
              .map(
                (w) => Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        for (int r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                for (int c = 0; c < 7; c++)
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final cellIndex = r * 7 + c;
                        final dayNum = cellIndex - leadingBlanks + 1;
                        if (dayNum < 1 || dayNum > daysInMonth) {
                          return const SizedBox(height: 32);
                        }
                        final date = DateTime(
                          _displayedMonth.year,
                          _displayedMonth.month,
                          dayNum,
                        );
                        final isPrimary = _isSameDay(date, _selectedDate);
                        final isBatch = _batchDates.contains(date);
                        final hasClass = classDates.contains(date);
                        final hasScheduled = scheduledDates.contains(date);
                        final isHighlighted = isPrimary || isBatch;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (_batchDates.isNotEmpty) {
                                _toggleBatchDate(date);
                              } else {
                                _selectedDate = date;
                              }
                            });
                          },
                          onLongPress: () {
                            setState(() => _toggleBatchDate(date));
                          },
                          child: Container(
                            height: 32,
                            alignment: Alignment.center,
                            decoration: isHighlighted
                                ? const BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    shape: BoxShape.circle,
                                  )
                                : hasClass
                                    ? const BoxDecoration(
                                        color: AppColors.greenLight,
                                        shape: BoxShape.circle,
                                      )
                                    : hasScheduled
                                        ? BoxDecoration(
                                            color: AppColors.orangeLight,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.orange,
                                              width: 1.2,
                                            ),
                                          )
                                        : null,
                            child: Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight:
                                    isHighlighted || hasClass || hasScheduled
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                color: isHighlighted
                                    ? Colors.white
                                    : hasClass
                                        ? AppColors.green
                                        : hasScheduled
                                            ? AppColors.orange
                                            : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CalendarLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _CalendarLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _QuickPillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QuickPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.infoBg : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.infoBorder : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primaryBlue : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AmPmButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AmPmButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AlarmClockPainter extends CustomPainter {
  final int hour12;
  final int minute;
  final int durationMinutes;

  _AlarmClockPainter({
    required this.hour12,
    required this.minute,
    required this.durationMinutes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final outerRadius = size.width * 0.41;
    final innerRadius = outerRadius - 6;

    final outlinePaint = Paint()
      ..color = const Color(0xFF4A5B73)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final metalFill = Paint()
      ..color = const Color(0xFFDDE5F0)
      ..style = PaintingStyle.fill;

    // 1. Two feet at bottom
    final leftFoot = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(
            center.dx - outerRadius * 0.62, center.dy + outerRadius * 0.88),
        width: 11,
        height: 22,
      ),
      const Radius.circular(5),
    );
    final rightFoot = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(
            center.dx + outerRadius * 0.62, center.dy + outerRadius * 0.88),
        width: 11,
        height: 22,
      ),
      const Radius.circular(5),
    );

    canvas.save();
    canvas.translate(
        center.dx - outerRadius * 0.62, center.dy + outerRadius * 0.88);
    canvas.rotate(0.45);
    canvas.translate(
        -(center.dx - outerRadius * 0.62), -(center.dy + outerRadius * 0.88));
    canvas.drawRRect(leftFoot, metalFill);
    canvas.drawRRect(leftFoot, outlinePaint);
    canvas.restore();

    canvas.save();
    canvas.translate(
        center.dx + outerRadius * 0.62, center.dy + outerRadius * 0.88);
    canvas.rotate(-0.45);
    canvas.translate(
        -(center.dx + outerRadius * 0.62), -(center.dy + outerRadius * 0.88));
    canvas.drawRRect(rightFoot, metalFill);
    canvas.drawRRect(rightFoot, outlinePaint);
    canvas.restore();

    // 2. Top alarm button
    final stemRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - outerRadius - 6),
      width: 6,
      height: 12,
    );
    canvas.drawRect(stemRect, metalFill);
    canvas.drawRect(stemRect, outlinePaint);

    final topCap = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - outerRadius - 13),
        width: 18,
        height: 7,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(topCap, metalFill);
    canvas.drawRRect(topCap, outlinePaint);

    // 3. Twin bells
    void drawBell(double angle) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final bellRect = Rect.fromCenter(
        center: Offset(0, -outerRadius - 4),
        width: 44,
        height: 28,
      );
      final path = Path()
        ..addArc(bellRect, math.pi, math.pi)
        ..close();
      canvas.drawPath(path, metalFill);
      canvas.drawPath(path, outlinePaint);
      canvas.restore();
    }

    drawBell(-0.68);
    drawBell(0.68);

    // 4. Outer metallic bezel & white dial face
    canvas.drawCircle(center, outerRadius, metalFill);
    canvas.drawCircle(center, outerRadius, outlinePaint);

    canvas.drawCircle(center, innerRadius, Paint()..color = Colors.white);
    canvas.drawCircle(center, innerRadius, outlinePaint);

    // 5. Tick marks
    for (int i = 0; i < 60; i++) {
      final isHour = i % 5 == 0;
      final a = (i * 6) * math.pi / 180 - math.pi / 2;
      final r1 = innerRadius - (isHour ? 10 : 6);
      final r2 = innerRadius - 3;
      final p1 =
          Offset(center.dx + r1 * math.cos(a), center.dy + r1 * math.sin(a));
      final p2 =
          Offset(center.dx + r2 * math.cos(a), center.dy + r2 * math.sin(a));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isHour ? const Color(0xFF4A5B73) : const Color(0xFF9AA8BC)
          ..strokeWidth = isHour ? 1.6 : 1.0,
      );
    }

    // 6. Numbers 1..12
    for (int n = 1; n <= 12; n++) {
      final a = (n * 30) * math.pi / 180 - math.pi / 2;
      final nr = innerRadius - 21;
      final tp = TextPainter(
        text: TextSpan(
          text: '$n',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          center.dx + nr * math.cos(a) - tp.width / 2,
          center.dy + nr * math.sin(a) - tp.height / 2,
        ),
      );
    }

    // 7. Interactive blue arc on dial edge showing start -> end duration
    final startAngle =
        ((hour12 % 12) + minute / 60.0) * (2 * math.pi / 12) - math.pi / 2;
    final sweepAngle = (durationMinutes / 60.0) * (2 * math.pi / 12);
    final arcRadius = innerRadius - 7;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: arcRadius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = AppColors.primaryBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Handle dots at start and end of arc
    for (final a in [startAngle, startAngle + sweepAngle]) {
      final dotCenter = Offset(
        center.dx + arcRadius * math.cos(a),
        center.dy + arcRadius * math.sin(a),
      );
      canvas.drawCircle(dotCenter, 4.5, Paint()..color = AppColors.primaryBlue);
      canvas.drawCircle(
        dotCenter,
        4.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // 8. Hour & Minute Hands
    final hourHandAngle = startAngle;
    final minuteHandAngle = (minute / 60.0) * 2 * math.pi - math.pi / 2;

    canvas.drawLine(
      center,
      Offset(
        center.dx + (innerRadius * 0.48) * math.cos(hourHandAngle),
        center.dy + (innerRadius * 0.48) * math.sin(hourHandAngle),
      ),
      Paint()
        ..color = const Color(0xFF4A5B73)
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      center,
      Offset(
        center.dx + (innerRadius * 0.66) * math.cos(minuteHandAngle),
        center.dy + (innerRadius * 0.66) * math.sin(minuteHandAngle),
      ),
      Paint()
        ..color = const Color(0xFF4A5B73)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Center pivot
    canvas.drawCircle(center, 5.5, Paint()..color = const Color(0xFF4A5B73));
    canvas.drawCircle(center, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AlarmClockPainter oldDelegate) =>
      oldDelegate.hour12 != hour12 ||
      oldDelegate.minute != minute ||
      oldDelegate.durationMinutes != durationMinutes;
}

/// Fixed-extent wheel physics that scales drag and fling velocity so a fast
/// swipe travels several items while slow drags stay precise.
class _AdaptiveWheelScrollPhysics extends FixedExtentScrollPhysics {
  const _AdaptiveWheelScrollPhysics({super.parent});

  @override
  _AdaptiveWheelScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _AdaptiveWheelScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final speed = velocity.abs();
    double boost = 1.0;
    if (speed > 250) {
      // Progressive boost: faster flings jump much further.
      final factor = ((speed - 250) / 1800).clamp(0.0, 4.0);
      boost = 1.0 + factor * 2.4;
    }
    return super.createBallisticSimulation(position, velocity * boost);
  }
}

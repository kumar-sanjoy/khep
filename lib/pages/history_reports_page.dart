import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_models.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';

class HistoryReportsPage extends StatefulWidget {
  const HistoryReportsPage({super.key});

  @override
  State<HistoryReportsPage> createState() => _HistoryReportsPageState();
}

class _HistoryReportsPageState extends State<HistoryReportsPage> {
  int _selectedSegment = 2; // 0: Classes, 1: Payments, 2: Reports
  final List<DateTime> _months = [
    DateTime(2026, 10),
    DateTime(2026, 11),
    DateTime(2026, 12),
  ];
  int _monthIndex = 2;

  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String _formatMonth(DateTime d) => '${_monthNames[d.month - 1]} ${d.year}';
  String _formatShortDate(DateTime d) =>
      '${d.day} ${_monthNames[d.month - 1].substring(0, 3)} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final currency = ledger.settings.currencySymbol;
    final activeMonth = _months[_monthIndex];
    final report = ledger.reportForMonth(activeMonth.year, activeMonth.month);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          WaveHeader(
            contentHeight: 88,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _monthIndex > 0
                          ? () => setState(() => _monthIndex--)
                          : null,
                      icon: const Icon(Icons.chevron_left, color: Colors.white),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                    Text(
                      _formatMonth(activeMonth),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed: _monthIndex < _months.length - 1
                          ? () => setState(() => _monthIndex++)
                          : null,
                      icon: const Icon(Icons.chevron_right, color: Colors.white),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      _SegmentTab(
                        label: 'Classes',
                        selected: _selectedSegment == 0,
                        onTap: () => setState(() => _selectedSegment = 0),
                      ),
                      _SegmentTab(
                        label: 'Payments',
                        selected: _selectedSegment == 1,
                        onTap: () => setState(() => _selectedSegment = 1),
                      ),
                      _SegmentTab(
                        label: 'Reports',
                        selected: _selectedSegment == 2,
                        onTap: () => setState(() => _selectedSegment = 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _selectedSegment == 2
                ? _buildReportsBody(report, currency)
                : _selectedSegment == 0
                    ? _buildClassesList(ledger, activeMonth, currency)
                    : _buildPaymentsList(ledger, activeMonth, currency),
          ),
        ],
      ),
    );
  }

  Widget _buildClassesList(
    LedgerController ledger,
    DateTime activeMonth,
    String currency,
  ) {
    final classes = ledger.classesForMonth(activeMonth.year, activeMonth.month);
    if (classes.isEmpty) {
      return Center(
        child: Text(
          'No classes recorded for ${_formatMonth(activeMonth)}',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (_, idx) {
        final c = classes[idx];
        final studentName = ledger.findStudent(c.studentId)?.name ?? 'Student';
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
                child: Icon(Icons.check_circle, color: AppColors.green, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$studentName · ${c.subject}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${_formatShortDate(c.dateTime)} · ${c.durationMinutes} min',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$currency${c.rateAtTime}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentsList(
    LedgerController ledger,
    DateTime activeMonth,
    String currency,
  ) {
    final payments = ledger.paymentsForMonth(activeMonth.year, activeMonth.month);
    if (payments.isEmpty) {
      return Center(
        child: Text(
          'No payments recorded for ${_formatMonth(activeMonth)}',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: payments.length,
      itemBuilder: (_, idx) {
        final p = payments[idx];
        final studentName = ledger.findStudent(p.studentId)?.name ?? 'Student';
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
                      '$studentName · ${p.isReversal ? 'Reversal' : p.method}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${_formatShortDate(p.date)}${p.note.isNotEmpty ? ' · ${p.note}' : ''}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildReportsBody(MonthlyReport report, String currency) {
    final receivedPct = (report.receivedRatio * 100).toStringAsFixed(1);
    final uncollectedPct =
        ((1 - report.receivedRatio) * 100).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 2x2 Summary KPI Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _KpiItem(
                      label: 'Total Earned',
                      value: '$currency${formatCurrencyAmount(report.totalEarned)}',
                    ),
                  ),
                  Expanded(
                    child: _KpiItem(
                      label: 'Collected',
                      value:
                          '$currency${formatCurrencyAmount(report.totalCollected)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _KpiItem(
                      label: 'Outstanding',
                      value: '$currency${formatCurrencyAmount(report.outstanding)}',
                    ),
                  ),
                  Expanded(
                    child: _KpiItem(
                      label: 'Classes',
                      value: '${report.classesCount} classes',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Collection Overview Card with Donut Chart
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Collection Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Received',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                      Text('$receivedPct%',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ],
                  ),
                  SizedBox(
                    width: 124,
                    height: 124,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(124, 124),
                          painter: _DonutChartPainter(
                            receivedRatio: report.receivedRatio,
                          ),
                        ),
                        Text(
                          '$receivedPct%',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Uncollected',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                      Text('$uncollectedPct%',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Export Buttons
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('PDF report export queued'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined,
                      size: 18, color: AppColors.primaryBlue),
                  label: const Text('Export PDF',
                      style: TextStyle(color: AppColors.textPrimary)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.divider),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('CSV report export queued'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.table_chart_outlined,
                      size: 18, color: AppColors.primaryBlue),
                  label: const Text('Export CSV',
                      style: TextStyle(color: AppColors.textPrimary)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.divider),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.navyDark : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiItem extends StatelessWidget {
  final String label;
  final String value;

  const _KpiItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double receivedRatio;

  _DonutChartPainter({required this.receivedRatio});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final rect = Offset.zero & size;
    final drawRect = rect.deflate(strokeWidth / 2);

    final greenPaint = Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final coralPaint = Paint()
      ..color = const Color(0xFFF26C4F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const gap = 0.04;
    final receivedSweep = (2 * math.pi * receivedRatio) - gap;
    final uncollectedSweep = (2 * math.pi * (1 - receivedRatio)) - gap;

    canvas.drawArc(
      drawRect,
      -math.pi / 2 + gap / 2,
      uncollectedSweep.clamp(0.0, 2 * math.pi),
      false,
      coralPaint,
    );
    canvas.drawArc(
      drawRect,
      -math.pi / 2 + uncollectedSweep.clamp(0.0, 2 * math.pi) + gap * 1.5,
      receivedSweep.clamp(0.0, 2 * math.pi),
      false,
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.receivedRatio != receivedRatio;
}

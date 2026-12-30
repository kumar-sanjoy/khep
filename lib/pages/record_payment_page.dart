import 'package:flutter/material.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_models.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';

class RecordPaymentSheet extends StatefulWidget {
  final StudentLedgerSummary summary;

  const RecordPaymentSheet({super.key, required this.summary});

  @override
  State<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<RecordPaymentSheet> {
  late final TextEditingController _amountController;
  final TextEditingController _noteController =
      TextEditingController(text: 'Partial payment');

  String _selectedMethod = 'Cash';
  DateTime _selectedDate = DateTime(2026, 12, 30);

  final List<String> _methods = ['Cash', 'bKash', 'Nagad', 'Bank', 'Other'];

  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get _formattedDate =>
      '${_selectedDate.day} ${_shortMonths[_selectedDate.month - 1]} ${_selectedDate.year}';

  @override
  void initState() {
    super.initState();
    final initialAmount = widget.summary.outstanding > 0
        ? widget.summary.outstanding
        : widget.summary.student.ratePerClass * widget.summary.student.cycleClasses;
    _amountController = TextEditingController(text: '$initialAmount');
  }

  int get _enteredAmount =>
      int.tryParse(_amountController.text.replaceAll(',', '').trim()) ?? 0;
  int get _remainingDue =>
      (widget.summary.outstanding - _enteredAmount).clamp(0, 9999999);
  int get _advanceCredit =>
      _enteredAmount > widget.summary.outstanding
          ? _enteredAmount - widget.summary.outstanding
          : 0;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final currency = ledger.settings.currencySymbol;
    final s = widget.summary.student;
    final due = widget.summary.outstanding;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Record Payment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const Divider(height: 22, color: AppColors.divider),

            // Student Row
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: s.avatarBg,
                  child: Text(
                    s.initial,
                    style: TextStyle(
                      color: s.avatarText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(s.shortClass,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: due > 0 ? AppColors.redLight : AppColors.greenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(due > 0 ? Icons.error : Icons.check_circle,
                          color: due > 0 ? AppColors.red : AppColors.green,
                          size: 14),
                      const SizedBox(width: 4),
                      Text(
                        due > 0
                            ? 'Due: $currency${formatCurrencyAmount(due)}'
                            : 'Paid',
                        style: TextStyle(
                          color: due > 0 ? AppColors.red : AppColors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Large Amount Input
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$currency ',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                IntrinsicWidth(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Amount Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _QuickAmountChip(
                    label:
                        '$currency${formatCurrencyAmount(s.ratePerClass * s.cycleClasses)} (${s.cycleClasses} classes)',
                    onTap: () => setState(() => _amountController.text =
                        '${s.ratePerClass * s.cycleClasses}'),
                  ),
                  const SizedBox(width: 8),
                  _QuickAmountChip(
                    label:
                        '$currency${formatCurrencyAmount(due)} (Full Due)',
                    onTap: () =>
                        setState(() => _amountController.text = '$due'),
                  ),
                  const SizedBox(width: 8),
                  _QuickAmountChip(
                    label: '${currency}1,000',
                    onTap: () => setState(() => _amountController.text = '1000'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Remaining Due Info Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.infoBorder),
              ),
              child: Text(
                _advanceCredit > 0
                    ? 'Advance credit: $currency${formatCurrencyAmount(_advanceCredit)} · Class count stays ${widget.summary.classesTaken}'
                    : 'Remaining due: $currency${formatCurrencyAmount(_remainingDue)} · Class count stays ${widget.summary.classesTaken}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Payment Method Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _methods.map((method) {
                final selected = _selectedMethod == method;
                return ChoiceChip(
                  label: Text(method),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedMethod = method),
                  selectedColor: AppColors.infoBg,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.primaryBlue : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primaryBlue : AppColors.divider,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Date Field
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formattedDate,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const Icon(Icons.edit,
                        size: 18, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Note Field
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Add a note...',
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Save Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _enteredAmount <= 0
                    ? null
                    : () {
                        ledger.recordPayment(
                          studentId: s.id,
                          amount: _enteredAmount,
                          date: _selectedDate,
                          method: _selectedMethod,
                          note: _noteController.text.trim(),
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Saved $currency${formatCurrencyAmount(_enteredAmount)} via $_selectedMethod for ${s.name}',
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Payment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAmountChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

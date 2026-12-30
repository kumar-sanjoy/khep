import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

String formatMinutesAsClock(int totalMinutes) {
  final normalized = ((totalMinutes % (24 * 60)) + (24 * 60)) % (24 * 60);
  final h24 = normalized ~/ 60;
  final m = normalized % 60;
  final pm = h24 >= 12;
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} ${pm ? 'PM' : 'AM'}';
}

/// Form field that lets the user pick a student's default class time.
class DefaultTimePickerField extends StatefulWidget {
  final int initialMinutes;
  final ValueChanged<int> onChanged;
  final String label;

  const DefaultTimePickerField({
    super.key,
    required this.initialMinutes,
    required this.onChanged,
    this.label = 'Default class time',
  });

  @override
  State<DefaultTimePickerField> createState() => _DefaultTimePickerFieldState();
}

class _DefaultTimePickerFieldState extends State<DefaultTimePickerField> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.initialMinutes;
  }

  Future<void> _pick() async {
    final h24 = _minutes ~/ 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: h24, minute: _minutes % 60),
    );
    if (picked == null) return;
    final value = picked.hour * 60 + picked.minute;
    setState(() => _minutes = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _pick,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.schedule, color: AppColors.primaryBlue),
        ),
        child: Text(
          formatMinutesAsClock(_minutes),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

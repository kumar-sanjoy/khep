import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const List<String> kSubjectPresets = [
  'Physics',
  'Chemistry',
  'Math',
  'Admission',
];

/// Dropdown for a student's default subject with a custom text option.
class DefaultSubjectField extends StatefulWidget {
  final String initialSubject;
  final ValueChanged<String> onChanged;

  const DefaultSubjectField({
    super.key,
    required this.initialSubject,
    required this.onChanged,
  });

  @override
  State<DefaultSubjectField> createState() => _DefaultSubjectFieldState();
}

class _DefaultSubjectFieldState extends State<DefaultSubjectField> {
  late String _selection;
  late final TextEditingController _customCtrl;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSubject.trim();
    if (initial.isEmpty) {
      _selection = 'Physics';
      _customCtrl = TextEditingController();
    } else if (kSubjectPresets.contains(initial)) {
      _selection = initial;
      _customCtrl = TextEditingController();
    } else {
      _selection = 'Custom';
      _customCtrl = TextEditingController(text: initial);
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  String get _effectiveSubject {
    if (_selection == 'Custom') {
      final typed = _customCtrl.text.trim();
      return typed.isEmpty ? 'Custom' : typed;
    }
    return _selection;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Default subject',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selection,
              isExpanded: true,
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AppColors.textSecondary,
              ),
              items: [...kSubjectPresets, 'Custom']
                  .map(
                    (subject) => DropdownMenuItem(
                      value: subject,
                      child: Text(
                        subject == 'Custom' ? 'Custom…' : subject,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null || !_initialized) return;
                setState(() => _selection = value);
                widget.onChanged(_effectiveSubject);
              },
            ),
          ),
        ),
        if (_selection == 'Custom') ...[
          const SizedBox(height: 10),
          TextField(
            controller: _customCtrl,
            decoration: const InputDecoration(
              labelText: 'Subject name',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) {
              widget.onChanged(_effectiveSubject);
            },
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _editCycleClasses(BuildContext context, LedgerController ledger) {
    final ctrl = TextEditingController(
      text: '${ledger.settings.defaultCycleClasses}',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Classes per cycle'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'e.g. 12'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(ctrl.text.trim());
              if (value != null && value > 0) {
                ledger.updateSettings(
                  ledger.settings.copyWith(defaultCycleClasses: value),
                );
              }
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

  void _showBackupDialog(BuildContext context, LedgerController ledger) {
    final json = ledger.exportBackupJson();
    Clipboard.setData(ClipboardData(text: json));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('JSON backup copied to clipboard')),
    );
  }

  void _showRestoreDialog(BuildContext context, LedgerController ledger) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Backup'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste JSON backup here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              try {
                ledger.restoreBackupJson(ctrl.text.trim());
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup restored successfully')),
                );
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid backup JSON')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _editTemplate(BuildContext context, LedgerController ledger) {
    final ctrl = TextEditingController(text: ledger.settings.whatsappTemplate);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('WhatsApp payment template'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ledger.updateSettings(
                ledger.settings.copyWith(whatsappTemplate: ctrl.text.trim()),
              );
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
    final s = ledger.settings;
    final backupLabel = s.lastBackupAt == null
        ? 'Not backed up yet'
        : 'Last backup: ${s.lastBackupAt!.day}/${s.lastBackupAt!.month}/${s.lastBackupAt!.year}';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          WaveHeader(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () => _editCycleClasses(context, ledger),
                  icon: const Icon(Icons.tune, color: Colors.white),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SettingsSectionCard(
                  title: 'Billing Defaults',
                  children: [
                    _SettingsRow(
                      title: 'Classes per cycle',
                      trailingText: '${s.defaultCycleClasses} classes',
                      onTap: () => _editCycleClasses(context, ledger),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Cycle policy',
                      trailingText: s.cyclePolicy,
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Currency',
                      trailingText: '${s.currencySymbol} ${s.currencyCode}',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSectionCard(
                  title: 'Data & Safety',
                  children: [
                    _SettingsRow(
                      title: 'Backup Now (JSON)',
                      subtitle: backupLabel,
                      onTap: () => _showBackupDialog(context, ledger),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Restore Backup',
                      onTap: () => _showRestoreDialog(context, ledger),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Export All Data (CSV/PDF)',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Use Backup Now (JSON) for full export'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSectionCard(
                  title: 'Reminders',
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daily class reminders',
                            style: TextStyle(
                              fontSize: 14.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Switch(
                            value: s.dailyReminders,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.primaryBlue,
                            onChanged: (v) => ledger.updateSettings(
                              s.copyWith(dailyReminders: v),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'WhatsApp payment template',
                      onTap: () => _editTemplate(context, ledger),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSectionCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

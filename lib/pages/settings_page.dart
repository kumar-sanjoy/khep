import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/ledger_controller.dart';
import '../core/ledger_scope.dart';
import '../core/sync_controller.dart';
import '../core/sync_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_header.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const List<String> _cyclePolicies = [
    'Carry over extra',
    'Reset on full settlement',
    'Fixed 12-class package',
  ];

  static const List<Map<String, String>> _currencies = [
    {'symbol': '৳', 'code': 'BDT', 'name': 'Bangladeshi Taka'},
    {'symbol': '\$', 'code': 'USD', 'name': 'US Dollar'},
    {'symbol': '€', 'code': 'EUR', 'name': 'Euro'},
    {'symbol': '₹', 'code': 'INR', 'name': 'Indian Rupee'},
    {'symbol': '£', 'code': 'GBP', 'name': 'British Pound'},
  ];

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

  void _selectCyclePolicy(BuildContext context, LedgerController ledger) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Cycle policy'),
        children: _cyclePolicies.map((policy) {
          final selected = ledger.settings.cyclePolicy == policy;
          return SimpleDialogOption(
            onPressed: () {
              ledger.updateSettings(
                ledger.settings.copyWith(cyclePolicy: policy),
              );
              Navigator.of(ctx).pop();
            },
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  policy,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _selectCurrency(BuildContext context, LedgerController ledger) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Currency'),
        children: _currencies.map((c) {
          final selected = ledger.settings.currencyCode == c['code'];
          return SimpleDialogOption(
            onPressed: () {
              ledger.updateSettings(
                ledger.settings.copyWith(
                  currencySymbol: c['symbol'],
                  currencyCode: c['code'],
                ),
              );
              Navigator.of(ctx).pop();
            },
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  '${c['symbol']} ${c['code']} — ${c['name']}',
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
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

  Future<void> _signIn(BuildContext context, SyncController sync) async {
    if (!sync.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cloud sync is not configured in this build')),
      );
      return;
    }
    try {
      await sync.signInWithGoogle();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign in failed: ${sync.error ?? e}')),
      );
    }
  }

  Future<void> _syncNow(BuildContext context, SyncController sync) async {
    if (!sync.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cloud sync is not configured in this build')),
      );
      return;
    }
    if (!sync.isSignedIn) {
      await _signIn(context, sync);
      return;
    }
    await sync.syncNow();
    if (!context.mounted) return;
    final message = sync.status == SyncStatus.error
        ? (sync.error ?? 'Sync failed')
        : 'Synced successfully';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _syncSubtitle(SyncController sync) {
    if (!sync.isAvailable) return 'Cloud sync is not configured in this build';
    if (!sync.isSignedIn) return 'Sign in to sync your ledger across devices';
    if (sync.status == SyncStatus.syncing) return 'Syncing…';
    if (sync.status == SyncStatus.error) {
      return sync.error ?? 'Sync failed';
    }
    final last = sync.lastSyncedAt;
    if (last == null) return 'Not synced yet';
    final local = last.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'Last synced: ${local.day}/${local.month}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<void> _selectSyncInterval(
    BuildContext context,
    SyncController sync,
  ) async {
    const presets = [5, 15, 30, 60];
    final choice = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Auto sync interval'),
        children: [
          ...presets.map(
            (m) => SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(m),
              child: Row(
                children: [
                  Icon(
                    sync.intervalMinutes == m
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: sync.intervalMinutes == m
                        ? AppColors.primaryBlue
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Every $m minutes',
                    style: TextStyle(
                      fontWeight: sync.intervalMinutes == m
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(-1),
            child: const Row(
              children: [
                Icon(Icons.edit_outlined,
                    color: AppColors.textSecondary, size: 20),
                SizedBox(width: 10),
                Text(
                  'Custom…',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (choice == null) return;
    if (choice > 0) {
      sync.setIntervalMinutes(choice);
      return;
    }
    final ctrl = TextEditingController(text: '${sync.intervalMinutes}');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom sync interval'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Minutes',
            hintText: 'e.g. 20',
          ),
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
                sync.setIntervalMinutes(value);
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

  Widget _accountHeader(BuildContext context, SyncController sync) {
    if (!sync.isSignedIn) {
      return Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
            child: const Icon(Icons.person_outline, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'khep',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Sign in to sync across devices',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: sync.isSigningIn ? null : () => _signIn(context, sync),
            icon: sync.isSigningIn
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login, size: 18),
            label: const Text('Sign in'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryBlue,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      );
    }

    final name = sync.displayName ?? 'Google User';
    final photo = sync.photoUrl;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    final fallback = CircleAvatar(
      radius: 25,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Row(
      children: [
        photo == null || photo.isEmpty
            ? fallback
            : ClipOval(
                child: Image.network(
                  photo,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => fallback,
                ),
              ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if ((sync.email ?? '').isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  sync.email!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                sync.isSyncing ? 'Syncing…' : 'Google account connected',
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => sync.signOut(),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Sign out'),
        ),
      ],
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
    final sync = SyncScope.of(context);
    final s = ledger.settings;
    final backupLabel = s.lastBackupAt == null
        ? 'Not backed up yet'
        : 'Last backup: ${s.lastBackupAt!.day}/${s.lastBackupAt!.month}/${s.lastBackupAt!.year}';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          WaveHeader(
            contentHeight: 166,
            alignment: Alignment.centerLeft,
            child: _accountHeader(context, sync),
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
                      onTap: () => _selectCyclePolicy(context, ledger),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Currency',
                      trailingText: '${s.currencySymbol} ${s.currencyCode}',
                      onTap: () => _selectCurrency(context, ledger),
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
                      title: 'Sync now',
                      subtitle: _syncSubtitle(sync),
                      onTap: () => _syncNow(context, sync),
                    ),
                    const Divider(height: 1, color: AppColors.divider),
                    _SettingsRow(
                      title: 'Auto sync',
                      subtitle: 'Sync periodically while signed in',
                      trailingText: 'Every ${sync.intervalMinutes} min',
                      onTap: () => _selectSyncInterval(context, sync),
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
                            content:
                                Text('Use Backup Now (JSON) for full export'),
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

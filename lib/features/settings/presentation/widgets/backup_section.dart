import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pos_app/core/providers/hive_provider.dart';
import 'package:pos_app/features/backup/data/snapshot_providers.dart';
import 'package:pos_app/features/backup/presentation/backup_screen.dart';
import 'package:pos_app/features/cloud_backup/cloud_backup_entry.dart';

// ── Backup & Restore ──────────────────────────────────────────────────────────

/// "Daily · last backup <time> · keeps 7", "Daily · no backup yet" or "Off".
String autoBackupRowSubtitle({required bool enabled, DateTime? lastAt}) {
  if (!enabled) return 'Desligado';
  if (lastAt == null) return 'Diário · ainda sem backup';
  return 'Diário · último backup ${autoBackupTimeText(lastAt)} · '
      'guarda $kAutoBackupKeep';
}

class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Backup e restauração'),
            subtitle: const Text(
                'Faça backup de tudo, restaure, ou exporte e importe arquivos CSV'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/settings/backup'),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          const AutoBackupRow(),
          // Nothing unless a cloud build on iOS with Cloud backup on.
          cloudBackupSettingsRow(),
        ],
      ),
    );
  }
}

/// "Automatic backups": the same switch as the Backup screen's device
/// backups tile (one setting, so the two always agree). Tapping the row
/// opens the list of device backups.
class AutoBackupRow extends ConsumerWidget {
  const AutoBackupRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final enabled = ref.watch(autoBackupEnabledProvider);
    final lastAt = ref.watch(autoBackupLastAtProvider);
    final subtitle = autoBackupRowSubtitle(enabled: enabled, lastAt: lastAt);
    return Semantics(
      button: true,
      label: 'Backups automáticos. Abre a lista de backups do aparelho',
      child: ListTile(
        key: const ValueKey('settings-auto-backups'),
        minTileHeight: 56,
        leading: const Icon(Icons.history_toggle_off_rounded),
        title: const Text('Backups automáticos'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(subtitle),
            ValueListenableBuilder<String?>(
              valueListenable: autoBackupLastError,
              builder: (context, err, _) => err == null
                  ? const SizedBox.shrink()
                  : Text(
                      'Último backup automático falhou: $err',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(color: cs.error),
                    ),
            ),
          ],
        ),
        trailing: Semantics(
          label: 'Interruptor de backups automáticos',
          child: Switch(
            value: enabled,
            onChanged: (v) => setAutoBackups(ref, v),
          ),
        ),
        onTap: () => context.push(
            '/settings/backup?show=$kShowDeviceBackupsQuery'),
      ),
    );
  }
}

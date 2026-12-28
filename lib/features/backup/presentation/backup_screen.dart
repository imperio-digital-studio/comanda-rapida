import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import 'package:pos_app/app_root.dart';
import 'package:pos_app/core/providers/hive_provider.dart';
import 'package:pos_app/core/utils/share_origin.dart';
import 'package:pos_app/features/backup/data/backup_repository.dart';
import 'package:pos_app/features/backup/data/snapshot_providers.dart';
import 'package:pos_app/features/backup/data/snapshot_service.dart';
import 'package:pos_app/features/cloud_backup/cloud_backup_entry.dart';
import 'package:pos_app/features/usage/usage_providers.dart';
import 'package:pos_app/features/usage/domain/usage_event.dart';
import 'package:pos_app/shared/empty_state_text.dart';
import 'package:pos_app/shared/widgets/app_empty_state.dart';
import 'package:pos_app/shared/widgets/app_dialog.dart';

/// Switches automatic backups on or off — the Backup screen's tile and the
/// Settings row both call this, on the one setting, so they always agree.
/// Switching on takes one right away so the switch has a visible effect.
Future<void> setAutoBackups(WidgetRef ref, bool on) async {
  await ref.read(settingsProvider.notifier).setAutoBackupEnabled(on);
  if (on) {
    unawaited(ref.read(snapshotCoordinatorProvider).runAutoBackupIfDue());
  }
}

/// The time of the last automatic backup as the tile and the Settings row
/// show it.
String autoBackupTimeText(DateTime t) => DateFormat.MMMd().add_jm().format(t);

/// Query that opens the Backup screen on its list of device backups
/// (`/settings/backup?show=device`).
const kShowDeviceBackupsQuery = 'device';

/// The app's one restore of a backup zip: reads its manifest, asks to
/// confirm, then restores and restarts (AppRoot). Used by Restore from
/// file, device backups and Cloud backup (after it downloaded one).
///
/// [origin] (a cloud restore) replaces the zip's own date with the
/// caller's line, the date and device from the backup's own manifest, so
/// they are shown once. [warning]: that origin is not what the user
/// chose from (the cloud list showed another date); Cancel is then the
/// default.
Future<void> confirmAndRestoreBackup(
    BuildContext context, WidgetRef ref, File zip,
    {String? origin, bool warning = false}) async {
  final SnapshotManifest manifest;
  try {
    manifest = await ref.read(snapshotCoordinatorProvider).inspect(zip);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup não utilizável: $e')),
      );
    }
    return;
  }
  if (!context.mounted) return;

  final when = DateFormat.yMMMd().add_jm().format(manifest.createdAt);
  final size = _BackupScreenState._fmtBytes(await zip.length());
  if (!context.mounted) return;
  final photos = manifest.photos.isEmpty
      ? ''
      : ', com ${manifest.photos.length} '
          'foto${manifest.photos.length == 1 ? '' : 's'} de recibo';
  final head = origin == null
      ? 'Backup de $when ($size)$photos.'
      : '$origin\n\nTamanho: $size$photos.';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AppDialog(
      title:
          Text(warning ? 'Não é a data da lista' : 'Restaurar este backup?'),
      content: Text(
        key: const ValueKey('restore-confirm-text'),
        '$head\n\n'
        '${manifest.photosIncluded ? '' : 'Este backup não inclui '
            'fotos de recibos; as deste aparelho são mantidas.\n\n'}'
        'Isso SUBSTITUI todos os dados atuais — produtos, pedidos, clientes, '
        'configurações — pelo backup. O app vai reiniciar.\n\n'
        'Dica: crie um backup novo primeiro se puder precisar dos dados de hoje.',
      ),
      actions: [
        TextButton(
          key: const ValueKey('restore-confirm-cancel'),
          autofocus: warning,
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('restore-confirm-restore'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Restaurar e reiniciar'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  // AppRoot tears down and rebuilds the whole app; this widget is gone by
  // the time it returns, so outcome is surfaced by AppRoot's own toast.
  try {
    await AppRoot.of(context).restoreFrom(zip);
  } catch (_) {/* reported by AppRoot */}
}

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key, this.openDeviceBackups = false});

  /// Opens the list of device backups as the screen appears (the Settings
  /// row "Automatic backups").
  final bool openDeviceBackups;

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _isExporting = false;
  bool _isImporting = false;
  bool _isSnapshotting = false;

  @override
  void initState() {
    super.initState();
    if (widget.openDeviceBackups) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showLocalSnapshots();
      });
    }
  }

  // ── Full backup (zip snapshot) ─────────────────────────────────────────────

  /// [shareOrigin] is the tapped button's rectangle: iPad anchors the share
  /// sheet to it and will not share without one.
  Future<void> _createFullBackup(Rect shareOrigin) async {
    setState(() => _isSnapshotting = true);
    final usage = ref.read(usageCounterProvider);
    try {
      await ref
          .read(snapshotCoordinatorProvider)
          .createAndShare(shareOrigin: shareOrigin);
      usage.record(UsageEvent.backupCreated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha no backup: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSnapshotting = false);
    }
  }

  Future<void> _restoreFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      dialogTitle: 'Escolha um backup da Comanda Eletrônica Grátis (.zip)',
    );
    final path = result?.files.single.path;
    if (path == null) return;
    await _confirmAndRestore(File(path));
  }

  Future<void> _showLocalSnapshots() async {
    final files = await ref.read(snapshotCoordinatorProvider).localSnapshots();
    if (!mounted) return;
    final picked = await showModalBottomSheet<File>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _LocalSnapshotsSheet(
        files: files,
        onBackUp: (origin) => _createFullBackup(origin),
      ),
    );
    if (picked != null && mounted) await _confirmAndRestore(picked);
  }

  Future<void> _confirmAndRestore(File zip,
          {String? origin, bool warning = false}) =>
      confirmAndRestoreBackup(context, ref, zip,
          origin: origin, warning: warning);

  static String _fmtBytes(int b) {
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _runExport(String type, Future<void> Function() exportFn) async {
    setState(() => _isExporting = true);
    final usage = ref.read(usageCounterProvider);
    try {
      await exportFn();
      usage.record(UsageEvent.csvExported);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exportação concluída: $type')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao exportar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _confirmAndImport(String type, bool isProducts,
      {bool isExpenses = false, bool isOrders = false}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AppDialog(
        title: Text('Importar $type?'),
        content: Text(isOrders
            ? csvImportExplanation.orders
            : isExpenses
                ? csvImportExplanation.expenses
                : isProducts
                    ? csvImportExplanation.products
                    : csvImportExplanation.customers),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      unawaited(
          _importData(isProducts, isExpenses: isExpenses, isOrders: isOrders));
    }
  }

  Future<void> _importData(bool isProducts,
      {bool isExpenses = false, bool isOrders = false}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result == null || result.files.single.path == null) return;

    setState(() => _isImporting = true);
    try {
      final file = File(result.files.single.path!);
      final content = await file.readAsString();

      final CsvImportReport report;
      final repo = ref.read(backupRepositoryProvider);
      final usage = ref.read(usageCounterProvider);

      if (isOrders) {
        report = await repo.importOrdersReport(content);
      } else if (isExpenses) {
        report = await repo.importExpensesReport(content);
      } else if (isProducts) {
        report = await repo.importProductsReport(content);
      } else {
        report = await repo.importCustomersReport(content);
      }
      usage.record(UsageEvent.csvImported);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(report.summary(isOrders
                  ? 'orders'
                  : (isExpenses
                      ? 'expenses'
                      : (isProducts ? 'products' : 'customers'))))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Falha ao importar, nada foi alterado: ${e is FormatException ? e.message : e}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final repo = ref.read(backupRepositoryProvider);
    // CSV rows follow CSV import and export; the customer and expense rows
    // also follow those features. The full backup is always here.
    final flags = ref.watch(featureFlagsProvider);
    final csv = flags.csvImportExport;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup e restauração'),
        actions: [
          Builder(
            builder: (buttonContext) => IconButton(
              tooltip: 'Fazer backup de tudo',
              icon: const Icon(Icons.archive_outlined),
              onPressed: _isSnapshotting
                  ? null
                  : () => _createFullBackup(shareOriginFor(buttonContext)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('Backup completo', cs, tt),
          _BackupTile(
            title: 'Fazer backup de tudo',
            subtitle: 'Vendas, cardápio, clientes e configurações em um .zip',
            icon: Icons.archive_outlined,
            color: cs.primary,
            onTap: _isSnapshotting ? null : _createFullBackup,
            isLoading: _isSnapshotting,
          ),
          _BackupTile(
            title: 'Restaurar de arquivo',
            subtitle: 'Substitua todos os dados por um backup .zip e reinicie',
            icon: Icons.settings_backup_restore_rounded,
            color: cs.error,
            onTap: _isSnapshotting ? null : (_) => _restoreFromFile(),
          ),
          _AutoBackupTile(onOpen: _showLocalSnapshots),
          // Nothing unless a cloud build on iOS with Cloud backup on.
          cloudBackupSection(restoreZip: _confirmAndRestore),
          if (autoBackupsKeptByStartFresh() != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(kPrunePausedNotice),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () async {
                            await endAutoBackupPrunePause();
                            if (mounted) setState(() {});
                          },
                          child: const Text('Dispensar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          _buildInfoCard(cs, tt),
          if (csv) ...[
            const SizedBox(height: 24),
            _SectionHeader('Produtos', cs, tt),
            _BackupTile(
              title: 'Exportar produtos',
              subtitle: 'Baixe seu cardápio como CSV',
              icon: Icons.upload_rounded,
              color: cs.primary,
              onTap: _isExporting
                  ? null
                  : (origin) => _runExport('Produtos',
                      () => repo.exportProducts(shareOrigin: origin)),
              isLoading: _isExporting,
            ),
            _BackupTile(
              title: 'Importar produtos',
              subtitle: 'Envie um CSV para restaurar ou atualizar o cardápio',
              icon: Icons.download_rounded,
              color: cs.secondary,
              onTap: _isImporting
                  ? null
                  : (_) => _confirmAndImport('Produtos', true),
              isLoading: _isImporting,
            ),
            if (flags.customers) ...[
              const SizedBox(height: 20),
              _SectionHeader('Clientes', cs, tt),
              _BackupTile(
                title: 'Exportar clientes',
                subtitle: 'Baixe a lista de clientes como CSV',
                icon: Icons.people_outline_rounded,
                color: cs.primary,
                onTap: _isExporting
                    ? null
                    : (origin) => _runExport('Clientes',
                        () => repo.exportCustomers(shareOrigin: origin)),
                isLoading: _isExporting,
              ),
              _BackupTile(
                title: 'Importar clientes',
                subtitle: 'Envie um CSV para restaurar clientes',
                icon: Icons.person_add_alt_1_rounded,
                color: cs.secondary,
                onTap: _isImporting
                    ? null
                    : (_) => _confirmAndImport('Clientes', false),
                isLoading: _isImporting,
              ),
            ],
            if (flags.expenses) ...[
              const SizedBox(height: 20),
              _SectionHeader('Financeiro', cs, tt),
              _BackupTile(
                title: 'Exportar despesas',
                subtitle: 'Baixe as despesas do negócio como CSV',
                icon: Icons.account_balance_wallet_outlined,
                color: cs.primary,
                onTap: _isExporting
                    ? null
                    : (origin) => _runExport('Despesas',
                        () => repo.exportExpenses(shareOrigin: origin)),
                isLoading: _isExporting,
              ),
              _BackupTile(
                title: 'Importar despesas',
                subtitle: 'Envie um CSV para restaurar despesas',
                icon: Icons.receipt_long_rounded,
                color: cs.secondary,
                onTap: _isImporting
                    ? null
                    : (_) =>
                        _confirmAndImport('Despesas', false, isExpenses: true),
                isLoading: _isImporting,
              ),
            ],
            const SizedBox(height: 20),
            _SectionHeader('Vendas e histórico', cs, tt),
            _BackupTile(
              title: 'Exportar histórico de pedidos',
              subtitle: 'Banco completo de pedidos e itens',
              icon: Icons.history_rounded,
              color: cs.primary,
              onTap: _isExporting
                  ? null
                  : (origin) => _runExport('Histórico de pedidos',
                      () => repo.exportOrders(shareOrigin: origin)),
              isLoading: _isExporting,
            ),
            _BackupTile(
              title: 'Importar histórico de pedidos',
              subtitle: 'Reconstrua pedidos de um CSV',
              icon: Icons.upload_file_rounded,
              color: cs.secondary,
              onTap: _isImporting
                  ? null
                  : (_) => _confirmAndImport('Pedidos', false, isOrders: true),
              isLoading: _isImporting,
            ),
            _BackupTile(
              title: 'Exportar relatório de vendas',
              subtitle: 'Resumo enxuto para a contabilidade',
              icon: Icons.analytics_outlined,
              color: cs.tertiary,
              onTap: _isExporting
                  ? null
                  : (origin) => _runExport('Relatório de vendas',
                      () => repo.exportSalesReport(shareOrigin: origin)),
              isLoading: _isExporting,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: cs.primary, size: 20),
              const SizedBox(width: 12),
              Text('Guia de gerenciamento de dados',
                  style: tt.labelLarge?.copyWith(
                      color: cs.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• O backup completo (.zip) é a cópia completa e restaurável — guarde uma fora do aparelho.\n'
            '• As exportações CSV abaixo são para planilhas; a importação CSV não reconstrói linhas de imposto, histórico de estoque nem registro de atividades.\n'
            '• ORDEM DE IMPORTAÇÃO CSV: Produtos → Clientes → Despesas → Pedidos.',
            style:
                tt.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, this.cs, this.tt);
  final String title;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: tt.labelSmall?.copyWith(
          color: cs.onSurfaceVariant,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _BackupTile extends StatelessWidget {
  const _BackupTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  /// Called with this tile's on-screen rectangle, which exports pass on as
  /// the share sheet's anchor (required on iPad).
  final ValueChanged<Rect>? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(shareOriginFor(context)),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: isLoading
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: color,
                        ),
                      )
                    : Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tt.titleSmall),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        )),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Auto-backup tile ─────────────────────────────────────────────────────────

/// Shown on the auto-backup tile: automatic backups skip receipt photos.
const kAutoBackupNoPhotosNote = "Backups automáticos não incluem fotos de "
    'recibos. Crie um backup na mão para salvar elas.';

class _AutoBackupTile extends ConsumerWidget {
  const _AutoBackupTile({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final enabled = ref.watch(autoBackupEnabledProvider);
    final lastAt = ref.watch(autoBackupLastAtProvider);
    final last = lastAt == null ? 'never' : autoBackupTimeText(lastAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.tertiary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    Icon(Icons.history_toggle_off_rounded, color: cs.tertiary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Backups no aparelho',
                        style: tt.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      enabled
                          ? 'Diário ao abrir · último $last · guarda $kAutoBackupKeep'
                          : 'Backup automático desligado · toque para ver',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    Text(
                      kAutoBackupNoPhotosNote,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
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
              ),
              Switch(
                value: enabled,
                onChanged: (v) => setAutoBackups(ref, v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Local snapshots sheet ────────────────────────────────────────────────────

class _LocalSnapshotsSheet extends ConsumerWidget {
  const _LocalSnapshotsSheet({required this.files, required this.onBackUp});
  final List<File> files;

  /// The screen's own "Back up everything" action.
  final void Function(Rect shareOrigin) onBackUp;

  /// The empty list's one button, by what is true: automatic backups off
  /// (turn them on, the existing setting), paused for the sample shop (no
  /// button: the sample is never backed up), or on (back up everything).
  Widget _emptyState(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(autoBackupEnabledProvider);
    final sample =
        ref.watch(settingsProvider.select((s) => s.sampleShop != null));
    if (!enabled) {
      return AppEmptyState(
        shrinkWrap: true,
        icon: Icons.history_toggle_off_rounded,
        title: kEmptyDeviceBackupsOffTitle,
        subtitle: kEmptyDeviceBackupsOffBody,
        action: AppEmptyState.button(
          key: const ValueKey('device-backups-turn-on'),
          label: kTurnOn,
          onPressed: () async {
            final nav = Navigator.of(context);
            await setAutoBackups(ref, true);
            if (context.mounted) nav.pop();
          },
        ),
      );
    }
    if (sample) {
      return const AppEmptyState(
        shrinkWrap: true,
        icon: Icons.history_toggle_off_rounded,
        title: kEmptyDeviceBackupsSampleTitle,
        subtitle: kEmptyDeviceBackupsSampleBody,
      );
    }
    return AppEmptyState(
      shrinkWrap: true,
      icon: Icons.history_toggle_off_rounded,
      title: kEmptyDeviceBackupsTitle,
      subtitle: kEmptyDeviceBackupsBody,
      action: Builder(
        builder: (btn) => AppEmptyState.button(
          key: const ValueKey('device-backups-back-up'),
          label: kBackUpEverything,
          onPressed: () {
            final origin = shareOriginFor(btn);
            Navigator.pop(context);
            onBackUp(origin);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                Text('Backups no aparelho', style: tt.titleMedium),
                const Spacer(),
                Text('${files.length} no aparelho',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          if (files.isEmpty)
            Flexible(child: _emptyState(context, ref))
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: files.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, i) {
                  final f = files[i];
                  final stat = f.statSync();
                  return ListTile(
                    leading: Icon(Icons.archive_outlined, color: cs.primary),
                    title: Text(
                      DateFormat.yMMMd().add_jm().format(stat.modified),
                    ),
                    subtitle: Text(
                      '${_BackupScreenState._fmtBytes(stat.size)} · ${p.basename(f.path)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(context, f),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

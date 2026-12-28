import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pos_app/core/database/app_database.dart';
import 'package:pos_app/core/database/daos/shifts_dao.dart';
import 'package:pos_app/core/providers/database_provider.dart';
import 'package:pos_app/core/providers/hive_provider.dart';
import 'package:pos_app/core/utils/currency_formatter.dart';
import 'package:pos_app/core/utils/money.dart';
import 'package:pos_app/features/cloud_backup/cloud_backup_entry.dart'
    show cloudBackupAfterCloseDay;
import 'package:pos_app/features/products/domain/products_provider.dart';
import 'package:pos_app/features/shifts/data/shift_service.dart';
import 'package:pos_app/features/shifts/domain/shift_summary.dart';
import 'package:pos_app/features/shifts/presentation/shift_summary_panel.dart';
import 'package:pos_app/features/shifts/shift_settings.dart';
import 'package:pos_app/features/side_nav/presentation/side_nav.dart';
import 'package:pos_app/features/guides/guides_catalog.dart';
import 'package:pos_app/features/guides/presentation/guide_target.dart';
import 'package:pos_app/shared/widgets/app_dialog.dart';

/// Parses a money field with the shared rules ([parseMoneyInput]): null
/// when empty, malformed, ambiguous ("1,234"), too precise or too large.
double? parseMoneyField(String raw, {int decimalDigits = 2}) =>
    parseMoneyInput(raw, decimalDigits: decimalDigits);

/// A plain sentence for an error shown to the shopkeeper.
String friendlyShiftError(Object e) => e is ShiftStateException
    ? 'O caixa mudou. Puxe para baixo para atualizar e tente de novo.'
    : 'Algo deu errado. Tente de novo.';

/// Close day: open the till, watch the live drawer figures, count the cash
/// and close. Selling is never blocked by any of this.
///
/// The figures are read with `previewClose` once when the screen opens, on
/// pull-to-refresh, and just before the close is confirmed — never on a
/// timer and never on each keystroke (typing only redoes the drawer
/// arithmetic on the figures already loaded).
class CloseDayScreen extends ConsumerStatefulWidget {
  const CloseDayScreen({super.key, @visibleForTesting this.now});

  /// Test seam for the current time; production leaves it null and the
  /// screen uses [DateTime.now].
  final DateTime Function()? now;

  @override
  ConsumerState<CloseDayScreen> createState() => _CloseDayScreenState();
}

class _CloseDayScreenState extends ConsumerState<CloseDayScreen> {
  final _opening = TextEditingController();
  final _paidOut = TextEditingController();
  final _counted = TextEditingController();
  final _notes = TextEditingController();

  bool _loading = true;
  bool _busy = false;
  Shift? _shift;
  ShiftFigures? _figures;
  GapInfo? _gap;
  Shift? _justClosed;

  /// Where the suggested opening cash came from (counted or not).
  String? _openingNote;

  /// When the figures were last read, for the clock and long-open notes.
  late DateTime _loadedAt = _now();

  @override
  void initState() {
    super.initState();
    _load(firstLoad: true);
  }

  @override
  void dispose() {
    _opening.dispose();
    _paidOut.dispose();
    _counted.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime _now() => (widget.now ?? DateTime.now)();

  ShiftsDao get _dao => ref.read(databaseProvider).shiftsDao;

  Future<void> _load({bool firstLoad = false}) async {
    try {
      final shift = await _dao.currentShift();
      ShiftFigures? figures;
      GapInfo? gap;
      if (shift != null) {
        figures = (await _dao.previewClose(shift.id)).figures;
      } else {
        gap = await ref.read(shiftServiceProvider).gapBeforeOpen(now: _now());
        if (firstLoad || _opening.text.isEmpty) {
          final s = await ref.read(shiftServiceProvider).suggestedOpeningCash();
          _openingNote = s?.note;
          _opening.text = s == null ? '' : s.amount.toStringAsFixed(2);
        }
      }
      if (!mounted) return;
      setState(() {
        _shift = shift;
        _figures = figures;
        _gap = gap;
        _loadedAt = _now();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _toast('Não foi possível carregar o caixa. ${friendlyShiftError(e)}');
    }
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  CurrencyFormatter get _fmt => ref.read(currencyFormatterProvider);

  double? _parse(String raw) =>
      parseMoneyField(raw, decimalDigits: _fmt.decimalDigits);

  Future<void> _open() async {
    final cash = _parse(_opening.text.isEmpty ? '0' : _opening.text);
    if (cash == null) {
      _toast(kMoneyInputHint);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(shiftServiceProvider).openTill(openingCash: cash);
      _opening.clear();
      await _load();
    } catch (e) {
      _toast('Não foi possível abrir o caixa. ${friendlyShiftError(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Builds the summary callback with everything the frozen text needs.
  Future<String Function(ShiftClose, String)> _summaryBuilder() async {
    final settings = ref.read(settingsProvider);
    final taxName = await ref
        .read(shiftServiceProvider)
        .taxName(defaultTaxId: settings.defaultTaxId);
    final fmt = _fmt;
    final columns = summaryColumnsFor(settings.printerPaperWidth);
    final shop = settings.businessNameOrDefault;
    return (close, notes) => buildShiftSummary(close,
        shopName: shop,
        taxName: taxName,
        fmt: fmt,
        columns: columns,
        notes: notes);
  }

  Future<void> _keepSeparate() async {
    setState(() => _busy = true);
    try {
      final build = await _summaryBuilder();
      await ref.read(shiftServiceProvider).keepGapSeparate(summary: build);
      _toast('Salvo como dia próprio. Veja o Histórico.');
      await _load(firstLoad: true);
    } catch (e) {
      _toast('Não foi possível salvar. ${friendlyShiftError(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  ShiftClose? _live() {
    final shift = _shift;
    final f = _figures;
    if (shift == null || f == null) return null;
    return ShiftClose(
      shiftId: shift.id,
      openingCash: shift.openingCash,
      paidOut: _parse(_paidOut.text) ?? 0,
      countedCash: _parse(_counted.text),
      figures: f,
    );
  }

  bool get _hasCount => _parse(_counted.text) != null;

  Future<void> _closeDay() async {
    final shift = _shift!;
    final paid = _parse(_paidOut.text.isEmpty ? '0' : _paidOut.text);
    final counted = _parse(_counted.text);
    if (paid == null || counted == null) {
      _toast(kMoneyInputHint);
      return;
    }
    setState(() => _busy = true);
    try {
      // Fresh figures for the confirm: sales may have been made since the
      // screen opened.
      final fresh = await _dao.previewClose(shift.id,
          paidOut: paid, countedCash: counted);
      if (!mounted) return;
      setState(() => _figures = fresh.figures);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AppDialog(
          title: const Text('Fechar o dia?'),
          content: Text(
            'Dinheiro esperado ${_fmt.format(fresh.expectedCash)}\n'
            'Dinheiro contado ${_fmt.format(counted)}\n'
            '${_overShortText(fresh)}\n\n'
            'O dia será fechado e não pode ser reaberto.',
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            GuideTarget(
              id: kTargetConfirmClose,
              child: FilledButton(
                  key: const ValueKey('confirm-close'),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Fechar o dia')),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final build = await _summaryBuilder();
      final notes = _notes.text.trim();
      await _dao.closeShift(
        shift.id,
        countedCash: counted,
        paidOut: paid,
        notes: notes.isEmpty ? null : notes,
        summary: (c) => build(c, notes),
      );
      final closed = await _dao.lastClosedShift();
      if (!mounted) return;
      _paidOut.clear();
      _counted.clear();
      _notes.clear();
      setState(() => _justClosed = closed);
      // Cloud backup on (iOS, signed in): back the closed day up.
      // Otherwise nothing happens and nothing is sent.
      cloudBackupAfterCloseDay(context);
    } catch (e) {
      _toast('Não foi possível fechar o dia. ${friendlyShiftError(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _overShortText(ShiftClose c) {
    final cents = c.overShortCents;
    if (cents == null) return kNotCounted;
    final label = overShortLabel(cents);
    return cents == 0 ? label : '$label ${_fmt.format(c.overShort!.abs())}';
  }

  void _done() {
    setState(() {
      _justClosed = null;
      _loading = true;
    });
    _load(firstLoad: true);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild if the gate flips while the screen is up.
    ref.watch(endOfDayEnabledProvider);
    return Scaffold(
      drawer: const PosDrawer(),
      appBar: AppBar(
        title: const Text('Fechar o dia'),
        actions: [
          TextButton(
            key: const ValueKey('open-history'),
            onPressed: () => context.push(kCloseDayHistoryRoute),
            child: const Text('Histórico'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                // A new list (scrolled to the top) when the form becomes
                // the summary, or back: the old offset would open the
                // shorter summary scrolled past its heading.
                key: ValueKey(_justClosed != null ? 'summary' : 'form'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: _justClosed != null
                    ? _afterClose(_justClosed!)
                    : (_shift == null ? _openForm() : _openDay()),
              ),
            ),
    );
  }

  // ── No shift open ────────────────────────────────────────────────────────

  List<Widget> _openForm() {
    final tt = Theme.of(context).textTheme;
    final msg = gapMessage(_gap);
    return [
      Text('Abrir o caixa', style: tt.titleLarge),
      const SizedBox(height: 4),
      // No earlier close (gapBeforeOpen is null): the first day ever, whose
      // window starts at its own opening.
      Text(_gap == null ? kFirstDayNote : kTillClosedNote,
          key: const ValueKey('open-note')),
      ..._clockNote(_gap?.from),
      const SizedBox(height: 16),
      if (msg != null) ...[
        Card(
          key: const ValueKey('gap-card'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg, key: const ValueKey('gap-message')),
                if (_gap!.canKeepSeparate) ...[
                  const SizedBox(height: 8),
                  const Text(
                      'Faz muito tempo. Você pode salvar eles como um '
                      'dia fechado próprio.'),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const ValueKey('keep-separate'),
                    onPressed: _busy ? null : _keepSeparate,
                    child: const Text('Manter separados'),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
      _moneyField(_opening, 'Dinheiro de abertura',
          helper: _openingNote, onChanged: (_) => setState(() {})),
      const SizedBox(height: 16),
      GuideTarget(
        id: kTargetOpenTill,
        child: FilledButton(
          key: const ValueKey('open-till'),
          onPressed: _busy ? null : _open,
          child: const Text('Abrir'),
        ),
      ),
    ];
  }

  List<Widget> _clockNote(DateTime? windowStart) {
    final note = clockBehindNote(_loadedAt, windowStart);
    if (note == null) return const [];
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(note,
            key: const ValueKey('clock-behind-note'),
            style: tt.bodyMedium?.copyWith(color: cs.error)),
      ),
    ];
  }

  // ── Shift open ───────────────────────────────────────────────────────────

  List<Widget> _openDay() {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final shift = _shift!;
    final live = _live()!;
    final f = live.figures;
    final fmt = _fmt;
    final negative = f.netSales < 0 || f.netTax < 0;

    Widget row(String label, String value, {bool bold = false, Key? key}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: bold
                          ? tt.bodyLarge?.copyWith(fontWeight: FontWeight.w700)
                          : tt.bodyLarge)),
              Text(value,
                  key: key,
                  style: bold
                      ? tt.bodyLarge?.copyWith(fontWeight: FontWeight.w700)
                      : tt.bodyLarge),
            ],
          ),
        );

    return [
      Text('Aberto desde ${summaryTime(shift.openedAt)}', style: tt.titleLarge),
      Text('Puxe para baixo para atualizar os números.',
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      if (longOpenNote(f.from, _loadedAt) case final long?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(long, key: const ValueKey('long-open-note')),
        ),
      ..._clockNote(f.from),
      const SizedBox(height: 16),
      row('Vendas líquidas', fmt.format(f.netSales),
          key: const ValueKey('net-sales')),
      row('Pedidos', '${f.sales.count}'),
      if (negative)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(kBelowZeroNote,
              key: const ValueKey('below-zero-note'),
              style: tt.bodySmall?.copyWith(color: cs.error)),
        ),
      const Divider(height: 24),
      Text('Gaveta do caixa', style: tt.titleMedium),
      row('Dinheiro de abertura', fmt.format(live.openingCash)),
      row('Vendas em dinheiro', fmt.format(f.cashSales)),
      if (f.cashTips != 0) row('Gorjetas em dinheiro', fmt.format(f.cashTips)),
      row('Estornos em dinheiro', fmt.format(f.refunds.cash.amount)),
      row('Cancelamentos em dinheiro', fmt.format(f.voids.cash.amount)),
      if (f.cashTipsReturned != 0)
        row('Gorjetas em dinheiro devolvidas', fmt.format(f.cashTipsReturned)),
      row('Saídas', fmt.format(live.paidOut)),
      row('Dinheiro esperado', fmt.format(live.expectedCash),
          bold: true, key: const ValueKey('expected')),
      const SizedBox(height: 12),
      _moneyField(_paidOut, 'Saídas', onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      _moneyField(_counted, 'Dinheiro contado', onChanged: (_) => setState(() {})),
      const SizedBox(height: 8),
      if (live.overShortCents case final cents?)
        row(overShortLabel(cents),
            cents == 0 ? '' : fmt.format(live.overShort!.abs()),
            bold: true, key: const ValueKey('over-short'))
      else
        Text('Digite o dinheiro contado para ver sobra ou falta.',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('notes'),
        controller: _notes,
        maxLines: 3,
        decoration: const InputDecoration(
            labelText: 'Observações (opcional)', border: OutlineInputBorder()),
      ),
      const SizedBox(height: 16),
      GuideTarget(
        id: kTargetCloseDay,
        child: FilledButton(
          key: const ValueKey('close-day'),
          onPressed: (_busy || !_hasCount) ? null : _closeDay,
          child: const Text('Fechar o dia'),
        ),
      ),
    ];
  }

  // ── After close ──────────────────────────────────────────────────────────

  List<Widget> _afterClose(Shift closed) {
    final tt = Theme.of(context).textTheme;
    return [
      Text('Dia fechado', style: tt.titleLarge),
      const SizedBox(height: 12),
      ShiftSummaryPanel(
        text: closed.summaryText ?? '',
        subject:
            'Fim do dia, ${summaryTime(closed.closedAt ?? closed.openedAt)}',
      ),
      const SizedBox(height: 16),
      OutlinedButton(
        key: const ValueKey('done'),
        onPressed: _done,
        child: const Text('Pronto'),
      ),
    ];
  }

  Widget _moneyField(TextEditingController c, String label,
          {String? helper, ValueChanged<String>? onChanged}) =>
      TextField(
        key: ValueKey('field-$label'),
        controller: c,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
        ],
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          errorText: c.text.trim().isEmpty || _parse(c.text) != null
              ? null
              : kMoneyInputHint,
          border: const OutlineInputBorder(),
        ),
      );
}

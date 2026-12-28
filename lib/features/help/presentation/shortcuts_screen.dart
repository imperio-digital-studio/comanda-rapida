import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pos_app/core/providers/hive_provider.dart';
import 'package:pos_app/core/theme/tokens.dart';
import 'package:pos_app/features/side_nav/presentation/side_nav.dart';

class ShortcutsScreen extends ConsumerWidget {
  const ShortcutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // Destinations switched off in Features are not listed.
    final flags = ref.watch(featureFlagsProvider);

    return Scaffold(
      drawer: const PosDrawer(),
      appBar: AppBar(title: const Text('Atalhos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('Navegação', tt, cs),
          _ShortcutRow(
              keys: const ['⌘', 'H'], label: 'Comanda (início)', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', 'P'], label: 'Produtos', tt: tt, cs: cs),
          _ShortcutRow(keys: const ['⌘', 'O'], label: 'Pedidos', tt: tt, cs: cs),
          if (flags.customers)
            _ShortcutRow(
                keys: const ['⌘', 'U'], label: 'Clientes', tt: tt, cs: cs),
          if (flags.tables)
            _ShortcutRow(
                keys: const ['⌘', 'T'], label: 'Mesas', tt: tt, cs: cs),
          if (flags.expenses)
            _ShortcutRow(
                keys: const ['⌘', 'E'], label: 'Despesas', tt: tt, cs: cs),
          if (flags.stockTracking)
            _ShortcutRow(
                keys: const ['⌘', 'I'], label: 'Estoque', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', ','], label: 'Configurações', tt: tt, cs: cs),
          const SizedBox(height: 20),
          _SectionHeader('Tela da comanda', tt, cs),
          _ShortcutRow(
              keys: const ['⌘', 'F'], label: 'Focar a busca', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['Esc'], label: 'Limpar busca', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', 'Enter'], label: 'Abrir comanda', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', 'K'], label: 'Limpar comanda', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', 'G'],
              label: 'Alternar grade / lista',
              tt: tt,
              cs: cs),
          const SizedBox(height: 20),
          _SectionHeader('Produtos', tt, cs),
          _ShortcutRow(
              keys: const ['⌘', 'N'], label: 'Novo produto', tt: tt, cs: cs),
          const SizedBox(height: 20),
          _SectionHeader('Geral', tt, cs),
          _ShortcutRow(
              keys: const ['⌘', 'W'], label: 'Fechar / Voltar', tt: tt, cs: cs),
          _ShortcutRow(
              keys: const ['⌘', 'S'],
              label: 'Atalhos de teclado',
              tt: tt,
              cs: cs),
          _ShortcutRow(
              keys: const ['⌘', '⇧', '/'],
              label: 'Atalhos de teclado',
              tt: tt,
              cs: cs),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Atalhos de teclado funcionam no Mac e no iPad com teclado. '
                    'Um atalho para uma função desligada em Funções '
                    'abre a Comanda no lugar.',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text, this.tt, this.cs);
  final String text;
  final TextTheme tt;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(
          text.toUpperCase(),
          style: tt.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      );
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({
    required this.keys,
    required this.label,
    required this.tt,
    required this.cs,
  });
  final List<String> keys;
  final String label;
  final TextTheme tt;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: tt.bodyMedium),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: keys.map((k) => _KeyChip(k, cs, tt)).toList(),
            ),
          ],
        ),
      );
}

class _KeyChip extends StatelessWidget {
  const _KeyChip(this.key_, this.cs, this.tt);
  final String key_;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Text(
          key_,
          style: tt.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFamily: AppFonts.mono,
            fontFamilyFallback: AppFonts.monoFallback,
          ),
        ),
      );
}

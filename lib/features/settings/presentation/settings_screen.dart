import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pos_app/core/providers/hive_provider.dart';

import 'package:pos_app/features/sample_shop/presentation/try_sample_shop_tile.dart';
import 'package:pos_app/features/settings/presentation/widgets/appearance_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/apoiar_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/backup_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/currency_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/danger_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/inventory_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/invoice_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/printer_section.dart';
import 'package:pos_app/features/settings/presentation/widgets/settings_section_header.dart';
import 'package:pos_app/features/settings/presentation/widgets/store_profile_section.dart';
import 'package:pos_app/features/side_nav/presentation/side_nav.dart';

/// Settings hub: shop-wide items only. A feature's own settings live on its
/// side-nav screen (Tax, Tips, Loyalty).
/// Each section (and the sheet it opens) lives in
/// `widgets/<name>_section.dart`; this file only lays them out.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Sections of switched-off features are not built.
    final stock = ref.watch(featureOnProvider(Feature.stockTracking));
    return Scaffold(
      drawer: const PosDrawer(),
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        children: [
          const SettingsSectionHeader('Perfil da loja'),
          const StoreProfileSection(),
          const SettingsSectionHeader('Moeda'),
          const CurrencySection(),
          const SettingsSectionHeader('Recibos'),
          const InvoiceSection(),
          if (stock) ...const [
            SettingsSectionHeader('Estoque'),
            InventorySection(),
          ],
          const SettingsSectionHeader('Aparência'),
          const AppearanceSection(),
          const SettingsSectionHeader('Apoiar o app'),
          const ApoiarSection(),
          const SizedBox(height: 24),
          Center(child: Image.asset('assets/images/logo-imperio-digital.png', height: 72)),
          const Center(child: Text('Império Digital', style: TextStyle(fontWeight: FontWeight.bold))),
          const Center(child: Text('Estúdio independente de apps gratuitos')),
          const SettingsSectionHeader('Equipamentos'),
          const PrinterSection(),
          const SettingsSectionHeader('Dados e backup'),
          const BackupSection(),
          const TrySampleShopTile(),
          const SettingsSectionHeader('Zona de perigo'),
          const DangerSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'package:pos_app/core/build_flags.dart' show cloudBackupAvailable;

/// Every optional part of the app that the shopkeeper can switch off in
/// Features, so the app stays as small as their shop needs.
///
/// Everything not listed here is always on (catalogue, cart, cash and card
/// payment, receipts, order history, refunds, core reports, backup, printer
/// setup and manual print, audit log, settings, help).
///
/// Order matters: it is the order of the Features screen, and a child is
/// listed straight after its parent.
///
enum Feature {
  customers('Clientes', 'Mantenha uma lista de clientes e adicione um cliente à venda.'),
  loyalty('Pontos de fidelidade',
      'Clientes ganham pontos nas vendas e gastam no pagamento.',
      parent: Feature.customers),
  heldTickets('Comandas guardadas', 'Guarde uma venda como comanda e termine depois.'),
  tables('Mesas', 'Dê uma mesa à comanda, para atender mesas.',
      parent: Feature.heldTickets),
  discounts('Descontos', 'Tire um valor ou uma porcentagem da venda.'),
  taxes('Impostos', 'Adicione imposto às vendas e mantenha uma lista de alíquotas.'),
  tips('Gorjetas', 'Adicione gorjeta no pagamento e acompanhe as gorjetas nos relatórios.',
      defaultOn: false),
  endOfDay('Fechamento do dia',
      'Conte o caixa, feche o dia e veja ou compartilhe um resumo.',
      defaultOn: false),
  stockTracking('Controle de estoque',
      'Conte o estoque, baixe a cada venda e mostre aviso de estoque baixo.'),
  bundles('Combos', 'Venda um produto feito de outros produtos.',
      parent: Feature.stockTracking),
  units('Unidades', 'Venda um produto também em outra unidade, como caixa ou dúzia.'),
  costProfit('Custo e lucro',
      'Registre preços de compra e veja o custo das mercadorias e o lucro líquido.'),
  expenses('Despesas', 'Registre as despesas da loja e desconte do lucro.'),
  dashboardExtras('Extras dos relatórios',
      'Gráfico de vendas, formas de pagamento e produtos mais vendidos em Relatórios.'),
  csvImportExport('Importar e exportar CSV',
      'Mova produtos, clientes, despesas e pedidos em arquivos CSV.'),
  autoPrint('Imprimir recibo automático',
      'Imprima o recibo assim que a venda for paga. Imprimir na mão sempre funciona.'),
  reviewReminder('Lembrete de avaliação',
      'De vez em quando, depois de uma venda, peça uma avaliação na loja ou uma opinião.'),
  usageCounting('Contagem de uso',
      'Conte quais funções você usa. As contagens ficam neste aparelho e nos seus backups.'),
  whatsNew('Mostrar as novidades depois de atualizar',
      'Depois de uma atualização grande, mostre o que mudou, uma vez. As novidades em Suporte sempre funcionam.'),
  themeToggle('Botão dia/noite',
      'Um botão de sol/lua no topo da tela de vendas para trocar entre claro e escuro.'),
  guides('Guias',
      'Aprenda uma tarefa seguindo o ponto laranja pelas telas de verdade. '
          'Em Ajuda > Aprender.'),
  // Exists only in a cloud build on a device with store purchases (see
  // [available]); never in a preset or kAlwaysSuggested.
  cloudBackup('Backup na nuvem',
      'Guarda uma cópia da sua loja no nosso servidor. Opcional e pago. Não é '
          'criptografado pelo app.',
      defaultOn: false);

  const Feature(
    this.label,
    this.description, {
    this.parent,
    this.defaultOn = true,
  });

  /// Name on the Features screen.
  final String label;

  /// One plain line on what it does.
  final String description;

  /// The feature this one needs: it is off whenever its parent is off.
  final Feature? parent;

  /// The value when nothing is stored yet (an upgrade, or a skipped setup):
  /// on for every feature that existed before, off for a later one that
  /// must not appear by itself (Tips).
  final bool defaultOn;

  /// Whether this feature exists on this install. Every feature does,
  /// except [cloudBackup] outside a cloud build with store purchases: then
  /// it has no row anywhere and is always off.
  bool get available => this != Feature.cloudBackup || cloudBackupAvailable;

  /// The features that exist on this install ([available]), in order: what
  /// the Features screen and the setup suggestions list.
  static List<Feature> get shown =>
      [for (final f in Feature.values) if (f.available) f];
}

/// Settings-box key of the stored switches: a map of [Feature.name] → bool.
/// Loyalty is not in it: `kLoyaltyEnabled` stays its source of truth.
const kFeaturesKey = 'features_v1';

/// The feature switches, read once from the settings box with the rest of
/// `AppSettings`.
///
/// [stored] is what each switch says; the getters ([isOn], [customers], …)
/// are the EFFECTIVE values — the own switch AND every parent's. A child's
/// stored value survives its parent being switched off, so turning
/// Customers back on brings Loyalty back as it was.
@immutable
class FeatureFlags {
  FeatureFlags._(this._own) : _on = _effective(_own);

  /// Every feature at its default.
  factory FeatureFlags.defaults({bool loyalty = false}) =>
      FeatureFlags.fromStored(const {}, loyalty: loyalty);

  /// From the `features_v1` map (anything not a bool, or missing, is the
  /// default) and the loyalty switch.
  factory FeatureFlags.fromStored(Map<Object?, Object?> raw,
          {required bool loyalty}) =>
      FeatureFlags._(List.unmodifiable([
        for (final f in Feature.values)
          if (f == Feature.loyalty)
            loyalty
          else
            switch (raw[f.name]) { final bool v => v, _ => f.defaultOn },
      ]));

  /// Every switch exactly as given; features left out are off.
  factory FeatureFlags.only(Set<Feature> on) => FeatureFlags._(
      List.unmodifiable([for (final f in Feature.values) on.contains(f)]));

  final List<bool> _own;
  final List<bool> _on;

  static List<bool> _effective(List<bool> own) {
    final on = List<bool>.filled(own.length, false);
    // Parents are declared before their children, so one pass is enough.
    for (final f in Feature.values) {
      final p = f.parent;
      on[f.index] =
          own[f.index] && (p == null || on[p.index]) && f.available;
    }
    return List.unmodifiable(on);
  }

  /// What [f]'s own switch says, whatever its parent says.
  bool stored(Feature f) => _own[f.index];

  /// Whether [f] is on: its own switch and its parent's.
  bool isOn(Feature f) => _on[f.index];

  /// A copy with [f]'s own switch set to [on].
  FeatureFlags withStored(Feature f, bool on) =>
      FeatureFlags._(List.unmodifiable([..._own]..[f.index] = on));

  /// The `features_v1` map to store: every switch but loyalty.
  Map<String, bool> toStored() => {
        for (final f in Feature.values)
          if (f != Feature.loyalty) f.name: _own[f.index],
      };

  bool get customers => isOn(Feature.customers);
  bool get loyalty => isOn(Feature.loyalty);
  bool get heldTickets => isOn(Feature.heldTickets);
  bool get tables => isOn(Feature.tables);
  bool get discounts => isOn(Feature.discounts);
  bool get taxes => isOn(Feature.taxes);
  bool get tips => isOn(Feature.tips);
  bool get endOfDay => isOn(Feature.endOfDay);
  bool get stockTracking => isOn(Feature.stockTracking);
  bool get bundles => isOn(Feature.bundles);
  bool get units => isOn(Feature.units);
  bool get costProfit => isOn(Feature.costProfit);
  bool get expenses => isOn(Feature.expenses);
  bool get dashboardExtras => isOn(Feature.dashboardExtras);
  bool get csvImportExport => isOn(Feature.csvImportExport);
  bool get autoPrint => isOn(Feature.autoPrint);
  bool get reviewReminder => isOn(Feature.reviewReminder);
  bool get usageCounting => isOn(Feature.usageCounting);
  bool get guides => isOn(Feature.guides);
  bool get cloudBackup => isOn(Feature.cloudBackup);

  @override
  bool operator ==(Object other) =>
      other is FeatureFlags && listEquals(other._own, _own);

  @override
  int get hashCode => Object.hashAll(_own);

  @override
  String toString() => 'FeatureFlags(${[
        for (final f in Feature.values)
          if (isOn(f)) f.name
      ].join(', ')})';
}

/// The parts of Open POS a shopkeeper can ask us to improve. Every
/// [UsageEvent] belongs to exactly one of them.
enum FeatureArea {
  selling('Vendas'),
  receiptsPrinting('Recibos e impressão'),
  productsStock('Produtos e estoque'),
  customersLoyalty('Clientes e fidelidade'),
  reports('Relatórios'),
  expenses('Despesas'),
  backup('Backup'),
  importExport('Importar/exportar'),
  other('Outros');

  const FeatureArea(this.label);

  /// Fixed UI label; also the only way an area appears in a usage summary.
  final String label;
}

/// Everything the on-device usage counter can count. Counters are keyed by
/// this enum ONLY (its `name` is the Hive key and the label in the summary),
/// so no free-form key or value can ever be stored or sent.
///
/// `screen…` events count a screen being opened (see [usageEventForRoute]);
/// the rest are counted where the action completes.
enum UsageEvent {
  // Selling
  screenSell(FeatureArea.selling),
  screenPayment(FeatureArea.selling),
  screenOrders(FeatureArea.selling),
  screenOrderDetail(FeatureArea.selling),
  screenTables(FeatureArea.selling),
  saleCompleted(FeatureArea.selling),
  refundIssued(FeatureArea.selling),
  orderVoided(FeatureArea.selling),
  ticketHeld(FeatureArea.selling),
  discountApplied(FeatureArea.selling),
  productSearched(FeatureArea.selling),

  // Receipts & printing
  screenReceipt(FeatureArea.receiptsPrinting),
  screenPrinterSetup(FeatureArea.receiptsPrinting),
  receiptPrinted(FeatureArea.receiptsPrinting),
  receiptShared(FeatureArea.receiptsPrinting),

  // Products & stock
  screenProducts(FeatureArea.productsStock),
  screenProductForm(FeatureArea.productsStock),
  screenCategories(FeatureArea.productsStock),
  screenInventory(FeatureArea.productsStock),

  // Customers & loyalty
  screenCustomers(FeatureArea.customersLoyalty),
  customerAddedToSale(FeatureArea.customersLoyalty),
  loyaltyPointsRedeemed(FeatureArea.customersLoyalty),

  // Reports
  reportViewed(FeatureArea.reports),

  // Expenses
  screenExpenses(FeatureArea.expenses),
  expenseAdded(FeatureArea.expenses),

  // Backup
  screenBackup(FeatureArea.backup),
  backupCreated(FeatureArea.backup),
  backupRestored(FeatureArea.backup),

  // Import/export
  csvImported(FeatureArea.importExport),
  csvExported(FeatureArea.importExport),

  // Other
  screenSettings(FeatureArea.other),
  screenStoreProfile(FeatureArea.other),
  screenTaxSettings(FeatureArea.other),
  screenAuditLog(FeatureArea.other),
  screenHelp(FeatureArea.other);

  const UsageEvent(this.area);

  final FeatureArea area;

  /// Nome legível em português, para a tela de uso e o resumo enviado.
  String get label => switch (this) {
        UsageEvent.screenSell => 'Tela da comanda',
        UsageEvent.screenPayment => 'Tela de pagamento',
        UsageEvent.screenOrders => 'Tela de pedidos',
        UsageEvent.screenOrderDetail => 'Tela de detalhe do pedido',
        UsageEvent.screenTables => 'Tela de mesas',
        UsageEvent.saleCompleted => 'Venda concluída',
        UsageEvent.refundIssued => 'Estorno feito',
        UsageEvent.orderVoided => 'Pedido cancelado',
        UsageEvent.ticketHeld => 'Comanda guardada',
        UsageEvent.discountApplied => 'Desconto aplicado',
        UsageEvent.productSearched => 'Produto buscado',
        UsageEvent.screenReceipt => 'Tela do recibo',
        UsageEvent.screenPrinterSetup => 'Tela da impressora',
        UsageEvent.receiptPrinted => 'Recibo impresso',
        UsageEvent.receiptShared => 'Recibo compartilhado',
        UsageEvent.screenProducts => 'Tela de produtos',
        UsageEvent.screenProductForm => 'Tela de formulário de produto',
        UsageEvent.screenCategories => 'Tela de categorias',
        UsageEvent.screenInventory => 'Tela de estoque',
        UsageEvent.screenCustomers => 'Tela de clientes',
        UsageEvent.customerAddedToSale => 'Cliente adicionado à venda',
        UsageEvent.loyaltyPointsRedeemed => 'Pontos de fidelidade usados',
        UsageEvent.reportViewed => 'Relatório visto',
        UsageEvent.screenExpenses => 'Tela de despesas',
        UsageEvent.expenseAdded => 'Despesa adicionada',
        UsageEvent.screenBackup => 'Tela de backup',
        UsageEvent.backupCreated => 'Backup criado',
        UsageEvent.backupRestored => 'Backup restaurado',
        UsageEvent.csvImported => 'CSV importado',
        UsageEvent.csvExported => 'CSV exportado',
        UsageEvent.screenSettings => 'Tela de configurações',
        UsageEvent.screenStoreProfile => 'Tela de perfil da loja',
        UsageEvent.screenTaxSettings => 'Tela de impostos',
        UsageEvent.screenAuditLog => 'Tela de registro de atividades',
        UsageEvent.screenHelp => 'Tela de ajuda',
      };

  /// The events of [area], in declaration order.
  static List<UsageEvent> of(FeatureArea area) => [
        for (final e in values)
          if (e.area == area) e
      ];
}

/// Screen-open event for a go_router route template (`fullPath`), or null
/// for routes that are not counted (onboarding, the cart sheet, this
/// feedback screen itself, theme preview).
UsageEvent? usageEventForRoute(String? fullPath) => switch (fullPath) {
      '/pos' => UsageEvent.screenSell,
      '/payment' => UsageEvent.screenPayment,
      '/orders' => UsageEvent.screenOrders,
      '/orders/:id' => UsageEvent.screenOrderDetail,
      '/tables' => UsageEvent.screenTables,
      '/receipt/:orderId' => UsageEvent.screenReceipt,
      '/settings/printer' => UsageEvent.screenPrinterSetup,
      '/products' => UsageEvent.screenProducts,
      '/products/add' || '/products/:id' => UsageEvent.screenProductForm,
      '/categories' => UsageEvent.screenCategories,
      '/inventory' => UsageEvent.screenInventory,
      '/customers' => UsageEvent.screenCustomers,
      '/reports' => UsageEvent.reportViewed,
      '/expenses' => UsageEvent.screenExpenses,
      '/settings/backup' => UsageEvent.screenBackup,
      '/settings' => UsageEvent.screenSettings,
      '/settings/profile' => UsageEvent.screenStoreProfile,
      '/tax' => UsageEvent.screenTaxSettings,
      '/audit' => UsageEvent.screenAuditLog,
      '/help/support' ||
      '/help/learn' ||
      '/help/shortcuts' =>
        UsageEvent.screenHelp,
      _ => null,
    };

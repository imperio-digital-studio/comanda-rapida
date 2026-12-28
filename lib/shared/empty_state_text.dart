/// Every empty-screen title, sentence and button label in one place, so the
/// wording is cheap to change. Global wording, sentence case for buttons.
///
/// The Cloud backup strings live in `lib/features/cloud_backup` instead:
/// that module must stay compiled out of the offline build and nothing
/// outside it may import it.
library;

/// Route extra for Customers, Tables and Tax when a cart row opens them: the
/// screen then shows a back button (the cart is kept) instead of the menu.
const kBackToCartExtra = 'back-to-cart';

// ── Buttons ──────────────────────────────────────────────────────────────────
const kAddProduct = 'Adicionar produto';
const kAddCategory = 'Adicionar categoria';
const kAddCustomer = 'Adicionar cliente';
const kAddExpense = 'Adicionar despesa';
const kAddTaxRate = 'Adicionar alíquota';
const kAddTable = 'Adicionar mesa';
const kStartSale = 'Começar uma venda';
const kBrowseProducts = 'Ver produtos';
const kCloseDayButton = 'Fechar o dia';
const kBackUpEverything = 'Fazer backup de tudo';
const kTurnOn = 'Ligar';
const kClearSearch = 'Limpar busca';
const kClearFilter = 'Limpar filtro';
const kClearFilters = 'Limpar filtros';

// ── Sales ────────────────────────────────────────────────────────────────────
const kEmptySalesTitle = 'Ainda sem produtos';
const kEmptySalesBody = 'Adicione um produto para fazer sua primeira venda.';

// ── Products ─────────────────────────────────────────────────────────────────
const kEmptyProductsTitle = 'Ainda sem produtos';
const kEmptyProductsBody = 'Tudo que você vende está listado aqui.';

// ── Inventory ────────────────────────────────────────────────────────────────
const kEmptyInventoryTitle = 'Ainda sem produtos';
const kEmptyInventoryBody = 'Veja quanto resta de cada produto.';
const kEmptyInventoryNoneTrackedTitle = 'Ainda sem estoque controlado';

// ── Categories ───────────────────────────────────────────────────────────────
const kEmptyCategoriesTitle = 'Ainda sem categorias';
const kEmptyCategoriesBody = 'Agrupe seus produtos para achar mais rápido.';

// ── Customers ────────────────────────────────────────────────────────────────
const kEmptyCustomersTitle = 'Ainda sem clientes';
const kEmptyCustomersBody = "Mantenha os dados dos seus clientes frequentes aqui.";

// ── Orders ───────────────────────────────────────────────────────────────────
const kEmptyOrdersTitle = 'Ainda sem pedidos';
const kEmptyOrdersBody = 'Cada venda que você conclui fica salva aqui.';

// ── Expenses ─────────────────────────────────────────────────────────────────
const kEmptyExpensesTitle = 'Ainda sem despesas';
const kEmptyExpensesBody = 'Registre o que você gasta para tocar seu negócio.';

// ── Tax ──────────────────────────────────────────────────────────────────────
const kEmptyTaxTitle = 'Ainda sem alíquotas de imposto';
const kEmptyTaxBody = 'Adicione os impostos que você cobra nas vendas.';

// ── Tables ───────────────────────────────────────────────────────────────────
const kEmptyTablesTitle = 'Ainda sem mesas';
const kEmptyTablesBody = 'Acompanhe para qual mesa é cada pedido.';

// ── Cart ─────────────────────────────────────────────────────────────────────
const kEmptyCartTitle = 'Sua comanda está vazia';
const kEmptyCartBody = 'Itens que você adiciona a esta venda aparecem aqui.';

// ── Reports ──────────────────────────────────────────────────────────────────
String emptyReportsTitle(String period) => 'Sem vendas: $period';
const kEmptyReportsNeverSoldBody =
    'Seus totais de vendas deste período aparecem aqui.';

// ── Past closes ──────────────────────────────────────────────────────────────
const kEmptyClosesTitle = 'Ainda sem dias fechados';
const kEmptyClosesBody = 'Cada dia que você fecha fica salvo aqui com os totais.';

// ── Held tickets ─────────────────────────────────────────────────────────────
const kEmptyHeldTitle = 'Sem comandas guardadas';
const kEmptyHeldBody = 'Guarde uma venda para terminar depois.';
const kEmptyArchivedTitle = 'Sem comandas arquivadas';
const kEmptyArchivedBody = 'Comandas que você arquiva ficam aqui.';

// ── Audit log ────────────────────────────────────────────────────────────────
const kEmptyAuditTitle = 'Ainda sem atividades';
const kEmptyAuditBody = 'Ações importantes na sua loja são registradas aqui.';

// ── Device backups ───────────────────────────────────────────────────────────
const kEmptyDeviceBackupsTitle = 'Ainda sem backups automáticos';
const kEmptyDeviceBackupsBody = 'Quando sua loja tiver dados, um backup é feito '
    'quando você abre o app, no máximo uma vez por dia.';
const kEmptyDeviceBackupsOffTitle = 'Backups automáticos estão desligados';
const kEmptyDeviceBackupsOffBody =
    'Ligue eles para manter uma cópia da sua loja neste aparelho.';
const kEmptyDeviceBackupsSampleTitle = 'Backups automáticos estão pausados';
const kEmptyDeviceBackupsSampleBody =
    'Eles voltam quando você sai da loja de exemplo.';

// ── Bundle components ────────────────────────────────────────────────────────
const kEmptyComponentsTitle = 'Ainda sem itens adicionados';
const kEmptyComponentsBody = 'Adicione os produtos que formam este combo.';
const kPickerNoProducts = 'Ainda sem produtos';
const kPickerNoMatch = 'Nenhum produto bate com sua busca';

// ── No search or filter results (no teaching sentence) ───────────────────────
// Says "search" only when a search is all that is set.
const kNoFavoritesHint = 'Ainda sem favoritos — toque na estrela em qualquer produto';
const kNoResults = 'Sem resultados';
const kNoProductsMatchSearch = 'Nenhum produto bate com sua busca';
const kNoProductsMatchFilter = 'Nenhum produto bate com este filtro';
const kNoCustomersMatch = 'Nenhum cliente bate com sua busca';
const kNoExpensesInCategory = 'Sem despesas nesta categoria';
String noOrdersMatch(String query) => 'Nenhum pedido bate com "$query"';

// ── Dead-end rows and pickers on the cart ────────────────────────────────────
const kNoTablesDefined = 'Nenhuma mesa definida';
const kNoTaxRatesConfigured = 'Nenhuma alíquota configurada';

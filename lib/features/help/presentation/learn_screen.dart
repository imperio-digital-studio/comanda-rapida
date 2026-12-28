import 'package:flutter/material.dart';
import 'package:pos_app/features/guides/presentation/guides_section.dart';
import 'package:pos_app/features/help/presentation/article_detail_screen.dart';
import 'package:pos_app/features/side_nav/presentation/side_nav.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      drawer: const PosDrawer(),
      appBar: AppBar(title: const Text('Aprender')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Guides, when switched on: learn a task by doing it.
          const GuidesSection(),
          for (final a in _articles)
            _ArticleCard(
              category: a.category,
              title: a.title,
              description: a.description,
              readTime: a.readTime,
              icon: a.icon,
              cs: cs,
              tt: tt,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ArticleDetailScreen(
                    category: a.category,
                    title: a.title,
                    icon: a.icon,
                    readTime: a.readTime,
                    sections: a.sections,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Article data ──────────────────────────────────────────────────────────────

class _Article {
  const _Article({
    required this.category,
    required this.title,
    required this.description,
    required this.readTime,
    required this.icon,
    required this.sections,
  });
  final String category;
  final String title;
  final String description;
  final String readTime;
  final IconData icon;
  final List<ArticleSection> sections;
}

final _articles = <_Article>[
  const _Article(
    category: 'Primeiros passos',
    title: 'Configurando sua loja',
    description: 'Defina o nome da loja, a moeda e o imposto.',
    readTime: '2 min',
    icon: Icons.store_outlined,
    sections: [
      ArticleSection(
        heading: 'Abrir configurações da loja',
        steps: [
          'Toque no menu ☰ no canto superior esquerdo para abrir a barra lateral.',
          'Selecione "Configurações" no menu de navegação.',
          'Toque no cartão "Perfil da loja" para abrir os dados da sua loja.',
        ],
      ),
      ArticleSection(
        heading: 'Configure sua loja',
        steps: [
          'Digite o nome do seu negócio — ele aparece nos recibos.',
          'Se quiser, adicione um slogan, número de inscrição fiscal, telefone e endereço, depois toque em "Salvar perfil".',
          'De volta em Configurações, toque em "Moeda" na seção Moeda e escolha sua moeda. Todos os preços e totais aparecem na sua moeda.',
        ],
        tip: 'Você pode mudar esses dados quando quiser em Configurações.',
      ),
      ArticleSection(
        heading: 'Defina suas alíquotas de imposto',
        steps: [
          'Impostos precisam estar ligados (ligue Impostos em Funções).',
          'O país que você escolheu na configuração dá um nome e uma alíquota de imposto iniciais. Mude para bater com seu imposto local.',
          'Abra "Impostos" na barra lateral para ver suas alíquotas. Toque em "+" para adicionar uma de cada vez, ou no menu ⋮ de uma alíquota para editar.',
          'Escolha o "Tipo de inclusão" na lista: Exclusivo (adicionado por cima) ou Incluído (embutido no preço).',
          'Impostos são adicionados lado a lado, cada um sobre o preço. Ligue "Cobrar por cima de outros impostos" para um imposto cobrado sobre o preço mais os outros impostos, como IVA sobre taxa de serviço.',
          'Cada alíquota tem um interruptor na lista: toda alíquota ligada entra nas vendas novas. Mude para uma venda na tela da Comanda com "+ Adicionar imposto" ou "Mudar impostos".',
          'Um produto pode ter suas próprias alíquotas ("Alíquotas deste produto" na página dele). As linhas dele usam só essas, independente do que a venda tem ligado.',
        ],
        tip:
            'Só produtos com "Aplicar imposto" ligado são tributados ao finalizar.',
      ),
    ],
  ),
  const _Article(
    category: 'Primeiros passos',
    title: 'Ligando e desligando funções',
    description: 'Desligue as partes do app que sua loja não usa.',
    readTime: '1 min',
    icon: Icons.toggle_on_outlined,
    sections: [
      ArticleSection(
        heading: 'A tela de Funções',
        steps: [
          'Abra a barra lateral e toque em "Funções" (em LOJA).',
          'Cada função tem seu próprio interruptor. Uma função desligada esconde seus botões, campos e itens da barra lateral.',
          'Desligar uma função nunca apaga dados. Ligue de novo e seus dados continuam lá.',
          'Algumas funções precisam de outra. Enquanto a principal está desligada, a função mostra "Precisa de <principal>" (por exemplo, Mesas precisa de Comandas guardadas).',
          'Desligar Impostos pede confirmação primeiro.',
          'Apagar tudo volta cada interruptor ao padrão, inclusive a Contagem de uso ligada de novo, com seu aviso único.',
        ],
      ),
    ],
  ),
  const _Article(
    category: 'Primeiros passos',
    title: 'Adicionando seu primeiro produto',
    description:
        'Crie produtos com preço, categoria, imposto, estoque e unidades.',
    readTime: '3 min',
    icon: Icons.inventory_2_outlined,
    sections: [
      ArticleSection(
        heading: 'Criar um produto',
        steps: [
          'Vá em Produtos no menu lateral.',
          'Toque no botão "Adicionar produto".',
          'Digite o nome do produto e o preço de venda.',
          'Se quiser, adicione um SKU / código de barras. Um é gerado para você se deixar em branco.',
          'Escolha uma categoria para organizar seu cardápio (ex.: Bebidas, Comidas, Varejo). Crie categorias em Categorias na barra lateral.',
          'Toque em "Adicionar produto" embaixo para salvar.',
        ],
      ),
      ArticleSection(
        heading: 'Imposto, custo e estoque',
        steps: [
          'Ligue "Aplicar imposto" para incluir o produto no cálculo de impostos (ligue Impostos em Funções). Escolha "Alíquotas deste produto" para dar alíquotas próprias, por exemplo 7% na comida e 19% nas bebidas; deixe todas desligadas para usar os impostos padrão.',
          'Digite um "Preço de compra" para ver custo das mercadorias e lucro em Relatórios (ligue Custo e lucro em Funções).',
          'Na seção "Estoque", ligue "Controlar estoque" e digite a quantidade em estoque (ligue Controle de estoque em Funções).',
          'A contagem de estoque diminui automaticamente a cada venda.',
        ],
      ),
      ArticleSection(
        heading: 'Unidades',
        steps: [
          'Todo produto tem uma unidade principal (ex.: un). Estoque e preço são por unidade principal.',
          'Para vender também em quantidade, adicione uma segunda unidade (ex.: caixa, dúzia) e a conversão dela (ligue Unidades em Funções).',
        ],
        tip:
            'Ligue "Ocultar na comanda" para manter um produto fora da tela da comanda, mas ainda usar como item de combo.',
      ),
    ],
  ),
  const _Article(
    category: 'Vendas',
    title: 'Fazendo uma venda',
    description:
        'Passe por uma venda completa: adicionar à comanda, aplicar desconto, receber pagamento.',
    readTime: '3 min',
    icon: Icons.point_of_sale_outlined,
    sections: [
      ArticleSection(
        heading: 'Adicionar itens à comanda',
        steps: [
          'Na tela da comanda, navegue pelo cardápio ou use a barra de busca.',
          'Toque em um produto para adicionar à comanda. Toque de novo para aumentar a quantidade.',
          'Para um produto com segunda unidade, pressione e segure e escolha a unidade (ligue Unidades em Funções).',
        ],
      ),
      ArticleSection(
        heading: 'Aplicar um desconto',
        steps: [
          'Abra a tela da comanda e toque em "+ Adicionar desconto" (ligue Descontos em Funções).',
          'Escolha "Valor fixo" ou "Porcentagem (%)", digite o valor e toque em "Aplicar".',
          'O desconto vale para o pedido inteiro.',
        ],
      ),
      ArticleSection(
        heading: 'Finalizar e pagar',
        steps: [
          'Toque no botão da comanda (ícone e contagem de itens) na barra de baixo para abrir a tela da comanda.',
          'Confira o resumo do pedido: itens, subtotal, desconto, imposto e total.',
          'Toque em "Finalizar venda • <total>" embaixo.',
          'Selecione a forma de pagamento: Dinheiro ou Cartão.',
          'Para pagamento em dinheiro, digite o valor recebido — o troco é calculado automaticamente.',
          'Para adicionar gorjeta, escolha uma porcentagem ou digite um valor; ela fica separada da venda nos relatórios (ligue Gorjetas em Funções, depois defina as porcentagens em Gorjetas na barra lateral).',
          'Toque em "Confirmar e cobrar <total>" para concluir a venda.',
        ],
      ),
      ArticleSection(
        heading: 'Depois da venda',
        steps: [
          'Um recibo digital aparece na tela depois de cada venda.',
          'Se uma impressora está salva em Configurações → Equipamentos, o recibo imprime automaticamente (ligue Imprimir recibo automático em Funções).',
          'A venda é registrada no seu histórico de pedidos e aparece nos relatórios na hora.',
        ],
        tip:
            'Todas as vendas ficam guardadas localmente no seu aparelho. Não precisa de internet em nenhum momento.',
      ),
    ],
  ),
  const _Article(
    category: 'Vendas',
    title: 'Comandas guardadas',
    description: 'Estacione uma venda e volte depois sem perder os itens.',
    readTime: '2 min',
    icon: Icons.bookmark_border_rounded,
    sections: [
      ArticleSection(
        heading: 'Guardar uma comanda',
        steps: [
          'Comandas guardadas precisa estar ligado (ligue Comandas guardadas em Funções).',
          'Adicione itens à comanda como de costume.',
          'Toque em "Guardar" (ícone de pausa) na barra de baixo.',
          'A comanda é guardada com o nome do cliente ou "Comanda N", e uma comanda nova e vazia fica pronta para o próximo cliente.',
        ],
        tip:
            'Você pode guardar várias comandas ao mesmo tempo — útil para restaurantes ou balcões movimentados.',
      ),
      ArticleSection(
        heading: 'Reabrir uma comanda',
        steps: [
          'Toque na faixa acima da barra de baixo ("N comandas guardadas", "Toque para reabrir →").',
          'Uma lista de comandas ativas aparece com nomes, contagem de itens e totais.',
          'Para dar seu nome a uma comanda, toque no ícone de lápis nela ("Renomear comanda").',
          'Toque em uma comanda para carregar de volta. Se a comanda atual já tem itens, você pode guardar eles primeiro ou descartar.',
        ],
      ),
      ArticleSection(
        heading: 'Arquivar e excluir comandas',
        steps: [
          'Toque no ícone de arquivar em uma comanda ativa, ou em "Arquivar todas as comandas", para mover para a aba Arquivadas.',
          'Na aba Arquivadas, restaure uma comanda ou exclua (ou "Excluir todas as arquivadas") depois de confirmar.',
        ],
        tip:
            'As comandas guardadas ficam mesmo se você fechar e reabrir o app. Elas ficam guardadas com segurança no seu aparelho.',
      ),
    ],
  ),
  const _Article(
    category: 'Vendas',
    title: 'Fechando o dia',
    description: 'Conte o caixa e salve um resumo do dia.',
    readTime: '2 min',
    icon: Icons.lock_clock_outlined,
    sections: [
      ArticleSection(
        heading: 'Abrir o caixa',
        steps: [
          'Fechamento do dia precisa estar ligado (ligue Fechamento do dia em Funções).',
          'Abra "Fechar o dia" na barra lateral.',
          'Digite o dinheiro de abertura e toque em "Abrir". Ele vem preenchido do último fechamento: o dinheiro contado então, ou, se aquele dia não foi contado, o dinheiro esperado então.',
          'Vender nunca espera por isso. Depois que um dia foi fechado, vendas feitas sem dia aberto contam no próximo dia que você abrir. No seu primeiro dia, vendas feitas antes de abrir não entram.',
        ],
      ),
      ArticleSection(
        heading: 'Fechar o dia',
        steps: [
          'A tela mostra vendas líquidas, pedidos e o caixa: dinheiro de abertura, vendas em dinheiro, gorjetas em dinheiro, estornos em dinheiro, cancelamentos em dinheiro, gorjetas devolvidas e saídas, dando o dinheiro esperado. Gorjetas devolvidas com estorno ou cancelamento aparecem em linha própria, então o caixa fecha. Puxe para baixo para atualizar os números.',
          'Digite qualquer saída de dinheiro do caixa, depois o dinheiro que você contou. A tela mostra se o caixa está sobrando, faltando ou batendo.',
          'Adicione uma observação se quiser, toque em "Fechar o dia" e confirme. Um dia fechado não pode ser reaberto.',
          'O resumo é salvo como estava no fechamento. Imprima, compartilhe, envie por e-mail ou copie.',
        ],
        tip:
            'Pedidos importados são histórico, não movimento de caixa, e nunca entram no caixa.',
      ),
      ArticleSection(
        heading: 'Fechamentos anteriores',
        steps: [
          'Toque em "Histórico" na tela Fechar o dia para ver dias passados, mais novos primeiro, com vendas líquidas e sobra ou falta.',
          'Se o caixa ficou fechado por muito tempo e houve vendas, você pode salvar elas como um dia próprio com "Manter separados". Esse dia é marcado "Não contado".',
          'Os fechamentos ficam no seu aparelho, como suas vendas.',
        ],
      ),
    ],
  ),
  const _Article(
    category: 'Estoque',
    title: 'Controle de estoque',
    description: 'Defina níveis de estoque, ajuste e perceba estoque baixo.',
    readTime: '3 min',
    icon: Icons.warehouse_outlined,
    sections: [
      ArticleSection(
        heading: 'Ligar o controle de estoque',
        steps: [
          'Controle de estoque precisa estar ligado (ligue Controle de estoque em Funções).',
          'Abra qualquer produto e role até a seção "Estoque".',
          'Ligue "Controlar estoque" e digite a quantidade em estoque (ex.: 50 unidades).',
          'Salve o produto — o controle de estoque está ativo para este item.',
        ],
      ),
      ArticleSection(
        heading: 'Como o estoque diminui',
        steps: [
          'Toda vez que este produto é vendido, a contagem de estoque diminui automaticamente.',
          'Se uma venda é cancelada, ou estornada com "Devolver itens ao estoque" ligado, o estoque que ela tirou volta.',
          'Um produto com \'Controlar estoque\' desligado não volta ao estoque com cancelamento ou estorno; o estoque dele pode ser corrigido em Estoque.',
        ],
      ),
      ArticleSection(
        heading: 'Ajustar o estoque na mão',
        steps: [
          'Vá em Estoque na barra lateral.',
          'Use os botões − / + em um cartão de produto para mudar o estoque de um em um.',
          'Ou toque na quantidade, digite uma nova quantidade e toque em "Definir".',
          'O menu ⋮ em um cartão pode marcar um produto sem estoque, de volta em estoque, ou parar de controlar.',
        ],
      ),
      ArticleSection(
        heading: 'Avisos de estoque baixo',
        steps: [
          'Defina um "Limite de estoque baixo" para a loja toda em Configurações → Estoque (ex.: 5 unidades).',
          'Quando o estoque de um produto está no limite ou abaixo, um aviso de estoque baixo aparece nele.',
          'Use os filtros "Baixo" e "Sem" na tela de Estoque para ver esses produtos.',
        ],
      ),
    ],
  ),
  const _Article(
    category: 'Estoque',
    title: 'Produtos compostos / combos',
    description:
        'Monte combos que baixam estoque de vários itens.',
    readTime: '2 min',
    icon: Icons.workspaces_outlined,
    sections: [
      ArticleSection(
        heading: 'O que são combos?',
        steps: [
          'Um combo é um produto só feito de vários itens (ligue Combos em Funções; precisa de Controle de estoque).',
          'Exemplo: Um "Combo café da manhã" pode incluir 1× Café, 1× Sanduíche e 1× Suco.',
          'Quando o combo é vendido, o estoque de cada item é baixado automaticamente.',
        ],
      ),
      ArticleSection(
        heading: 'Criar um produto combo',
        steps: [
          'Vá em Produtos → toque em "Adicionar produto".',
          'Ligue "Composto / Combo".',
          'Toque em "Adicionar item", escolha um produto e digite a quantidade por combo.',
          'Defina o preço de venda do combo — pode ser diferente da soma dos preços dos itens.',
          'Salve o produto. Ele aparece no seu cardápio como qualquer item normal.',
        ],
        tip:
            'O preço do combo deixa você dar descontos em combos e ainda controlar o estoque de cada item com precisão.',
      ),
      ArticleSection(
        heading: 'Como funciona o estoque do combo',
        steps: [
          'O combo em si não controla o próprio estoque.',
          'Quando o combo é vendido, o estoque de cada item é baixado ao finalizar.',
        ],
      ),
    ],
  ),
  const _Article(
    category: 'Relatórios',
    title: 'Entendendo seus relatórios',
    description: 'Receita, imposto, lucro e produtos mais vendidos de relance.',
    readTime: '2 min',
    icon: Icons.bar_chart_rounded,
    sections: [
      ArticleSection(
        heading: 'Escolher um período',
        steps: [
          'Abra Relatórios no menu lateral.',
          'Escolha Hoje, Semana, Mês ou Ano, ou toque no ícone de calendário para um período personalizado.',
        ],
      ),
      ArticleSection(
        heading: 'Cartões de resumo',
        steps: [
          'Receita, Imposto coletado (mostrado com o nome do imposto da sua loja) e o número de Pedidos.',
          'Custo das mercadorias e Lucro líquido (ligue Custo e lucro em Funções). O lucro líquido é vendas sem imposto, menos custo das mercadorias e despesas.',
          'Despesas (ligue Despesas em Funções). Registre despesas na tela de Despesas.',
          'O Resumo também mostra o valor médio do pedido.',
        ],
        tip:
            'Defina um preço de compra nos seus produtos para o custo das mercadorias e o lucro ficarem certos.',
      ),
      ArticleSection(
        heading: 'Gráfico, formas de pagamento e produtos mais vendidos',
        steps: [
          'Ligue Extras dos relatórios em Funções para ver isso.',
          'O gráfico de vendas mostra as vendas no período selecionado.',
          'As formas de pagamento mostram os pedidos e o valor pago em dinheiro e em cartão.',
          'Produtos mais vendidos são ordenados por unidades vendidas.',
        ],
      ),
      ArticleSection(
        heading: 'Exportar seus dados',
        steps: [
          'Vá em Configurações → Backup e restauração.',
          'Exporte produtos, clientes, despesas ou histórico de pedidos como arquivos CSV (ligue Importar e exportar CSV em Funções).',
          'Ou faça backup de tudo em um arquivo .zip.',
        ],
        tip:
            'Todos os relatórios são calculados no seu aparelho com seus próprios dados — sem precisar de internet.',
      ),
    ],
  ),
];

// ── Widgets ───────────────────────────────────────────────────────────────────

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.category,
    required this.title,
    required this.description,
    required this.readTime,
    required this.icon,
    required this.cs,
    required this.tt,
    required this.onTap,
  });
  final String category;
  final String title;
  final String description;
  final String readTime;
  final IconData icon;
  final ColorScheme cs;
  final TextTheme tt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: cs.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.toUpperCase(),
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: tt.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style:
                            tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded,
                              size: 13, color: cs.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '$readTime de leitura',
                              style: tt.labelSmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

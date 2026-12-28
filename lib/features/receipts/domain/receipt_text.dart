import 'package:intl/intl.dart';

import 'package:pos_app/features/receipts/domain/receipt_labels.dart';
import 'package:pos_app/core/utils/currency_formatter.dart';
import 'package:pos_app/features/receipts/presentation/receipt_body.dart';
import 'package:pos_app/features/orders/domain/order_number.dart';

String buildReceiptText(ReceiptBodyData data, CurrencyFormatter fmt) {
  final dateFmt = DateFormat('d MMM HH:mm');
  final o = data.order;
  final lines = <String>[
    data.businessName,
    'Conta ${o.billNo} · ${dateFmt.format(o.createdAt)}',
    if (receiptCustomerName(o, data.customer) case final name?) name,
    '',
    for (final i in data.items)
      '${i.productName} x${i.quantity} @ ${fmt.formatPlain(i.unitPrice)} = ${fmt.formatPlain(i.lineTotal)}',
    '',
    'Subtotal: ${fmt.format(o.subtotal)}',
    if (o.showsDiscount) 'Desconto: -${fmt.format(o.discountTotal)}',
    // One row per tax, labelled like the printed receipt (inclusive tax is
    // marked as such). Orders with a tax total but no breakdown — CSV
    // imports — fall back to the single figure.
    if (data.taxes.isNotEmpty)
      for (final t in data.taxes)
        '${taxLineLabel(t)}: ${fmt.format(t.taxAmount)}'
    else if (o.taxTotal > 0)
      'Imposto: ${fmt.format(o.taxTotal)}',
    if (o.loyaltyDiscount > 0)
      'Fidelidade (${o.pointsRedeemed} pts): -${fmt.format(o.loyaltyDiscount)}',
    if (o.hasTip) 'Gorjeta: ${fmt.format(o.tipAmount)}',
    '${o.hasTip ? \'Total pago\' : \'Total\'}: ${fmt.format(o.paidTotal)}',
    'Pago: ${o.paymentLabel}',
  ];
  return lines.join('\n');
}

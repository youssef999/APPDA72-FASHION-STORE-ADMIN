import 'dart:js_interop';
import 'package:web/web.dart' as web;
import '../../../core/utils/formatters.dart';
import '../models/order_model.dart';

/// Opens a browser print dialog with a simple Arabic invoice HTML.
class InvoicePrintService {
  InvoicePrintService._();

  static void printInvoice(OrderModel order, {String storeName = 'المتجر'}) {
    final items = order.items
        .map(
          (i) => '''
<tr>
  <td style="padding:8px;border-bottom:1px solid #ddd;">${_esc(i.displayName)} · ${_esc(i.size)}</td>
  <td style="padding:8px;border-bottom:1px solid #ddd;text-align:center;">${i.quantity}</td>
  <td style="padding:8px;border-bottom:1px solid #ddd;text-align:left;">${Formatters.money(i.lineTotal)}</td>
</tr>''',
        )
        .join();

    final html = '''
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8"/>
<title>فاتورة #${_esc(order.orderId)}</title>
<style>
  body{font-family:Tahoma,Arial,sans-serif;padding:24px;color:#111}
  h1{margin:0 0 8px}
  .meta{color:#555;margin-bottom:24px}
  table{width:100%;border-collapse:collapse;margin-top:16px}
  .totals{margin-top:16px;text-align:left}
  @media print{button{display:none}}
</style>
</head>
<body>
  <h1>$_esc(storeName)</h1>
  <div class="meta">
    فاتورة طلب #${_esc(order.orderId)}<br/>
    التاريخ: ${order.createdAt == null ? '—' : Formatters.dateTime(order.createdAt)}<br/>
    العميل: ${_esc(order.customerName)} · ${_esc(order.phone)}<br/>
    العنوان: ${_esc(order.addressLine)}<br/>
    الدفع: ${_esc(order.paymentMethodLabel)}
  </div>
  <table>
    <thead>
      <tr>
        <th style="text-align:right;padding:8px;border-bottom:2px solid #111;">الصنف</th>
        <th style="padding:8px;border-bottom:2px solid #111;">الكمية</th>
        <th style="text-align:left;padding:8px;border-bottom:2px solid #111;">الإجمالي</th>
      </tr>
    </thead>
    <tbody>$items</tbody>
  </table>
  <div class="totals">
    <div>المجموع: ${Formatters.money(order.subtotal)}</div>
    <div>الشحن: ${Formatters.money(order.deliveryFee)}</div>
    ${order.discount > 0 ? '<div>خصم: ${Formatters.money(order.discount)}</div>' : ''}
    <div><strong>الإجمالي: ${Formatters.money(order.finalTotal)}</strong></div>
  </div>
  <script>window.onload=function(){window.print();}</script>
</body>
</html>
''';

    final blob = web.Blob([html.toJS].toJS, web.BlobPropertyBag(type: 'text/html'));
    final url = web.URL.createObjectURL(blob);
    web.window.open(url, '_blank');
  }

  static String _esc(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import '../models/order_model.dart';

/// Defaults for the universal shipping manifest (any KSA courier).
class ShippingExportDefaults {
  final double defaultParcelWeightKg;
  final String shipperName;
  final String shipperPhone;
  final String shipperCity;

  const ShippingExportDefaults({
    this.defaultParcelWeightKg = 1,
    this.shipperName = '',
    this.shipperPhone = '',
    this.shipperCity = '',
  });
}

enum ShippingExportFormat { csv, xlsx }

/// Builds a carrier-agnostic shipping file from selected orders.
class ShippingExportService {
  ShippingExportService._();

  static const List<String> headers = [
    'order_ref',
    'recipient_name',
    'phone',
    'city',
    'address_line',
    'lat',
    'lng',
    'cod_amount',
    'declared_value',
    'pieces',
    'weight_kg',
    'notes',
    'payment_method',
    'created_at',
  ];

  static List<List<String>> rows(
    List<OrderModel> orders, {
    ShippingExportDefaults defaults = const ShippingExportDefaults(),
  }) {
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm');
    final weight = defaults.defaultParcelWeightKg > 0
        ? defaults.defaultParcelWeightKg.toStringAsFixed(
            defaults.defaultParcelWeightKg % 1 == 0 ? 0 : 2,
          )
        : '';

    return [
      for (final o in orders)
        [
          o.orderId.isNotEmpty ? o.orderId : o.docId,
          o.recipientName,
          o.phoneE164,
          o.area,
          o.addressLine,
          o.lat?.toStringAsFixed(6) ?? '',
          o.lng?.toStringAsFixed(6) ?? '',
          o.isCod ? o.finalTotal.toString() : '0',
          o.finalTotal.toString(),
          '${o.itemCount}',
          weight,
          o.orderNote,
          o.paymentMethod.isNotEmpty ? o.paymentMethod : o.paymentGateway,
          o.createdAt != null ? dateFmt.format(o.createdAt!.toLocal()) : '',
        ],
    ];
  }

  static Uint8List buildCsv(
    List<OrderModel> orders, {
    ShippingExportDefaults defaults = const ShippingExportDefaults(),
  }) {
    final table = <List<dynamic>>[headers, ...rows(orders, defaults: defaults)];
    // Comma-separated + UTF-8 BOM (Excel opens Arabic correctly).
    final text = Csv(addBom: true).encode(table);
    return Uint8List.fromList(utf8.encode(text));
  }

  static Uint8List buildXlsx(
    List<OrderModel> orders, {
    ShippingExportDefaults defaults = const ShippingExportDefaults(),
  }) {
    final excel = Excel.createExcel();
    final defaultName = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultName, 'Shipments');
    final sheet = excel['Shipments'];

    for (var c = 0; c < headers.length; c++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).value =
          TextCellValue(headers[c]);
    }
    final data = rows(orders, defaults: defaults);
    for (var r = 0; r < data.length; r++) {
      for (var c = 0; c < data[r].length; c++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value =
            TextCellValue(data[r][c]);
      }
    }

    final shipper = excel['Shipper'];
    shipper.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value =
        TextCellValue('field');
    shipper.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0)).value =
        TextCellValue('value');
    final shipperRows = <List<String>>[
      ['shipper_name', defaults.shipperName],
      ['shipper_phone', defaults.shipperPhone],
      ['shipper_city', defaults.shipperCity],
      ['default_weight_kg', '${defaults.defaultParcelWeightKg}'],
    ];
    for (var r = 0; r < shipperRows.length; r++) {
      shipper.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r + 1)).value =
          TextCellValue(shipperRows[r][0]);
      shipper.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r + 1)).value =
          TextCellValue(shipperRows[r][1]);
    }

    excel.setDefaultSheet('Shipments');
    return Uint8List.fromList(excel.encode()!);
  }

  static String fileName(ShippingExportFormat format) {
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    return format == ShippingExportFormat.csv
        ? 'shipping_manifest_$stamp.csv'
        : 'shipping_manifest_$stamp.xlsx';
  }

  static String mimeType(ShippingExportFormat format) => format == ShippingExportFormat.csv
      ? 'text/csv;charset=utf-8'
      : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
}

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';

class DownloadDataServiceIM {
  static Future<void> shareInvoicesCsv({
    required List<DocModelIM> docs,
    required Map<String, String> clientNameById,
    required String currencySymbol,
    Rect? sharePositionOrigin,
  }) async {
    final invoices = docs.where((d) => d.type == DocTypeIM.invoice).toList();

    if (invoices.isEmpty) {
      throw Exception('No invoices to export');
    }

    final file = await _buildInvoicesCsvFile(
      invoices: invoices,
      clientNameById: clientNameById,
      currencySymbol: currencySymbol,
    );

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice Maker - invoices export (CSV)',
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  static Future<File> _buildInvoicesCsvFile({
    required List<DocModelIM> invoices,
    required Map<String, String> clientNameById,
    required String currencySymbol,
  }) async {
    invoices.sort((a, b) => a.issued.compareTo(b.issued));

    final df = DateFormat('dd.MM.yyyy');

    final rows = <List<dynamic>>[
      [
        'Invoice #',
        'Status',
        'Issued',
        'Client',
        'Client ID',
        'Total',
        'Currency',
      ],
    ];

    for (final d in invoices) {
      final clientId = (d.clientId ?? '').toString().trim();
      final clientName = clientId.isEmpty
          ? ''
          : (clientNameById[clientId] ?? clientId);

      final total = DocCalculatorIM.total(d);

      rows.add([
        d.number.toString(),
        d.status.name,
        df.format(d.issued),
        clientName,
        clientId,
        total.toStringAsFixed(2),
        currencySymbol,
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);

    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${dir.path}/invoice_maker_invoices_$stamp.csv');

    await file.writeAsString(csv, flush: true);
    return file;
  }
}

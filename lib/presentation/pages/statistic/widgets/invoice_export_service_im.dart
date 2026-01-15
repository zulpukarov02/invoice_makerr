import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/download_data_service_im.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoiceExportServiceIM {
  static Future<void> shareInvoicesCsv({
    required List<DocModelIM> docs,
    required Map<String, String> clientNameById,
    required String currencySymbol,
    Rect? sharePositionOrigin,
  }) async {
    await DownloadDataServiceIM.shareInvoicesCsv(
      docs: docs,
      clientNameById: clientNameById,
      currencySymbol: currencySymbol.trim(),
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  static Future<void> shareInvoicesPdf({
    required BuildContext context,
    required List<DocModelIM> docs,
    required String currencySymbol,
    required Map<String, String> clientNameById,
    Rect? sharePositionOrigin,
  }) async {
    final invoices = docs.where((d) => d.type == DocTypeIM.invoice).toList()
      ..sort((a, b) => b.issued.compareTo(a.issued));
    if (invoices.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No invoices to export')));
      return;
    }

    final pdf = pw.Document();

    pw.Widget cell(
      String text, {
      pw.TextStyle? style,
      pw.TextAlign align = pw.TextAlign.left,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: pw.Text(text, style: style, textAlign: align, maxLines: 1),
      );
    }

    final headerStyle = pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
    );
    final rowStyle = const pw.TextStyle(fontSize: 10);

    String money(double v) => '${currencySymbol.trim()}${v.toStringAsFixed(2)}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 28),
        build: (ctx) => [
          pw.Text(
            'Invoices history',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.0),
              1: const pw.FlexColumnWidth(2.0),
              2: const pw.FlexColumnWidth(1.2),
              3: const pw.FlexColumnWidth(1.0),
              4: const pw.FlexColumnWidth(1.2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  cell('#', style: headerStyle),
                  cell('Client', style: headerStyle),
                  cell('Issued', style: headerStyle),
                  cell('Status', style: headerStyle),
                  cell('Total', style: headerStyle, align: pw.TextAlign.right),
                ],
              ),
              ...invoices.map((d) {
                final client = (d.clientId != null)
                    ? (clientNameById[d.clientId!] ?? 'Client')
                    : 'Client';

                final issued =
                    '${d.issued.year}-${d.issued.month.toString().padLeft(2, '0')}-${d.issued.day.toString().padLeft(2, '0')}';

                final total = DocCalculatorIM.total(d);

                return pw.TableRow(
                  children: [
                    cell(d.number, style: rowStyle),
                    cell(client, style: rowStyle),
                    cell(issued, style: rowStyle),
                    cell(d.status.name, style: rowStyle),
                    cell(
                      money(total),
                      style: rowStyle,
                      align: pw.TextAlign.right,
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'invoices_history.pdf',
      bounds: sharePositionOrigin,
    );
  }
}

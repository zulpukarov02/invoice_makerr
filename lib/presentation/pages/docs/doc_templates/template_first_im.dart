import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/data/docs/models/money_value_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/bill_to_block_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/doc_template_factory_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/payment_info_block_im.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TemplateFirstIM implements DocTemplateIM {
  const TemplateFirstIM();

  @override
  pw.Widget buildBody({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
    required String currency,
    required PdfPageFormat format,
  }) {
    final titleStyle = pw.TextStyle(
      color: PdfColors.black,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: 0.5,
      fontSize: 16,
      height: 0.92,
    );

    final nameStyle = pw.TextStyle(fontSize: 14, color: PdfColors.black);
    final valueStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);
    final PdfColor stripeColor = doc.stripeColor != null
        ? PdfColor.fromInt(doc.stripeColor!)
        : PdfColor.fromInt(0xFFF3F4F6);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        buildBillToBlockIM(
          doc: doc,
          client: client,
          business: business,
          showLogoPlaceholder: true,
          titleStyle: titleStyle,
          nameStyle: nameStyle,
          valueStyle: valueStyle,
          logoSize: 68,
        ),

        pw.SizedBox(height: 28),
        _itemsTable(doc, currency),
        pw.SizedBox(height: 28),
        _totalsOnly(doc: doc, currency: currency),
        pw.SizedBox(height: 24),
        pw.Spacer(),
        buildPaymentInfoBlockIM(business: business, background: stripeColor),
      ],
    );
  }

  @override
  pw.Widget? buildFooter({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
  }) {
    return null;
  }

  pw.Widget _itemsTable(DocModelIM d, String currency) {
    const lineColor = PdfColor.fromInt(0xFFE5E7EB);

    final headerStyle = pw.TextStyle(
      fontSize: 10,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.black,
    );

    final subTextStyle = pw.TextStyle(fontSize: 9, color: PdfColors.grey600);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey400, width: 1.2),
              bottom: pw.BorderSide(color: PdfColors.grey400, width: 1.2),
            ),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text('Product Description', style: headerStyle),
              ),
              pw.SizedBox(
                width: 70,
                child: pw.Text(
                  'Price',
                  style: headerStyle,
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.SizedBox(
                width: 70,
                child: pw.Text(
                  'Quantity',
                  style: headerStyle,
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(
                width: 80,
                child: pw.Text(
                  'Total',
                  style: headerStyle,
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        ...d.items.map((item) {
          return pw.Container(
            padding: const pw.EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 10,
            ),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: lineColor)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        item.name,
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (item.description.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 2),
                          child: pw.Text(item.description, style: subTextStyle),
                        ),
                    ],
                  ),
                ),
                pw.SizedBox(
                  width: 70,
                  child: pw.Text(
                    '$currency ${item.price.toStringAsFixed(2)}',
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
                pw.SizedBox(
                  width: 70,
                  child: pw.Text(
                    '${item.qty}',
                    textAlign: pw.TextAlign.center,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
                pw.SizedBox(
                  width: 80,
                  child: pw.Text(
                    '$currency ${item.lineTotal.toStringAsFixed(2)}',
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  pw.Widget _totalsOnly({required DocModelIM doc, required String currency}) {
    final sub = DocCalculatorIM.subtotal(doc);

    final discount = _applyMoney(doc.discount, sub);
    final base = (sub - discount).clamp(0.0, double.infinity).toDouble();

    final tax = _applyMoney(doc.tax, base);
    final shipping = doc.type.hasShipping
        ? _applyMoney(doc.shipping, base)
        : 0.0;

    final total = base + tax + shipping;

    const lineGrey = PdfColor.fromInt(0xFFE5E7EB);

    final rows = <pw.Widget>[
      _totalsRow('Subtotal:', _fmt(currency, sub)),
      pw.Divider(color: lineGrey),
    ];

    if (doc.discount != null) {
      rows.add(
        _totalsRow(_label('Discount', doc.discount), _fmt(currency, discount)),
      );
      rows.add(pw.Divider(color: lineGrey));
    }

    if (doc.tax != null) {
      rows.add(_totalsRow(_label('Tax', doc.tax), _fmt(currency, tax)));
      rows.add(pw.Divider(color: lineGrey));
    }

    if (doc.type.hasShipping && doc.shipping != null) {
      rows.add(
        _totalsRow(_label('Shipping', doc.shipping), _fmt(currency, shipping)),
      );
      rows.add(pw.Divider(color: lineGrey));
    }

    rows.add(pw.SizedBox(height: 6));
    rows.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Total',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            _fmt(currency, total),
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
    rows.add(pw.SizedBox(height: 8));
    rows.add(pw.Divider(color: lineGrey));

    return pw.Row(
      children: [
        pw.Spacer(),
        pw.SizedBox(
          width: 220,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ],
    );
  }

  pw.Widget _totalsRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.black),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.black),
          ),
        ],
      ),
    );
  }

  double _applyMoney(MoneyValueIM? v, double base) {
    if (v == null) return 0.0;
    return v.kind == ValueKindIM.percent ? base * (v.value / 100.0) : v.value;
  }

  String _label(String name, MoneyValueIM? v) {
    if (v == null) return '$name:';
    if (v.kind == ValueKindIM.percent) {
      final p = v.value == v.value.roundToDouble()
          ? v.value.toStringAsFixed(0)
          : v.value.toStringAsFixed(2);
      return '$name ($p%):';
    }
    return '$name:';
  }

  String _fmt(String currency, double v) => '$currency ${v.toStringAsFixed(2)}';
}

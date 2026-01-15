import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Widget buildPaymentInfoBlockIM({
  required BusinessProfileIM business,
  required PdfColor background,
  pw.EdgeInsets padding = const pw.EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  ),
}) {
  String v(String s) => s.trim().isEmpty ? '—' : s.trim();

  final name = v(business.name);
  final phone = business.phone.trim();
  final email = business.email.trim();
  final address = business.address.trim();

  final bankName = v(business.bankName);
  final swift = v(business.swift);
  final iban = v(business.iban);

  final labelStyle = pw.TextStyle(fontSize: 9, color: PdfColors.grey700);
  final valueStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);
  final nameStyle = pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold);

  pw.Widget col(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: labelStyle),
        pw.SizedBox(height: 3),
        pw.Text(value, style: valueStyle),
      ],
    );
  }

  return pw.Container(
    width: double.infinity,
    color: background,
    padding: padding,
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 5,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(name, style: nameStyle),
              if (address.isNotEmpty) ...[
                pw.SizedBox(height: 4),
                pw.Text(address, style: valueStyle),
              ],
              if (phone.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text('Phone: $phone', style: valueStyle),
              ],
              if (email.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text('Email: $email', style: valueStyle),
              ],
            ],
          ),
        ),

        pw.SizedBox(width: 16),

        pw.Expanded(flex: 3, child: col('Bank name', bankName)),
        pw.SizedBox(width: 12),
        pw.Expanded(flex: 3, child: col('Swift code', swift)),
        pw.SizedBox(width: 12),
        pw.Expanded(flex: 4, child: col('IBAN', iban)),
      ],
    ),
  );
}

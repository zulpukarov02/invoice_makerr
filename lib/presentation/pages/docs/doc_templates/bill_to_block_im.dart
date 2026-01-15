import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Widget buildBillToBlockIM({
  required DocModelIM doc,
  required ClientModelIM? client,
  required BusinessProfileIM business,

  pw.EdgeInsets padding = pw.EdgeInsets.zero,
  double logoSize = 68,
  double gap = 12,
  String? leftTitleOverride,

  bool showLogoPlaceholder = true,

  required pw.TextStyle titleStyle,
  required pw.TextStyle nameStyle,
  required pw.TextStyle valueStyle,
}) {
  String t(String s) => s.trim();

  final clientName = t(client?.name ?? '');
  final clientPhone = t(client?.phone ?? '');
  final clientEmail = t(client?.email ?? '');

  final leftTitle = (leftTitleOverride?.trim().isNotEmpty ?? false)
      ? leftTitleOverride!.trim()
      : (doc.type == DocTypeIM.invoice ? 'INVOICE TO:' : 'ESTIMATE TO:');

  final accountNo = t(business.accountNo);
  final accountName = t(business.accountName);
  final branchName = t(business.branchName);

  final accountLabelStyle = pw.TextStyle(
    fontSize: 10,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.black,
  );

  pw.Widget kv(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text(label, style: accountLabelStyle),
        pw.SizedBox(height: 2),
        pw.Text(value, style: valueStyle, textAlign: pw.TextAlign.right),
      ],
    );
  }

  final accountWidgets = <pw.Widget>[];
  if (accountNo.isNotEmpty) accountWidgets.add(kv('Account No:', accountNo));
  if (accountName.isNotEmpty) {
    if (accountWidgets.isNotEmpty) accountWidgets.add(pw.SizedBox(height: 8));
    accountWidgets.add(kv('Account Name:', accountName));
  }
  if (branchName.isNotEmpty) {
    if (accountWidgets.isNotEmpty) accountWidgets.add(pw.SizedBox(height: 8));
    accountWidgets.add(kv('Branch Name:', branchName));
  }

  final leftBlock = pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      if (showLogoPlaceholder) ...[
        pw.Container(
          width: logoSize,
          height: logoSize,
          decoration: pw.BoxDecoration(
            color: const PdfColor.fromInt(0xFFE5E7EB),
            borderRadius: pw.BorderRadius.circular(6),
          ),
        ),
        pw.SizedBox(width: gap),
      ],
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(leftTitle, style: titleStyle),
            pw.SizedBox(height: 6),
            pw.Text(
              clientName.isEmpty ? 'No name' : clientName,
              style: nameStyle,
            ),
            if (clientPhone.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text('Phone: $clientPhone', style: valueStyle),
            ],
            if (clientEmail.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text('Email: $clientEmail', style: valueStyle),
            ],
          ],
        ),
      ),
    ],
  );

  return pw.Padding(
    padding: padding,
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(flex: 7, child: leftBlock),

        if (accountWidgets.isNotEmpty) ...[
          pw.SizedBox(width: 16),
          pw.Expanded(
            flex: 5,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: accountWidgets,
            ),
          ),
        ],
      ],
    ),
  );
}

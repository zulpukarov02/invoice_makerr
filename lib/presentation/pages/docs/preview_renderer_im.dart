import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/doc_template_factory_im.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PreviewRendererIM {
  static const PdfPageFormat a4NoMargin = PdfPageFormat(595.276, 841.89);

  static Uint8List? _fontRegularBytes;
  static Uint8List? _fontBoldBytes;

  static Future<void> _ensureAssetsLoaded() async {
    if (_fontRegularBytes != null && _fontBoldBytes != null) return;

    final reg = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    _fontRegularBytes ??= reg.buffer.asUint8List();

    final bold = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
    _fontBoldBytes ??= bold.buffer.asUint8List();
  }

  @pragma('vm:entry-point')
  static Future<Uint8List> _buildPdfBytesIsolate(
    Map<String, dynamic> args,
  ) async {
    final reg = args['fontRegular'] as Uint8List;
    final bold = args['fontBold'] as Uint8List;

    final doc = DocModelIM.fromMap(Map<String, dynamic>.from(args['doc']));
    final business = BusinessProfileIM.fromMap(
      Map<String, dynamic>.from(args['business']),
    );

    final clientMap = args['client'];
    final client = clientMap != null ? ClientModelIM.fromMap(clientMap) : null;

    final pageFormat = PdfPageFormat(
      (args['pageW'] as num).toDouble(),
      (args['pageH'] as num).toDouble(),
    );

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(reg.buffer.asByteData()),
        bold: pw.Font.ttf(bold.buffer.asByteData()),
      ),
    );

    final template = DocTemplateFactoryIM.resolve(doc);

    final scale = doc.signatureScale ?? 1.0;
    const baseW = 160.0;
    const baseH = 80.0;

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (_) {
          return pw.Stack(
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.zero,
                child: template.buildBody(
                  doc: doc,
                  business: business,
                  client: client,
                  currency: args['currency'] as String,
                  format: pageFormat,
                ),
              ),
              if (doc.signaturePngBase64 != null &&
                  doc.signatureX != null &&
                  doc.signatureY != null)
                pw.Positioned(
                  left: pageFormat.width * doc.signatureX!,
                  top: pageFormat.height * doc.signatureY!,
                  child: pw.Image(
                    pw.MemoryImage(base64Decode(doc.signaturePngBase64!)),
                    width: baseW * scale,
                    height: baseH * scale,
                  ),
                ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> buildPdfBytes({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
    required String currency,
    PdfPageFormat format = a4NoMargin,
    int maxItemsForPreview = 0,
    bool useIsolate = false,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    await _ensureAssetsLoaded();

    final previewDoc =
        (maxItemsForPreview > 0 && doc.items.length > maxItemsForPreview)
        ? doc.copyWith(items: doc.items.take(maxItemsForPreview).toList())
        : doc;

    final effectiveFormat = PdfPageFormat(format.width, format.height);

    if (!useIsolate || kIsWeb) {
      return _buildPdfBytesMain(
        doc: previewDoc,
        business: business,
        client: client,
        currency: currency,
        format: effectiveFormat,
      ).timeout(timeout);
    }

    final fr = _fontRegularBytes!;
    final fb = _fontBoldBytes!;

    final args = <String, dynamic>{
      'doc': previewDoc.toMap(),
      'business': business.toMap(),
      'client': client?.toMap(),
      'currency': currency,
      'pageW': effectiveFormat.width,
      'pageH': effectiveFormat.height,
      'fontRegular': fr,
      'fontBold': fb,
    };

    return Isolate.run(() => _buildPdfBytesIsolate(args)).timeout(timeout);
  }

  static Future<ui.Image> renderPage0Image({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
    required String currency,
    double dpi = 72.0,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final pdfBytes = await buildPdfBytes(
      doc: doc,
      business: business,
      client: client,
      currency: currency,
      format: a4NoMargin,
      useIsolate: false,
      maxItemsForPreview: 10,
      timeout: timeout,
    ).timeout(timeout);

    final raster = await Printing.raster(
      pdfBytes,
      pages: const [0],
      dpi: dpi,
    ).first.timeout(timeout);

    return raster.toImage().timeout(timeout);
  }

  static Future<Uint8List> _buildPdfBytesMain({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
    required String currency,
    required PdfPageFormat format,
  }) async {
    final theme = pw.ThemeData.withFont(
      base: pw.Font.ttf(_fontRegularBytes!.buffer.asByteData()),
      bold: pw.Font.ttf(_fontBoldBytes!.buffer.asByteData()),
    );

    final pdf = pw.Document(theme: theme);
    final template = DocTemplateFactoryIM.resolve(doc);

    final scale = doc.signatureScale ?? 1.0;
    const baseW = 160.0;
    const baseH = 80.0;

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (_) {
          return pw.Stack(
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.zero,
                child: template.buildBody(
                  doc: doc,
                  business: business,
                  client: client,
                  currency: currency,
                  format: format,
                ),
              ),
              if (doc.signaturePngBase64 != null &&
                  doc.signatureX != null &&
                  doc.signatureY != null)
                pw.Positioned(
                  left: format.width * doc.signatureX!,
                  top: format.height * doc.signatureY!,
                  child: pw.Image(
                    pw.MemoryImage(base64Decode(doc.signaturePngBase64!)),
                    width: baseW * scale,
                    height: baseH * scale,
                  ),
                ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}

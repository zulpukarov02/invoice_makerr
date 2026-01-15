import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'doc_item_im.dart';
import 'money_value_im.dart';
import 'doc_status_im.dart';

class DocModelIM {
  final String id;
  final DocTypeIM type;
  final String number;
  final DateTime issued;
  final DateTime due;
  final String? clientId;
  final List<DocItemIM> items;
  final MoneyValueIM? discount;
  final MoneyValueIM? tax;
  final MoneyValueIM? shipping;
  final DocStatusIM status;
  final int templateId;
  final int? accentColor;
  final int? stripeColor;
  final String? signaturePngBase64;
  final double? signatureX;
  final double? signatureY;

  final double? signatureScale;
  final int templateIndex;
  final String createdAtIso;
  final String updatedAtIso;

  const DocModelIM({
    required this.id,
    required this.type,
    required this.number,
    required this.issued,
    required this.due,
    required this.clientId,
    required this.items,
    required this.discount,
    required this.tax,
    required this.shipping,
    required this.status,
    required this.templateId,
    required this.accentColor,
    this.stripeColor,
    required this.signaturePngBase64,
    required this.templateIndex,
    required this.createdAtIso,
    required this.updatedAtIso,
    this.signatureX,
    this.signatureY,
    this.signatureScale,
  });

  factory DocModelIM.empty(DocTypeIM type) {
    final now = DateTime.now();
    final iso = now.toIso8601String();
    return DocModelIM(
      id: now.microsecondsSinceEpoch.toString(),
      type: type,
      number: now.millisecondsSinceEpoch.toString(),
      issued: now,
      due: now.add(const Duration(days: 7)),
      clientId: null,
      items: const [],
      discount: null,
      tax: null,
      shipping: null,
      status: DocStatusIM.pending,
      templateId: 0,
      accentColor: 0xFF4775FF,
      signaturePngBase64: null,
      templateIndex: 0,
      createdAtIso: iso,
      updatedAtIso: iso,
      signatureScale: 1.0,
    );
  }

  DocModelIM copyWith({
    DocTypeIM? type,
    String? number,
    DateTime? issued,
    DateTime? due,
    String? clientId,
    List<DocItemIM>? items,
    MoneyValueIM? discount,
    MoneyValueIM? tax,
    MoneyValueIM? shipping,
    DocStatusIM? status,
    int? templateId,
    int? templateIndex,
    int? accentColor,
    int? stripeColor,
    String? signaturePngBase64,
    double? signatureX,
    double? signatureY,
    double? signatureScale,
    bool clearSignaturePosition = false,
    String? createdAtIso,
    String? updatedAtIso,
  }) {
    return DocModelIM(
      id: id,
      type: type ?? this.type,
      number: number ?? this.number,
      issued: issued ?? this.issued,
      due: due ?? this.due,
      clientId: clientId ?? this.clientId,
      items: items ?? this.items,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      shipping: shipping ?? this.shipping,
      status: status ?? this.status,
      templateId: templateId ?? this.templateId,
      templateIndex: templateIndex ?? this.templateIndex,
      accentColor: accentColor ?? this.accentColor,
      stripeColor: stripeColor ?? this.stripeColor,
      signaturePngBase64: signaturePngBase64 ?? this.signaturePngBase64,
      signatureX: clearSignaturePosition ? null : signatureX ?? this.signatureX,
      signatureY: clearSignaturePosition ? null : signatureY ?? this.signatureY,
      signatureScale: signatureScale ?? this.signatureScale,
      createdAtIso: createdAtIso ?? this.createdAtIso,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'number': number,
    'issued': issued.toIso8601String(),
    'due': due.toIso8601String(),
    'clientId': clientId,
    'items': items.map((e) => e.toMap()).toList(),
    'discount': discount?.toMap(),
    'tax': tax?.toMap(),
    'shipping': shipping?.toMap(),
    'status': status.name,
    'templateId': templateId,
    'templateIndex': templateIndex,
    'accentColor': accentColor,
    'signatureX': signatureX,
    'signatureY': signatureY,
    'signatureScale': signatureScale,
    'signaturePngBase64': signaturePngBase64,
    'createdAtIso': createdAtIso,
    'updatedAtIso': updatedAtIso,
  };

  factory DocModelIM.fromMap(Map<String, dynamic> m) {
    final type = DocTypeIM.values.firstWhere(
      (e) => e.name == (m['type'] ?? 'invoice'),
      orElse: () => DocTypeIM.invoice,
    );

    return DocModelIM(
      id: m['id'].toString(),
      type: type,
      number: (m['number'] ?? '').toString(),
      issued:
          DateTime.tryParse((m['issued'] ?? '').toString()) ?? DateTime.now(),
      due: DateTime.tryParse((m['due'] ?? '').toString()) ?? DateTime.now(),
      clientId: m['clientId'] as String?,
      items: (m['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => DocItemIM.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      discount: m['discount'] is Map
          ? MoneyValueIM.fromMap(Map<String, dynamic>.from(m['discount']))
          : null,
      tax: m['tax'] is Map
          ? MoneyValueIM.fromMap(Map<String, dynamic>.from(m['tax']))
          : null,
      shipping: (type.hasShipping && m['shipping'] is Map)
          ? MoneyValueIM.fromMap(Map<String, dynamic>.from(m['shipping']))
          : null,
      status: DocStatusIM.values.firstWhere(
        (e) => e.name == (m['status'] ?? 'pending'),
        orElse: () => DocStatusIM.pending,
      ),
      templateId: (m['templateId'] ?? 0) as int,
      accentColor: (m['accentColor'] ?? 0xFF4775FF) as int,
      signaturePngBase64: m['signaturePngBase64'] as String?,
      templateIndex: (m['templateIndex'] ?? 0) as int,
      signatureX: (m['signatureX'] as num?)?.toDouble(),
      signatureY: (m['signatureY'] as num?)?.toDouble(),
      signatureScale: (m['signatureScale'] as num?)?.toDouble(),
      createdAtIso: (m['createdAtIso'] ?? '').toString(),
      updatedAtIso: (m['updatedAtIso'] ?? '').toString(),
    );
  }
}

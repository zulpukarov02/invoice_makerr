enum ItemUnitIM { none, days, hours }

class DocItemIM {
  final String id;
  final String name;
  final String description;
  final double price;
  final double qty;
  final ItemUnitIM unit;

  const DocItemIM({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    required this.qty,
    this.unit = ItemUnitIM.none,
  });

  double get lineTotal => price * qty;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'qty': qty,
    'unit': unit.name,
  };

  factory DocItemIM.fromMap(Map<String, dynamic> m) => DocItemIM(
    id: m['id'].toString(),
    name: (m['name'] ?? '').toString(),
    description: (m['description'] ?? '').toString(),
    price: _asDouble(m['price']),
    qty: _asDouble(m['qty']),

    unit: ItemUnitIM.values.firstWhere(
      (e) => e.name == (m['unit'] ?? 'none'),
      orElse: () => ItemUnitIM.none,
    ),
  );
}

double _asDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

enum ValueKindIM { percent, fixed }

class MoneyValueIM {
  final ValueKindIM kind;
  final double value;

  const MoneyValueIM({required this.kind, required this.value});

  Map<String, dynamic> toMap() => {'kind': kind.name, 'value': value};

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    if (v is String) {
      final s = v.trim().replaceAll(',', '.');
      return double.tryParse(s) ?? 0.0;
    }
    return 0.0;
  }

  static ValueKindIM _toKind(dynamic v) {
    if (v is String) {
      return ValueKindIM.values.firstWhere(
        (e) => e.name == v,
        orElse: () => ValueKindIM.fixed,
      );
    }
    if (v is int && v >= 0 && v < ValueKindIM.values.length) {
      return ValueKindIM.values[v];
    }
    return ValueKindIM.fixed;
  }

  factory MoneyValueIM.fromMap(Map<String, dynamic> m) =>
      MoneyValueIM(kind: _toKind(m['kind']), value: _toDouble(m['value']));
}

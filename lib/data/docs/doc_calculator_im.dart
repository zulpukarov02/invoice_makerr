import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'models/doc_model_im.dart';
import 'models/money_value_im.dart';

class DocCalculatorIM {
  static double subtotal(DocModelIM d) =>
      d.items.fold(0.0, (s, it) => s + it.lineTotal);

  static double _apply(MoneyValueIM? v, double base) {
    if (v == null) return 0;
    return v.kind == ValueKindIM.percent ? base * (v.value / 100.0) : v.value;
  }

  static double total(DocModelIM d) {
    final sub = subtotal(d);
    final discount = _apply(d.discount, sub);
    final base = (sub - discount).clamp(0.0, double.infinity);

    final tax = _apply(d.tax, base);
    final shipping = d.type.hasShipping ? _apply(d.shipping, base) : 0;

    return base + tax + shipping;
  }
}

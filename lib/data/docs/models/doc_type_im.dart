enum DocTypeIM { invoice, estimate }

extension DocTypeX on DocTypeIM {
  String get title => this == DocTypeIM.invoice ? 'Invoice' : 'Estimate';
  String get toTitle =>
      this == DocTypeIM.invoice ? 'Invoice to' : 'Estimate to';
  bool get hasShipping => this == DocTypeIM.invoice;
}

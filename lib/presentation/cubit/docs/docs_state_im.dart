import '../../../data/docs/models/doc_model_im.dart';

class DocsStateIM {
  final bool loading;
  final List<DocModelIM> docs;

  const DocsStateIM({required this.loading, required this.docs});

  factory DocsStateIM.initial() => const DocsStateIM(loading: true, docs: []);

  DocsStateIM copyWith({bool? loading, List<DocModelIM>? docs}) {
    return DocsStateIM(
      loading: loading ?? this.loading,
      docs: docs ?? this.docs,
    );
  }
}

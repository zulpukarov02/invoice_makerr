import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import '../../../data/docs/docs_service_im.dart';
import '../../../data/docs/models/doc_model_im.dart';
import 'docs_state_im.dart';

class DocsCubitIM extends Cubit<DocsStateIM> {
  final DocsServiceIM _service;

  DocsCubitIM(this._service) : super(DocsStateIM.initial());

  int get countInvoices =>
      state.docs.where((d) => d.type == DocTypeIM.invoice).length;
  int get countEstimates =>
      state.docs.where((d) => d.type == DocTypeIM.estimate).length;

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final list = _service.load();
    emit(state.copyWith(loading: false, docs: list));
  }

  Future<void> add(DocModelIM doc) async {
    final list = [...state.docs, doc];
    await _service.save(list);
    emit(state.copyWith(docs: list));
  }

  Future<void> update(DocModelIM doc) async {
    final list = state.docs.map((d) => d.id == doc.id ? doc : d).toList();
    await _service.save(list);
    emit(state.copyWith(docs: list));
  }

  Future<void> delete(String id) async {
    final list = state.docs.where((d) => d.id != id).toList();
    await _service.save(list);
    emit(state.copyWith(docs: list));
  }

  Future<void> upsert(DocModelIM doc) async {
    final list = List<DocModelIM>.from(state.docs);

    final i = list.indexWhere((d) => d.id == doc.id);
    if (i == -1) {
      list.add(doc);
    } else {
      list[i] = doc;
    }

    await _service.save(list);

    emit(state.copyWith(docs: List<DocModelIM>.from(list)));
  }

  bool canCreateNew(DocTypeIM type, bool isPremium) {
    if (isPremium) return true; // Платный юзер — безлимит

    // Считаем документы конкретного типа
    final count = state.docs.where((d) => d.type == type).length;

    // Если документов этого типа уже 1 или больше — запрещаем
    return count < 1;
  }
}

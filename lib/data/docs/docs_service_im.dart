import 'package:hive/hive.dart';
import 'models/doc_model_im.dart';

class DocsServiceIM {
  static const boxName = 'docs';
  static const _keyList = 'list';

  Box get _box => Hive.box(boxName);

  List<DocModelIM> load() {
    final raw = _box.get(_keyList, defaultValue: <dynamic>[]) as List;
    return raw
        .whereType<Map>()
        .map((e) => DocModelIM.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> save(List<DocModelIM> docs) async {
    await _box.put(_keyList, docs.map((d) => d.toMap()).toList());
  }

  Future<void> upsert(DocModelIM doc) async {
    final list = load();
    final i = list.indexWhere((d) => d.id == doc.id);

    if (i == -1) {
      await save([...list, doc]);
    } else {
      final updated = [...list]..[i] = doc;
      await save(updated);
    }
  }
}

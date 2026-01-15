import 'package:hive/hive.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';

class ClientsServiceIM {
  ClientsServiceIM(this._box);
  final Box _box;
  static const boxName = 'clients';
  static const _keyList = 'list';

  List<ClientModelIM> load() {
    final raw = _box.get(_keyList, defaultValue: <dynamic>[]) as List;
    return raw
        .whereType<Map>()
        .map((e) => ClientModelIM.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> save(List<ClientModelIM> clients) async {
    await _box.put(_keyList, clients.map((c) => c.toMap()).toList());
  }
}

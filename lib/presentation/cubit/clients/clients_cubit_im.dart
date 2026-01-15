import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/clients/clients_service_im.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'clients_state_im.dart';

class ClientsCubitIM extends Cubit<ClientsStateIM> {
  final ClientsServiceIM _service;

  ClientsCubitIM(this._service) : super(ClientsStateIM.initial()) {
    load();
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final list = _service.load();
    emit(state.copyWith(loading: false, clients: list));
  }

  Future<void> addClient(Map<String, dynamic> map) async {
    await add(
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
    );
  }

  Future<void> updateClient(String id, Map<String, dynamic> map) async {
    final updated = ClientModelIM.fromMap({...map, 'id': id});
    await update(updated);
  }

  Future<void> deleteClient(String id) async {
    await delete(id);
  }

  Future<void> add({
    required String name,
    String email = '',
    String phone = '',
    String address = '',
  }) async {
    final now = DateTime.now().toIso8601String();

    final c = ClientModelIM(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      createdAt: now,
      updatedAt: now,
    );

    final list = [...state.clients, c];
    await _service.save(list);
    emit(state.copyWith(clients: list));
  }

  Future<void> update(ClientModelIM updated) async {
    final now = DateTime.now().toIso8601String();
    final u = updated.copyWith(updatedAt: now);

    final list = state.clients.map((x) => x.id == u.id ? u : x).toList();
    await _service.save(list);
    emit(state.copyWith(clients: list));
  }

  Future<void> delete(String id) async {
    final list = state.clients.where((x) => x.id != id).toList();
    await _service.save(list);
    emit(state.copyWith(clients: list));
  }
}

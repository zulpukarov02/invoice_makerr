import 'package:invoice_maker/data/clients/model/client_model_im.dart';

class ClientsStateIM {
  final bool loading;
  final List<ClientModelIM> clients;

  const ClientsStateIM({required this.loading, required this.clients});

  factory ClientsStateIM.initial() =>
      const ClientsStateIM(loading: true, clients: []);

  ClientsStateIM copyWith({bool? loading, List<ClientModelIM>? clients}) {
    return ClientsStateIM(
      loading: loading ?? this.loading,
      clients: clients ?? this.clients,
    );
  }
}

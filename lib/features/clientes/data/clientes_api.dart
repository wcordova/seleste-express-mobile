import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/page_result.dart';
import '../../../core/providers.dart';
import '../domain/cliente.dart';

final clientesApiProvider = Provider<ClientesApi>(
  (ref) => ClientesApi(ref.watch(apiClientProvider)),
);

class ClientesApi {
  ClientesApi(this._api);

  final ApiClient _api;

  Future<PageResult<Cliente>> listar({
    String q = '',
    String pais = '',
    int page = 1,
  }) {
    return _api.getPage(
      '/api/v1/clientes',
      query: {'q': q, 'page': page, if (pais.isNotEmpty) 'pais': pais},
      parse: Cliente.fromJson,
    );
  }

  Future<Cliente> ficha(int id) =>
      _api.getData('/api/v1/clientes/$id', Cliente.fromJson);

  Future<Cliente> crear(Cliente cliente) {
    return _api
        .postJson('/api/v1/clientes', body: cliente.toJson())
        .then(
          (json) =>
              Cliente.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }

  Future<Cliente> actualizar(int id, Cliente cliente) {
    return _api
        .putJson('/api/v1/clientes/$id', body: cliente.toJson())
        .then(
          (json) =>
              Cliente.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }
}

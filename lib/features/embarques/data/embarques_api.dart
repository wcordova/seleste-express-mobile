import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/page_result.dart';
import '../../../core/providers.dart';
import '../domain/embarque.dart';

final embarquesApiProvider = Provider<EmbarquesApi>(
  (ref) => EmbarquesApi(ref.watch(apiClientProvider)),
);

class EmbarquesApi {
  EmbarquesApi(this._api);

  final ApiClient _api;

  Future<PageResult<Embarque>> listar({int? estado, int page = 1}) {
    return _api.getPage(
      '/api/v1/embarques',
      query: {'page': page, 'estado': ?estado},
      parse: Embarque.fromJson,
    );
  }

  Future<List<Embarque>> abiertos() async {
    final todos = <Embarque>[];
    var page = 1;
    while (page <= 10) {
      final pagina = await listar(estado: 0, page: page);
      todos.addAll(pagina.data);
      if (!pagina.hayMas) {
        break;
      }
      page++;
    }
    return todos;
  }

  Future<Embarque> crear(String descripcion) {
    return _api
        .postJson('/api/v1/embarques', body: {'descripcion': descripcion})
        .then(
          (json) =>
              Embarque.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }

  Future<Embarque> actualizar(int id, String descripcion) {
    return _api
        .putJson('/api/v1/embarques/$id', body: {'descripcion': descripcion})
        .then(
          (json) =>
              Embarque.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }

  Future<Embarque> cerrar(int id) {
    return _api
        .postJson('/api/v1/embarques/$id/cerrar')
        .then(
          (json) =>
              Embarque.fromJson(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }
}

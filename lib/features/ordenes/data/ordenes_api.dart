import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/page_result.dart';
import '../../../core/providers.dart';
import '../../clientes/domain/cliente.dart';
import '../domain/orden.dart';

final ordenesApiProvider = Provider<OrdenesApi>(
  (ref) => OrdenesApi(ref.watch(apiClientProvider)),
);

class OrdenesApi {
  OrdenesApi(this._api);

  final ApiClient _api;

  /// [tracking] 0 es sin enviar. [consolidado] true solo consolidadas,
  /// false solo las que van solas.
  Future<PageResult<OrdenResumen>> listar({
    int? estado,
    int? tracking,
    bool? consolidado,
    String q = '',
    int page = 1,
  }) {
    return _api.getPage(
      '/api/v1/ordenes',
      query: {
        'q': q,
        'page': page,
        'estado': ?estado,
        'tracking': ?tracking,
        'consolidado': ?switch (consolidado) {
          true => 'si',
          false => 'no',
          null => null,
        },
      },
      parse: OrdenResumen.fromJson,
    );
  }

  Future<OrdenDetalle> ficha(int id) =>
      _api.getData('/api/v1/ordenes/$id', OrdenDetalle.fromJson);

  Future<OrdenDetalle> guardar({
    int? id,
    required Cliente origen,
    required Cliente destino,
    required int ciudadOrigen,
    required int ciudadDestino,
    int? embarque,
    required bool cobroDestino,
  }) async {
    final body = {
      'origen': parteOrden(origen, ciudad: ciudadOrigen),
      'destino': parteOrden(destino, ciudad: ciudadDestino),
      'embarque': embarque ?? 0,
      'cobro_destino': cobroDestino,
    };
    final json = id == null
        ? await _api.postJson('/api/v1/ordenes', body: body)
        : await _api.putJson('/api/v1/ordenes/$id', body: body);
    return OrdenDetalle.fromJson(
      Map<String, dynamic>.from(json['data'] as Map),
    );
  }

  Future<ItemOrden> guardarItem({
    required int ordenId,
    int? itemId,
    required Map<String, dynamic> body,
  }) async {
    final json = itemId == null
        ? await _api.postJson('/api/v1/ordenes/$ordenId/items', body: body)
        : await _api.putJson(
            '/api/v1/ordenes/$ordenId/items/$itemId',
            body: body,
          );
    return ItemOrden.fromJson(Map<String, dynamic>.from(json['data'] as Map));
  }

  Future<void> eliminarItem({required int ordenId, required int itemId}) {
    return _api.deleteJson('/api/v1/ordenes/$ordenId/items/$itemId');
  }

  Future<OrdenDetalle> completar(int id) {
    return _api
        .postJson('/api/v1/ordenes/$id/completar')
        .then(
          (json) => OrdenDetalle.fromJson(
            Map<String, dynamic>.from(json['data'] as Map),
          ),
        );
  }

  Future<OrdenDetalle> cancelar(int id) {
    return _api
        .postJson('/api/v1/ordenes/$id/cancelar')
        .then(
          (json) => OrdenDetalle.fromJson(
            Map<String, dynamic>.from(json['data'] as Map),
          ),
        );
  }

  /// Guía tamaño carta con precios, o etiqueta térmica sin precios.
  Future<List<int>> pdf(int id, {FormatoPdf formato = FormatoPdf.guia}) => _api
      .getBytes('/api/v1/ordenes/$id/pdf', query: {'formato': formato.name});
}

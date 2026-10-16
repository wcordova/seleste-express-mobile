import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers.dart';
import '../domain/catalogo.dart';

final catalogosApiProvider = Provider<CatalogosApi>(
  (ref) => CatalogosApi(ref.watch(apiClientProvider)),
);

class CatalogosApi {
  CatalogosApi(this._api);

  final ApiClient _api;

  Future<List<Ciudad>> ciudades(String pais) async {
    final pagina = await _api.getPage(
      '/api/v1/ciudades',
      query: {'pais': pais},
      parse: Ciudad.fromJson,
    );
    return pagina.data;
  }

  Future<List<TipoProducto>> tiposProducto(String pais) async {
    final pagina = await _api.getPage(
      '/api/v1/tipos-producto',
      query: {'pais': pais},
      parse: TipoProducto.fromJson,
    );
    return pagina.data;
  }

  Future<List<Producto>> productos(int tipo) async {
    final pagina = await _api.getPage(
      '/api/v1/productos',
      query: {'tipo': tipo},
      parse: Producto.fromJson,
    );
    return pagina.data;
  }

  Future<Tarifa> tarifa({required int producto, required int ciudad}) {
    return _api.getData('/api/v1/tarifa/$producto/$ciudad', Tarifa.fromJson);
  }
}

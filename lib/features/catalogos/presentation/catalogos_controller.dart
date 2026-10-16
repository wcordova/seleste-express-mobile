import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/catalogos_api.dart';
import '../domain/catalogo.dart';

final catalogosProvider = AsyncNotifierProvider<CatalogosController, Catalogo>(
  CatalogosController.new,
);

class CatalogosController extends AsyncNotifier<Catalogo> {
  @override
  Future<Catalogo> build() async {
    final sesion = ref.watch(sesionProvider).valueOrNull;
    if (sesion == null) {
      return Catalogo.vacio();
    }
    final api = ref.read(catalogosApiProvider);
    final ciudadesGt = await api.ciudades('GT');
    final ciudadesUs = await api.ciudades('US');
    final tiposGt = await api.tiposProducto('GT');
    final tiposUs = await api.tiposProducto('US');
    return Catalogo(
      ciudadesGt: ciudadesGt,
      ciudadesUs: ciudadesUs,
      tiposGt: tiposGt,
      tiposUs: tiposUs,
      productos: const {},
    );
  }

  Future<List<Producto>> productosDe(int tipo) async {
    final actual = state.valueOrNull ?? Catalogo.vacio();
    final cache = actual.productos[tipo];
    if (cache != null) {
      return cache;
    }
    final lista = await ref.read(catalogosApiProvider).productos(tipo);
    state = AsyncData(actual.conProductos(tipo, lista));
    return lista;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../clientes/domain/cliente.dart';
import '../../clientes/presentation/recientes_controller.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';

const _sinCambio = Object();

class WizardData {
  const WizardData({
    this.ordenId,
    this.paso = 0,
    this.paisOrigen = 'GT',
    this.origen,
    this.destino,
    this.ciudadOrigen,
    this.ciudadDestino,
    this.embarqueId,
    this.cobroDestino = false,
    this.items = const [],
    this.guardando = false,
    this.error,
  });

  final int? ordenId;
  final int paso;
  /// País del remitente: `GT` o `US`. El destino es siempre el opuesto.
  final String paisOrigen;
  final Cliente? origen;
  final Cliente? destino;
  /// Ciudad/departamento del envío (no del catálogo de clientes).
  final int? ciudadOrigen;
  final int? ciudadDestino;
  final int? embarqueId;
  final bool cobroDestino;
  final List<ItemOrden> items;
  final bool guardando;
  final String? error;

  String get paisDestino => paisOpuesto(paisOrigen);

  WizardData copy({
    Object? ordenId = _sinCambio,
    int? paso,
    String? paisOrigen,
    Object? origen = _sinCambio,
    Object? destino = _sinCambio,
    Object? ciudadOrigen = _sinCambio,
    Object? ciudadDestino = _sinCambio,
    Object? embarqueId = _sinCambio,
    bool? cobroDestino,
    List<ItemOrden>? items,
    bool? guardando,
    Object? error = _sinCambio,
  }) {
    return WizardData(
      ordenId: ordenId == _sinCambio ? this.ordenId : ordenId as int?,
      paso: paso ?? this.paso,
      paisOrigen: paisOrigen ?? this.paisOrigen,
      origen: origen == _sinCambio ? this.origen : origen as Cliente?,
      destino: destino == _sinCambio ? this.destino : destino as Cliente?,
      ciudadOrigen: ciudadOrigen == _sinCambio
          ? this.ciudadOrigen
          : ciudadOrigen as int?,
      ciudadDestino: ciudadDestino == _sinCambio
          ? this.ciudadDestino
          : ciudadDestino as int?,
      embarqueId: embarqueId == _sinCambio
          ? this.embarqueId
          : embarqueId as int?,
      cobroDestino: cobroDestino ?? this.cobroDestino,
      items: items ?? this.items,
      guardando: guardando ?? this.guardando,
      error: error == _sinCambio ? this.error : error as String?,
    );
  }
}

final wizardProvider = AsyncNotifierProvider.autoDispose
    .family<WizardController, WizardData, int>(WizardController.new);

class WizardController extends AutoDisposeFamilyAsyncNotifier<WizardData, int> {
  @override
  Future<WizardData> build(int ordenId) async {
    if (ordenId <= 0) {
      return const WizardData();
    }
    final detalle = await ref.read(ordenesApiProvider).ficha(ordenId);
    if (!detalle.resumen.iniciada) {
      throw const ApiException(
        status: 422,
        error: 'La orden solo se edita mientras está iniciada.',
        mensajes: {},
      );
    }
    final paisOrigen = detalle.origenCliente?.pais.isNotEmpty == true
        ? detalle.origenCliente!.pais
        : (detalle.resumen.origen.isNotEmpty ? detalle.resumen.origen : 'GT');
    return WizardData(
      ordenId: detalle.resumen.orden,
      paisOrigen: paisOrigen == 'US' ? 'US' : 'GT',
      origen: detalle.origenCliente,
      destino: detalle.destinoCliente,
      ciudadOrigen: detalle.resumen.ciudadOrigen > 0
          ? detalle.resumen.ciudadOrigen
          : null,
      ciudadDestino: detalle.resumen.ciudadDestino > 0
          ? detalle.resumen.ciudadDestino
          : null,
      embarqueId: detalle.resumen.embarque,
      cobroDestino: detalle.resumen.cobraEnDestino,
      items: detalle.items,
    );
  }

  void elegirOrigen(Cliente cliente) =>
      _actualizar((data) => data.copy(origen: cliente, error: null));

  void elegirDestino(Cliente cliente) =>
      _actualizar((data) => data.copy(destino: cliente, error: null));

  void elegirCiudadOrigen(int? ciudad) =>
      _actualizar((data) => data.copy(ciudadOrigen: ciudad, error: null));

  void elegirCiudadDestino(int? ciudad) =>
      _actualizar((data) => data.copy(ciudadDestino: ciudad, error: null));

  /// Invierte la ruta GT↔US e intercambia los clientes y ciudades del envío.
  void invertirRuta() {
    _actualizar(
      (data) => data.copy(
        paisOrigen: data.paisDestino,
        origen: data.destino,
        destino: data.origen,
        ciudadOrigen: data.ciudadDestino,
        ciudadDestino: data.ciudadOrigen,
        error: null,
      ),
    );
  }

  void elegirEmbarque(int? id) =>
      _actualizar((data) => data.copy(embarqueId: id, error: null));

  void cobrarEnDestino(bool valor) =>
      _actualizar((data) => data.copy(cobroDestino: valor));

  void irA(int paso) =>
      _actualizar((data) => data.copy(paso: paso, error: null));

  Future<bool> guardarEncabezado() async {
    final actual = state.valueOrNull;
    if (actual == null || actual.origen == null || actual.destino == null) {
      _actualizar(
        (data) =>
            data.copy(error: 'Elige el cliente de origen y el de destino.'),
      );
      return false;
    }
    if (actual.origen!.pais != actual.paisOrigen ||
        actual.destino!.pais != actual.paisDestino) {
      _actualizar(
        (data) => data.copy(
          error:
              'Origen y destino deben ser países distintos (GT ↔ US).',
        ),
      );
      return false;
    }
    if ((actual.ciudadOrigen ?? 0) <= 0 || (actual.ciudadDestino ?? 0) <= 0) {
      _actualizar(
        (data) => data.copy(
          error:
              'Elige el departamento/ciudad del envío en origen y destino.',
        ),
      );
      return false;
    }
    _actualizar((data) => data.copy(guardando: true, error: null));
    try {
      final detalle = await ref
          .read(ordenesApiProvider)
          .guardar(
            id: actual.ordenId,
            origen: actual.origen!,
            destino: actual.destino!,
            ciudadOrigen: actual.ciudadOrigen!,
            ciudadDestino: actual.ciudadDestino!,
            embarque: actual.embarqueId,
            cobroDestino: actual.cobroDestino,
          );
      await ref.read(recientesProvider.notifier).recordar(actual.origen!);
      await ref.read(recientesProvider.notifier).recordar(actual.destino!);
      ref.read(listasVersionProvider.notifier).state++;
      state = AsyncData(
        actual.copy(
          guardando: false,
          ordenId: detalle.resumen.orden,
          ciudadOrigen: detalle.resumen.ciudadOrigen,
          ciudadDestino: detalle.resumen.ciudadDestino,
          items: detalle.items,
          paso: 1,
          error: null,
        ),
      );
      return true;
    } on ApiException catch (error) {
      state = AsyncData(actual.copy(guardando: false, error: error.detalle));
      return false;
    }
  }

  void reemplazarItem(ItemOrden item) {
    _actualizar((data) {
      final items = [
        for (final actual in data.items)
          if (actual.detalle != item.detalle) actual,
        item,
      ];
      return data.copy(items: items, error: null);
    });
  }

  void quitarItem(int detalle) {
    _actualizar((data) {
      return data.copy(
        items: [
          for (final item in data.items)
            if (item.detalle != detalle) item,
        ],
      );
    });
  }

  Future<void> recargarItems() async {
    final actual = state.valueOrNull;
    final id = actual?.ordenId;
    if (id == null) {
      return;
    }
    final detalle = await ref.read(ordenesApiProvider).ficha(id);
    _actualizar((data) => data.copy(items: detalle.items));
  }

  void _actualizar(WizardData Function(WizardData data) cambiar) {
    final actual = state.valueOrNull;
    if (actual == null) {
      return;
    }
    state = AsyncData(cambiar(actual));
  }
}

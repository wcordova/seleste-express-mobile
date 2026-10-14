import '../../../core/json.dart';

class Embarque {
  const Embarque({
    required this.embarque,
    required this.descripcion,
    required this.estado,
    this.usuario,
    this.cantConsolidados = 0,
    this.cantOrdenes = 0,
  });

  final int embarque;
  final String descripcion;
  final int estado;
  final String? usuario;
  final int cantConsolidados;
  final int cantOrdenes;

  bool get abierto => estado == 0;

  String get estadoTexto => abierto ? 'Abierto' : 'Cerrado';

  factory Embarque.fromJson(Map<String, dynamic> json) {
    return Embarque(
      embarque: asInt(json['embarque']),
      descripcion: asString(json['descripcion']),
      estado: asInt(json['estado']),
      usuario: asStringOrNull(json['usuario']),
      cantConsolidados: asInt(json['cant_consolidados']),
      cantOrdenes: asInt(json['cant_ordenes']),
    );
  }
}

import '../../../core/json.dart';

class Ciudad {
  const Ciudad({
    required this.ciudad,
    required this.nombre,
    required this.pais,
  });

  final int ciudad;
  final String nombre;
  final String pais;

  factory Ciudad.fromJson(Map<String, dynamic> json) {
    return Ciudad(
      ciudad: asInt(json['ciudad']),
      nombre: asString(json['nombre']),
      pais: asString(json['pais']),
    );
  }
}

class TipoProducto {
  const TipoProducto({
    required this.tipoProducto,
    required this.nombre,
    this.pais,
  });

  final int tipoProducto;
  final String nombre;
  final String? pais;

  factory TipoProducto.fromJson(Map<String, dynamic> json) {
    return TipoProducto(
      tipoProducto: asInt(json['tipo_producto']),
      nombre: asString(json['nombre']),
      pais: asStringOrNull(json['pais']),
    );
  }
}

class Producto {
  const Producto({
    required this.producto,
    required this.nombre,
    required this.tipoProducto,
  });

  final int producto;
  final String nombre;
  final int tipoProducto;

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      producto: asInt(json['producto']),
      nombre: asString(json['nombre']),
      tipoProducto: asInt(json['tipo_producto']),
    );
  }
}

class Tarifa {
  const Tarifa({
    required this.producto,
    required this.ciudad,
    required this.monto,
  });

  final int producto;
  final int ciudad;
  final double monto;

  factory Tarifa.fromJson(Map<String, dynamic> json) {
    return Tarifa(
      producto: asInt(json['producto']),
      ciudad: asInt(json['ciudad']),
      monto: asDouble(json['monto']),
    );
  }
}

class Catalogo {
  const Catalogo({
    required this.ciudadesGt,
    required this.ciudadesUs,
    required this.tiposGt,
    required this.tiposUs,
    required this.productos,
  });

  final List<Ciudad> ciudadesGt;
  final List<Ciudad> ciudadesUs;
  final List<TipoProducto> tiposGt;
  final List<TipoProducto> tiposUs;
  final Map<int, List<Producto>> productos;

  factory Catalogo.vacio() {
    return const Catalogo(
      ciudadesGt: [],
      ciudadesUs: [],
      tiposGt: [],
      tiposUs: [],
      productos: {},
    );
  }

  List<Ciudad> ciudadesDe(String pais) =>
      pais == 'US' ? ciudadesUs : ciudadesGt;

  List<TipoProducto> tiposDe(String pais) =>
      pais == 'US' ? tiposUs : tiposGt;

  Catalogo conProductos(int tipo, List<Producto> lista) {
    return Catalogo(
      ciudadesGt: ciudadesGt,
      ciudadesUs: ciudadesUs,
      tiposGt: tiposGt,
      tiposUs: tiposUs,
      productos: {...productos, tipo: lista},
    );
  }
}

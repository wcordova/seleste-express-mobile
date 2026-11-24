import '../../../core/json.dart';
import '../../clientes/domain/cliente.dart';
import 'peso.dart';

/// Formatos del PDF de la orden (`GET /api/v1/ordenes/{id}/pdf?formato=`).
enum FormatoPdf {
  /// Tamaño carta con detalle y precios, para compartir.
  guia,

  /// Térmica de 50 × 200 mm sin precios, para la impresora portátil.
  etiqueta;

  static FormatoPdf desde(String? valor) =>
      valor == etiqueta.name ? etiqueta : guia;
}

class OrdenResumen {
  const OrdenResumen({
    required this.orden,
    required this.origen,
    required this.destino,
    required this.estado,
    required this.ciudadOrigen,
    required this.ciudadDestino,
    required this.clienteOrigen,
    required this.clienteDestino,
    required this.cobroOrigenDestino,
    required this.origenNombres,
    required this.origenApellidos,
    required this.destinoNombres,
    required this.destinoApellidos,
    this.anio,
    this.embarque,
    this.tracking,
    this.consolidado,
  });

  final int orden;
  final int? anio;
  final String origen;
  final String destino;
  final int estado;
  final int ciudadOrigen;
  final int ciudadDestino;
  final int clienteOrigen;
  final int clienteDestino;
  final int? embarque;
  final int? tracking;
  final int? consolidado;
  final int cobroOrigenDestino;
  final String origenNombres;
  final String origenApellidos;
  final String destinoNombres;
  final String destinoApellidos;

  bool get iniciada => estado == 0;
  bool get completada => estado == 1;
  bool get cancelada => estado == 3;
  bool get cobraEnDestino => cobroOrigenDestino == 1;

  /// El servidor rechaza cancelar una orden enviada o consolidada.
  bool get cancelable =>
      (iniciada || completada) && tracking == null && consolidado == null;

  /// Completada que viaja por su cuenta, sin consolidado.
  bool get vaSola => completada && consolidado == null;

  String get estadoTexto {
    return switch (estado) {
      0 => 'Iniciada',
      1 => 'Completada',
      3 => 'Cancelada',
      _ => 'Estado $estado',
    };
  }

  String? get trackingTexto {
    if (!completada) {
      return null;
    }
    return switch (tracking) {
      1 => 'Enviada',
      2 => 'Recibida',
      3 => 'Finalizada',
      _ => 'Sin enviar',
    };
  }

  String get rutaTexto {
    final desde = '$origenNombres $origenApellidos'.trim();
    final hacia = '$destinoNombres $destinoApellidos'.trim();
    return '$desde → $hacia';
  }

  factory OrdenResumen.fromJson(Map<String, dynamic> json) {
    return OrdenResumen(
      orden: asInt(json['orden']),
      anio: asIntOrNull(json['anio']),
      origen: asString(json['origen']),
      destino: asString(json['destino']),
      estado: asInt(json['estado']),
      ciudadOrigen: asInt(json['ciudad_origen']),
      ciudadDestino: asInt(json['ciudad_destino']),
      clienteOrigen: asInt(json['cliente_origen']),
      clienteDestino: asInt(json['cliente_destino']),
      embarque: asIntOrNull(json['embarque']),
      tracking: asIntOrNull(json['tracking']),
      consolidado: asIntOrNull(json['consolidado']),
      cobroOrigenDestino: asInt(json['cobro_origen_destino']),
      origenNombres: asString(json['origen_nombres']),
      origenApellidos: asString(json['origen_apellidos']),
      destinoNombres: asString(json['destino_nombres']),
      destinoApellidos: asString(json['destino_apellidos']),
    );
  }
}

class ItemOrden {
  const ItemOrden({
    required this.detalle,
    required this.orden,
    required this.tipoProducto,
    required this.producto,
    required this.tarifa,
    required this.monedaTarifa,
    required this.valorDeclarado,
    required this.moneda,
    required this.peso,
    required this.pesoVolumetrico,
    required this.largo,
    required this.ancho,
    required this.alto,
    required this.unidadMedida,
    required this.descripcion,
    required this.enviosDomesticos,
    required this.cambio,
    this.nombreTipo,
    this.nombreProducto,
  });

  final int detalle;
  final int orden;
  final int tipoProducto;
  final int producto;
  final String? nombreTipo;
  final String? nombreProducto;
  final double tarifa;
  final int monedaTarifa;
  final double valorDeclarado;
  final int moneda;
  final double peso;
  final double pesoVolumetrico;
  final double largo;
  final double ancho;
  final double alto;
  final String unidadMedida;
  final String descripcion;
  final double enviosDomesticos;
  final double cambio;

  String get titulo {
    final tipo = nombreTipo ?? 'Tipo $tipoProducto';
    final productoNombre = nombreProducto ?? 'Producto $producto';
    return '$tipo · $productoNombre';
  }

  double get importe =>
      tarifa * baseCobrable(peso: peso, pesoVolumetrico: pesoVolumetrico);

  factory ItemOrden.fromJson(Map<String, dynamic> json) {
    return ItemOrden(
      detalle: asInt(json['detalle']),
      orden: asInt(json['orden']),
      tipoProducto: asInt(json['tipo_producto']),
      producto: asInt(json['producto']),
      nombreTipo: asStringOrNull(json['nombre_tipo']),
      nombreProducto: asStringOrNull(json['nombre_producto']),
      tarifa: asDouble(json['tarifa']),
      monedaTarifa: asInt(json['moneda_tarifa']),
      valorDeclarado: asDouble(json['valor_declarado']),
      moneda: asInt(json['moneda']),
      peso: asDouble(json['peso']),
      pesoVolumetrico: asDouble(json['peso_volumetrico']),
      largo: asDouble(json['largo']),
      ancho: asDouble(json['ancho']),
      alto: asDouble(json['alto']),
      unidadMedida: asString(json['unidad_medida']),
      descripcion: asString(json['descripcion']),
      enviosDomesticos: asDouble(json['envios_domesticos']),
      cambio: asDouble(json['cambio']),
    );
  }
}

class OrdenDetalle {
  const OrdenDetalle({
    required this.resumen,
    required this.items,
    this.origenCliente,
    this.destinoCliente,
  });

  final OrdenResumen resumen;
  final Cliente? origenCliente;
  final Cliente? destinoCliente;
  final List<ItemOrden> items;

  double get total {
    return items.fold<double>(0, (suma, item) => suma + item.importe);
  }

  factory OrdenDetalle.fromJson(Map<String, dynamic> json) {
    return OrdenDetalle(
      resumen: OrdenResumen.fromJson(json),
      origenCliente: _cliente(json['origen_cliente']),
      destinoCliente: _cliente(json['destino_cliente']),
      items: [
        for (final row in (json['items'] as List? ?? const []))
          if (row is Map) ItemOrden.fromJson(Map<String, dynamic>.from(row)),
      ],
    );
  }
}

Cliente? _cliente(Object? value) {
  if (value is! Map) {
    return null;
  }
  return Cliente.fromJson(Map<String, dynamic>.from(value));
}

Map<String, dynamic> parteOrden(Cliente cliente, {required int ciudad}) {
  return {
    if (cliente.cliente > 0) 'id': cliente.cliente,
    'nombres': cliente.nombres,
    'apellidos': cliente.apellidos,
    'pais': cliente.pais,
    'ciudad': ciudad,
    'direccion': cliente.direccion,
    'correo': cliente.correo,
    'telefono': cliente.telefono,
  };
}

/// País opuesto en la ruta GT ↔ US.
String paisOpuesto(String pais) => pais == 'US' ? 'GT' : 'US';

String nombrePais(String pais) =>
    pais == 'US' ? 'Estados Unidos' : 'Guatemala';

import '../../../core/json.dart';

class EtapaFlujo {
  const EtapaFlujo({
    required this.clave,
    required this.nombre,
    required this.total,
  });

  factory EtapaFlujo.fromJson(Map<String, dynamic> json) => EtapaFlujo(
    clave: asString(json['clave']),
    nombre: asString(json['nombre']),
    total: asInt(json['total']),
  );

  final String clave;
  final String nombre;
  final int total;
}

class ConteoConsolidado {
  const ConteoConsolidado({required this.nombre, required this.total});

  factory ConteoConsolidado.fromJson(Map<String, dynamic> json) =>
      ConteoConsolidado(
        nombre: asString(json['nombre']),
        total: asInt(json['total']),
      );

  final String nombre;
  final int total;
}

class GuiaEstancada {
  const GuiaEstancada({
    required this.orden,
    required this.codigo,
    required this.etapa,
    required this.destino,
    required this.ciudad,
    required this.dias,
  });

  factory GuiaEstancada.fromJson(Map<String, dynamic> json) => GuiaEstancada(
    orden: asInt(json['orden']),
    codigo: asString(json['codigo']),
    etapa: asString(json['etapa']),
    destino: asString(json['destino']),
    ciudad: asString(json['ciudad']),
    dias: asInt(json['dias']),
  );

  final int orden;
  final String codigo;
  final String etapa;
  final String destino;
  final String ciudad;
  final int dias;
}

/// Indicadores del mes; la API solo los envía al administrador.
class ResumenMes {
  const ResumenMes({
    required this.ingresosUsd,
    required this.ingresosGtq,
    required this.ingresosVariacion,
    required this.guias,
    required this.guiasVariacion,
    required this.porCobrarUsd,
    required this.porCobrarGuias,
  });

  factory ResumenMes.fromJson(Map<String, dynamic> json) => ResumenMes(
    ingresosUsd: asDouble(json['ingresos_usd']),
    ingresosGtq: asDouble(json['ingresos_gtq']),
    ingresosVariacion: json['ingresos_variacion'] == null
        ? null
        : asDouble(json['ingresos_variacion']),
    guias: asInt(json['guias']),
    guiasVariacion: json['guias_variacion'] == null
        ? null
        : asDouble(json['guias_variacion']),
    porCobrarUsd: asDouble(json['por_cobrar_usd']),
    porCobrarGuias: asInt(json['por_cobrar_guias']),
  );

  final double ingresosUsd;
  final double ingresosGtq;
  final double? ingresosVariacion;
  final int guias;
  final double? guiasVariacion;
  final double porCobrarUsd;
  final int porCobrarGuias;
}

class Dashboard {
  const Dashboard({
    required this.etiqueta,
    required this.flujo,
    required this.consolidados,
    required this.estancadas,
    required this.diasEstancada,
    required this.mes,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) => Dashboard(
    etiqueta: asString(json['etiqueta']),
    flujo: _lista(json['flujo'], EtapaFlujo.fromJson),
    consolidados: _lista(json['consolidados'], ConteoConsolidado.fromJson),
    estancadas: _lista(json['estancadas'], GuiaEstancada.fromJson),
    diasEstancada: asInt(json['dias_estancada'], 7),
    mes: json['mes'] is Map
        ? ResumenMes.fromJson(Map<String, dynamic>.from(json['mes'] as Map))
        : null,
  );

  final String etiqueta;
  final List<EtapaFlujo> flujo;
  final List<ConteoConsolidado> consolidados;
  final List<GuiaEstancada> estancadas;
  final int diasEstancada;
  final ResumenMes? mes;

  static List<T> _lista<T>(
    Object? raw,
    T Function(Map<String, dynamic>) parse,
  ) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((e) => parse(Map<String, dynamic>.from(e)))
        .toList();
  }
}

/// Filtros de la lista de órdenes equivalentes a cada etapa del flujo.
class FiltroEtapa {
  const FiltroEtapa({required this.estado, this.tracking, this.consolidado});

  final int estado;
  final int? tracking;
  final bool? consolidado;

  static FiltroEtapa? de(String clave) => switch (clave) {
    'iniciadas' => const FiltroEtapa(estado: 0),
    'sueltas' => const FiltroEtapa(estado: 1, tracking: 0, consolidado: false),
    'consolidadas' => const FiltroEtapa(
      estado: 1,
      tracking: 0,
      consolidado: true,
    ),
    'en_ruta' => const FiltroEtapa(estado: 1, tracking: 1),
    'recibidas' => const FiltroEtapa(estado: 1, tracking: 2),
    _ => null,
  };
}

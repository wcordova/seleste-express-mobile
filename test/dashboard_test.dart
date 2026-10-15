import 'package:flutter_test/flutter_test.dart';
import 'package:seleste_express_mobile/core/json.dart';
import 'package:seleste_express_mobile/features/dashboard/domain/dashboard.dart';

void main() {
  test('las fechas se muestran como dd/MM/yyyy', () {
    expect(fechaCorta('2026-10-05'), '05/10/2026');
    expect(fechaCorta('2026-10-15 13:45:00'), '15/10/2026');
    expect(fechaCorta(null), '');
    expect(fechaCorta('sin fecha'), 'sin fecha');
  });

  test('parsea el resumen del administrador', () {
    final d = Dashboard.fromJson({
      'etiqueta': 'Octubre 2026',
      'flujo': [
        {'clave': 'iniciadas', 'nombre': 'Iniciadas', 'total': 2},
        {'clave': 'en_ruta', 'nombre': 'En ruta', 'total': '1'},
      ],
      'consolidados': [
        {'nombre': 'Inicializados', 'total': 3},
      ],
      'estancadas': [
        {
          'orden': 9,
          'codigo': 'GT-2026-9',
          'etapa': 'En ruta',
          'destino': 'Ana López',
          'ciudad': 'Miami',
          'ultimo': '2026-10-01',
          'dias': 14,
        },
      ],
      'dias_estancada': 7,
      'mes': {
        'ingresos_usd': 120.5,
        'ingresos_gtq': 939.9,
        'ingresos_variacion': null,
        'guias': 4,
        'guias_variacion': -12.5,
        'por_cobrar_usd': 22,
        'por_cobrar_guias': 1,
      },
    });

    expect(d.flujo.map((e) => e.total), [2, 1]);
    expect(d.consolidados.single.total, 3);
    expect(d.estancadas.single.dias, 14);
    expect(d.mes?.ingresosUsd, 120.5);
    expect(d.mes?.ingresosVariacion, isNull);
    expect(d.mes?.guiasVariacion, -12.5);
  });

  test('sin mes cuando el rol no es administrador', () {
    final d = Dashboard.fromJson({'flujo': [], 'mes': null});
    expect(d.mes, isNull);
    expect(d.estancadas, isEmpty);
    expect(d.diasEstancada, 7);
  });

  test('cada etapa abre su filtro de órdenes', () {
    expect(FiltroEtapa.de('iniciadas')?.estado, 0);
    final sueltas = FiltroEtapa.de('sueltas')!;
    expect(
      [sueltas.estado, sueltas.tracking, sueltas.consolidado],
      [1, 0, false],
    );
    expect(FiltroEtapa.de('consolidadas')?.consolidado, isTrue);
    expect(FiltroEtapa.de('en_ruta')?.tracking, 1);
    expect(FiltroEtapa.de('recibidas')?.tracking, 2);
    expect(FiltroEtapa.de('otra'), isNull);
  });
}

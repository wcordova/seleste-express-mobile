import 'package:flutter_test/flutter_test.dart';
import 'package:seleste_express_mobile/features/clientes/domain/cliente.dart';
import 'package:seleste_express_mobile/features/ordenes/domain/orden.dart';

void main() {
  Map<String, dynamic> json({
    int estado = 1,
    Object? tracking,
    Object? consolidado,
  }) {
    return {
      'orden': 12,
      'anio': 2026,
      'origen': 'GT',
      'destino': 'US',
      'estado': estado,
      'tracking': tracking,
      'consolidado': consolidado,
      'ciudad_origen': 1,
      'ciudad_destino': 2,
      'cliente_origen': 3,
      'cliente_destino': 4,
      'cobro_origen_destino': 0,
      'origen_nombres': 'Ana',
      'origen_apellidos': 'López',
      'destino_nombres': 'Luis',
      'destino_apellidos': 'Pérez',
    };
  }

  test('cancelada es el estado 3 y no muestra tracking', () {
    final orden = OrdenResumen.fromJson(json(estado: 3, tracking: 1));
    expect(orden.cancelada, isTrue);
    expect(orden.estadoTexto, 'Cancelada');
    expect(orden.trackingTexto, isNull);
  });

  test('una completada muestra tracking y consolidado', () {
    final orden = OrdenResumen.fromJson(json(tracking: 2, consolidado: 8));
    expect(orden.completada, isTrue);
    expect(orden.trackingTexto, 'Recibida');
    expect(orden.consolidado, 8);
  });

  test('sin tracking la completada dice sin enviar', () {
    final orden = OrdenResumen.fromJson(json());
    expect(orden.trackingTexto, 'Sin enviar');
    expect(orden.consolidado, isNull);
  });

  test('solo se cancela sin tracking ni consolidado', () {
    expect(OrdenResumen.fromJson(json(estado: 0)).cancelable, isTrue);
    expect(OrdenResumen.fromJson(json()).cancelable, isTrue);
    expect(OrdenResumen.fromJson(json(tracking: 1)).cancelable, isFalse);
    expect(OrdenResumen.fromJson(json(consolidado: 8)).cancelable, isFalse);
    expect(OrdenResumen.fromJson(json(estado: 3)).cancelable, isFalse);
  });

  test('el formato del PDF sale del parámetro de la ruta', () {
    expect(FormatoPdf.desde('etiqueta'), FormatoPdf.etiqueta);
    expect(FormatoPdf.desde('guia'), FormatoPdf.guia);
    expect(FormatoPdf.desde(null), FormatoPdf.guia);
    expect(FormatoPdf.desde('otro'), FormatoPdf.guia);
  });

  test('parteOrden incluye el país del cliente y la ciudad del envío', () {
    const cliente = Cliente(
      cliente: 7,
      nombres: 'Ana',
      apellidos: 'López',
      direccion: 'Calle 1',
      pais: 'US',
    );
    final parte = parteOrden(cliente, ciudad: 2);
    expect(parte['pais'], 'US');
    expect(parte['ciudad'], 2);
    expect(parte.containsKey('id'), isTrue);
    expect(paisOpuesto('GT'), 'US');
    expect(paisOpuesto('US'), 'GT');
    expect(nombrePais('US'), 'Estados Unidos');
  });

  test('va sola si está completada y sin consolidado', () {
    expect(OrdenResumen.fromJson(json(tracking: 3)).vaSola, isTrue);
    expect(OrdenResumen.fromJson(json(consolidado: 8)).vaSola, isFalse);
    expect(OrdenResumen.fromJson(json(estado: 0)).vaSola, isFalse);
  });
}

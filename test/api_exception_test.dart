import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seleste_express_mobile/core/api/api_exception.dart';
import 'package:seleste_express_mobile/features/clientes/domain/cliente.dart';

void main() {
  test('lee el error y los mensajes de campo', () {
    final options = RequestOptions(path: '/api/v1/clientes');
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: options,
        statusCode: 422,
        data: {
          'error': 'Revise el formulario.',
          'mensajes': {'nit': 'Ya existe el cliente.'},
        },
      ),
    );

    final api = ApiException.fromDio(error);

    expect(api.status, 422);
    expect(api.detalle, 'Revise el formulario.\nYa existe el cliente.');
  });

  test('un cliente inactivo llega como 0 o 1', () {
    final cliente = Cliente.fromJson({
      'cliente': 4,
      'nombres': 'Elena',
      'apellidos': 'Cliente',
      'direccion': 'Zona 1',
      'pais': 'GT',
      'inactivo': 0,
    });

    expect(cliente.inactivo, isFalse);
    expect(cliente.nombreCompleto, 'Elena Cliente');
    expect(cliente.toJson().containsKey('ciudad'), isFalse);
  });
}

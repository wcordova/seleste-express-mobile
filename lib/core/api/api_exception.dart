import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.status,
    required this.error,
    required this.mensajes,
  });

  final int status;
  final String error;
  final Map<String, String> mensajes;

  String get detalle {
    if (mensajes.isEmpty) {
      return error;
    }
    return '$error\n${mensajes.values.join('\n')}';
  }

  factory ApiException.fromDio(DioException exception) {
    final status = exception.response?.statusCode ?? 0;
    final body = exception.response?.data;
    if (body is Map) {
      final mensajes = <String, String>{};
      final raw = body['mensajes'];
      if (raw is Map) {
        raw.forEach((key, value) {
          mensajes['$key'] = '$value';
        });
      }
      final error = body['error'];
      return ApiException(
        status: status,
        error: error == null || '$error'.isEmpty ? 'Error de la API' : '$error',
        mensajes: mensajes,
      );
    }

    if (exception.type == DioExceptionType.connectionError ||
        exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        status: status,
        error: 'No hay conexión con el servidor.',
        mensajes: const {},
      );
    }

    return ApiException(
      status: status,
      error: 'No se pudo completar la solicitud.',
      mensajes: const {},
    );
  }
}

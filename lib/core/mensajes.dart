import 'api/api_exception.dart';

String mensajeError(Object error) {
  if (error is ApiException) {
    return error.detalle;
  }
  return 'Ocurrió un error inesperado.';
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Puente para que el cliente HTTP cierre la sesión en un 401
/// sin importar el controlador de autenticación.
class SesionPuerta {
  Future<void> Function()? alExpirar;
}

final sesionPuertaProvider = Provider<SesionPuerta>((ref) => SesionPuerta());

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/sesion_puerta.dart';
import '../data/auth_api.dart';
import '../domain/sesion.dart';

final sesionProvider = AsyncNotifierProvider<SesionController, Sesion?>(
  SesionController.new,
);

class SesionController extends AsyncNotifier<Sesion?> {
  @override
  Future<Sesion?> build() {
    ref.read(sesionPuertaProvider).alExpirar = cerrarLocal;
    return _restaurar();
  }

  Future<Sesion?> _restaurar() async {
    final token = await ref.read(tokenStoreProvider).read();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final actual = await ref.read(authApiProvider).me();
      return actual.conToken(token);
    } on ApiException catch (error) {
      if (error.status == 401) {
        await ref.read(tokenStoreProvider).clear();
        return null;
      }
      rethrow;
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final sesion = await ref
        .read(authApiProvider)
        .entrar(username: username, password: password);
    await ref.read(tokenStoreProvider).write(sesion.token);
    state = AsyncData(sesion);
  }

  Future<void> logout() async {
    try {
      await ref.read(authApiProvider).logout();
    } catch (_) {
      // Si el token ya no sirve, igual borramos la copia local.
    }
    await cerrarLocal();
  }

  Future<void> cerrarLocal() async {
    await ref.read(tokenStoreProvider).clear();
    state = const AsyncData(null);
  }
}

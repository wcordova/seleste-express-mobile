import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/env.dart';
import '../../../core/providers.dart';
import '../domain/sesion.dart';

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);

class AuthApi {
  AuthApi(this._api);

  final ApiClient _api;

  Future<Sesion> entrar({required String username, required String password}) {
    return _api
        .postJson(
          '/api/v1/auth/login',
          sinToken: true,
          notifyUnauthorized: false,
          body: {
            'username': username,
            'password': password,
            'dispositivo': 'flutter-${AppEnv.flavor}',
          },
        )
        .then(
          (json) =>
              Sesion.fromLogin(Map<String, dynamic>.from(json['data'] as Map)),
        );
  }

  Future<Sesion> me() {
    return _api.getData(
      '/api/v1/auth/me',
      Sesion.fromMe,
      notifyUnauthorized: false,
    );
  }

  Future<void> logout() {
    return _api.postJson('/api/v1/auth/logout');
  }
}

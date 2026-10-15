import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/dashboard.dart';

final dashboardApiProvider = Provider<DashboardApi>(
  (ref) => DashboardApi(ref.watch(apiClientProvider)),
);

final dashboardProvider = FutureProvider.autoDispose<Dashboard?>((ref) async {
  ref.watch(listasVersionProvider);
  final sesion = ref.watch(sesionProvider).valueOrNull;
  if (sesion == null) {
    return null;
  }
  return ref.read(dashboardApiProvider).resumen();
});

class DashboardApi {
  DashboardApi(this._api);

  final ApiClient _api;

  Future<Dashboard> resumen() =>
      _api.getData('/api/v1/dashboard', Dashboard.fromJson);
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/clientes/presentation/cliente_ficha_screen.dart';
import '../../features/clientes/presentation/cliente_form_screen.dart';
import '../../features/clientes/presentation/clientes_screen.dart';
import '../../features/clientes/presentation/elegir_cliente_screen.dart';
import '../../features/embarques/presentation/embarques_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/ordenes/domain/orden.dart';
import '../../features/ordenes/presentation/item_form_screen.dart';
import '../../features/ordenes/presentation/orden_detalle_screen.dart';
import '../../features/ordenes/presentation/orden_wizard_screen.dart';
import '../../features/ordenes/presentation/ordenes_screen.dart';
import '../../features/ordenes/presentation/pdf_screen.dart';
import '../widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresco = _Refresco(ref);
  ref.onDispose(refresco.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresco,
    redirect: (context, state) {
      final sesion = ref.read(sesionProvider);
      final ruta = state.matchedLocation;
      if (sesion.isLoading) {
        return ruta == '/splash' ? null : '/splash';
      }
      final entro = sesion.valueOrNull != null;
      if (!entro) {
        return ruta == '/login' ? null : '/login';
      }
      if (ruta == '/login' || ruta == '/splash') {
        return '/inicio';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/inicio',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/ordenes',
            builder: (context, state) => const OrdenesScreen(),
          ),
          GoRoute(
            path: '/clientes',
            builder: (context, state) => const ClientesScreen(),
          ),
          GoRoute(
            path: '/embarques',
            builder: (context, state) => const EmbarquesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ordenes/nueva',
        builder: (context, state) => const OrdenWizardScreen(),
      ),
      GoRoute(
        path: '/ordenes/:id/editar',
        builder: (context, state) => OrdenWizardScreen(ordenId: _id(state)),
      ),
      GoRoute(
        path: '/ordenes/:id/pdf',
        builder: (context, state) => PdfScreen(
          id: _id(state),
          formato: FormatoPdf.desde(state.uri.queryParameters['formato']),
        ),
      ),
      GoRoute(
        path: '/ordenes/:id/items/nuevo',
        builder: (context, state) => ItemFormScreen(
          ordenId: _id(state),
          ciudadDestino:
              int.tryParse(state.uri.queryParameters['ciudad'] ?? '') ?? 0,
          paisDestino: state.uri.queryParameters['pais'] == 'GT' ? 'GT' : 'US',
        ),
      ),
      GoRoute(
        path: '/ordenes/:id/items/:item',
        builder: (context, state) => ItemFormScreen(
          ordenId: _id(state),
          itemId: int.parse(state.pathParameters['item']!),
          ciudadDestino:
              int.tryParse(state.uri.queryParameters['ciudad'] ?? '') ?? 0,
          paisDestino: state.uri.queryParameters['pais'] == 'GT' ? 'GT' : 'US',
        ),
      ),
      GoRoute(
        path: '/ordenes/:id',
        builder: (context, state) => OrdenDetalleScreen(id: _id(state)),
      ),
      GoRoute(
        path: '/clientes/nuevo',
        builder: (context, state) =>
            ClienteFormScreen(paisInicial: state.uri.queryParameters['pais']),
      ),
      GoRoute(
        path: '/clientes/elegir',
        builder: (context, state) => ElegirClienteScreen(
          pais: state.uri.queryParameters['pais'] ?? 'GT',
        ),
      ),
      GoRoute(
        path: '/clientes/:id/editar',
        builder: (context, state) => ClienteFormScreen(clienteId: _id(state)),
      ),
      GoRoute(
        path: '/clientes/:id',
        builder: (context, state) => ClienteFichaScreen(id: _id(state)),
      ),
    ],
  );
});

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

class _Refresco extends ChangeNotifier {
  _Refresco(this.ref) {
    _sub = ref.listen(sesionProvider, (_, _) => notifyListeners());
  }

  final Ref ref;
  late final ProviderSubscription<AsyncValue<dynamic>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

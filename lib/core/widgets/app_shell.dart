import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  int _indice(String ruta) {
    if (ruta.startsWith('/ordenes')) {
      return 1;
    }
    if (ruta.startsWith('/clientes')) {
      return 2;
    }
    if (ruta.startsWith('/embarques')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ruta = GoRouterState.of(context).uri.path;
    final sesion = ref.watch(sesionProvider).valueOrNull;
    final rol = sesion?.usuario.rol == 1 ? 'Admin' : 'Envíos';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleste Express'),
        actions: [
          if (sesion != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(rol),
              ),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => ref.read(sesionProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice(ruta),
        onDestinationSelected: (indice) {
          const rutas = ['/inicio', '/ordenes', '/clientes', '/embarques'];
          context.go(rutas[indice]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Órdenes',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            selectedIcon: Icon(Icons.local_shipping),
            label: 'Embarques',
          ),
        ],
      ),
    );
  }
}

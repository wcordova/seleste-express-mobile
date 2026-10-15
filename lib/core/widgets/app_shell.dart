import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import 'marca.dart';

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
        flexibleSpace: const FondoBarra(),
        titleSpacing: 16,
        title: const Row(
          children: [
            LogoSeleste(size: 32, conBorde: true),
            SizedBox(width: 10),
            Text('Seleste Express'),
          ],
        ),
        actions: [
          if (sesion != null)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  rol,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => ref.read(sesionProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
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

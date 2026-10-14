import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/auth_controller.dart';
import '../catalogos/presentation/catalogos_controller.dart';
import '../ordenes/presentation/ordenes_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider).valueOrNull;
    ref.watch(catalogosProvider);
    final cambio = sesion?.tipoCambio;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Hola, ${sesion?.usuario.nombre ?? ''}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          cambio == null
              ? 'Sin tipo de cambio'
              : 'Tipo de cambio ${cambio.cambio}${cambio.fecha == null ? '' : ' · ${cambio.fecha}'}',
        ),
        const SizedBox(height: 20),
        _Acceso(
          icono: Icons.add_box_outlined,
          titulo: 'Nueva orden',
          detalle: 'Origen, destino, ítems y total',
          onTap: () => context.push('/ordenes/nueva'),
        ),
        _Acceso(
          icono: Icons.inventory_2_outlined,
          titulo: 'Órdenes iniciadas',
          detalle: 'Sigue las guías que aún no se completan',
          onTap: () {
            ref.read(filtroOrdenesProvider.notifier).state = 0;
            context.go('/ordenes');
          },
        ),
        _Acceso(
          icono: Icons.people_outline,
          titulo: 'Clientes',
          detalle: 'Buscar, crear y editar',
          onTap: () => context.go('/clientes'),
        ),
        _Acceso(
          icono: Icons.local_shipping_outlined,
          titulo: 'Embarques',
          detalle: sesion?.esAdmin == true
              ? 'Crear, editar y cerrar'
              : 'Embarques abiertos',
          onTap: () => context.go('/embarques'),
        ),
      ],
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onTap,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo),
        subtitle: Text(detalle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

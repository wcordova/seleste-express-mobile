import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/json.dart';
import '../auth/presentation/auth_controller.dart';
import '../catalogos/presentation/catalogos_controller.dart';
import '../dashboard/data/dashboard_api.dart';
import '../dashboard/presentation/resumen_dashboard.dart';
import '../ordenes/presentation/ordenes_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider).valueOrNull;
    ref.watch(catalogosProvider);
    final cambio = sesion?.tipoCambio;
    final textoCambio = cambio == null
        ? 'Sin tipo de cambio'
        : 'Tipo de cambio ${cambio.cambio}${cambio.fecha == null ? '' : ' · ${fechaCorta(cambio.fecha)}'}';

    return RefreshIndicator(
      onRefresh: () => ref.refresh(dashboardProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          _Encabezado(
            saludo: 'Hola, ${sesion?.usuario.nombre ?? ''}',
            cambio: textoCambio,
          ),
          const SizedBox(height: 20),
          const ResumenDashboard(),
          const SizedBox(height: 20),
          _Acceso(
            destacado: true,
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
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.saludo, required this.cambio});

  final String saludo;
  final String cambio;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(saludo, style: texto.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.currency_exchange,
                  color: scheme.secondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(cambio, style: texto.bodyMedium)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onTap,
    this.destacado = false,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback onTap;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final fondo = destacado ? scheme.primary : Colors.white;
    final tinta = destacado ? scheme.onPrimary : scheme.onSurface;
    final detalleColor = destacado
        ? scheme.onPrimary.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: fondo,
        elevation: 1,
        shadowColor: scheme.primary.withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: destacado ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: destacado
                          ? scheme.onPrimary.withValues(alpha: 0.16)
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icono,
                      color: destacado ? scheme.onPrimary : scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: texto.titleMedium?.copyWith(
                            color: tinta,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detalle,
                          style: texto.bodyMedium?.copyWith(
                            color: detalleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: detalleColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

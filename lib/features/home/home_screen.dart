import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/json.dart';
import '../../core/widgets/efectos.dart';
import '../../core/widgets/marca.dart';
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
          Aparecer(
            child: _Encabezado(
              saludo: 'Hola, ${sesion?.usuario.nombre ?? ''}',
              cambio: textoCambio,
            ),
          ),
          const SizedBox(height: 22),
          const Aparecer(posicion: 1, child: ResumenDashboard()),
          const SizedBox(height: 22),
          Aparecer(
            posicion: 2,
            child: _Acceso(
              destacado: true,
              icono: Icons.add_box_outlined,
              titulo: 'Nueva orden',
              detalle: 'Origen, destino, ítems y total',
              onTap: () => context.push('/ordenes/nueva'),
            ),
          ),
          Aparecer(
            posicion: 3,
            child: _Acceso(
              icono: Icons.inventory_2_outlined,
              titulo: 'Órdenes iniciadas',
              detalle: 'Sigue las guías que aún no se completan',
              onTap: () {
                ref.read(filtroOrdenesProvider.notifier).state = 0;
                context.go('/ordenes');
              },
            ),
          ),
          Aparecer(
            posicion: 4,
            child: _Acceso(
              icono: Icons.people_outline,
              titulo: 'Clientes',
              detalle: 'Buscar, crear y editar',
              onTap: () => context.go('/clientes'),
            ),
          ),
          Aparecer(
            posicion: 5,
            child: _Acceso(
              icono: Icons.local_shipping_outlined,
              titulo: 'Embarques',
              detalle: sesion?.esAdmin == true
                  ? 'Crear, editar y cerrar'
                  : 'Embarques abiertos',
              onTap: () => context.go('/embarques'),
            ),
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
    final texto = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: Marca.degradadoProfundo,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Marca.azulProfundo.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: _Circulo(size: 150, alpha: 0.08),
          ),
          Positioned(
            bottom: -50,
            right: 70,
            child: _Circulo(size: 100, alpha: 0.06),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saludo,
                  style: texto.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '¿Qué enviamos hoy?',
                  style: texto.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.currency_exchange_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          cambio,
                          style: texto.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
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
    final tinta = destacado ? Colors.white : scheme.onSurface;
    final detalleColor = destacado
        ? Colors.white.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;
    final radio = BorderRadius.circular(18);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Presionable(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: destacado ? null : Colors.white,
            gradient: destacado ? Marca.degradadoProfundo : null,
            borderRadius: radio,
            boxShadow: [
              BoxShadow(
                color: destacado
                    ? Marca.azul.withValues(alpha: 0.32)
                    : Marca.azulProfundo.withValues(alpha: 0.07),
                blurRadius: destacado ? 18 : 12,
                offset: Offset(0, destacado ? 8 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radio,
            child: _contenido(context, texto, tinta, detalleColor, radio),
          ),
        ),
      ),
    );
  }

  Widget _contenido(
    BuildContext context,
    TextTheme texto,
    Color tinta,
    Color detalleColor,
    BorderRadius radio,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: radio,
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
                      style: texto.bodyMedium?.copyWith(color: detalleColor),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: detalleColor),
            ],
          ),
        ),
      ),
    );
  }
}

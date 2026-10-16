import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/efectos.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../../../core/widgets/registro_tile.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';
import 'indicadores_orden.dart';

final ordenDetalleProvider = FutureProvider.family<OrdenDetalle, int>((
  ref,
  id,
) {
  return ref.watch(ordenesApiProvider).ficha(id);
});

class OrdenDetalleScreen extends ConsumerWidget {
  const OrdenDetalleScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(ordenDetalleProvider(id));
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const FondoBarra(),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/ordenes');
            }
          },
        ),
        title: Text('Orden $id'),
      ),
      body: detalle.when(
        loading: () => const EsqueletoDetalle(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(ordenDetalleProvider(id)),
        ),
        data: (orden) => _Cuerpo(orden: orden),
      ),
    );
  }
}

class _Cuerpo extends ConsumerWidget {
  const _Cuerpo({required this.orden});

  final OrdenDetalle orden;

  Future<void> _accion(
    BuildContext context,
    WidgetRef ref,
    Future<OrdenDetalle> Function() llamada,
  ) async {
    try {
      await llamada();
      ref.invalidate(ordenDetalleProvider(orden.resumen.orden));
      ref.read(listasVersionProvider.notifier).state++;
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.detalle)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = orden.resumen;
    final texto = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final blanco = Colors.white.withValues(alpha: 0.88);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Aparecer(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: BoxDecoration(
              gradient: Marca.degradadoProfundo,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Marca.azulProfundo.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    resumen.estadoTexto,
                    style: texto.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  resumen.rutaTexto,
                  style: texto.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                _Dato(
                  icono: Icons.payments_outlined,
                  texto: resumen.cobraEnDestino
                      ? 'Cobro en destino'
                      : 'Cobro en origen',
                  color: blanco,
                ),
                if (resumen.embarque != null)
                  _Dato(
                    icono: Icons.local_shipping_outlined,
                    texto: 'Embarque ${resumen.embarque}',
                    color: blanco,
                  ),
                IndicadoresOrden(orden: resumen),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Ítems',
          style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (orden.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Sin ítems.'),
          ),
        for (final (i, item) in orden.items.indexed)
          RegistroTile(
            posicion: i + 1,
            icono: Icons.inventory_2_outlined,
            titulo: Text(item.titulo),
            detalle: Text(
              '${item.descripcion}\n${dinero(item.peso)} lb · vol ${dinero(item.pesoVolumetrico)} lb',
            ),
            trailing: Text(
              '\$${dinero(item.importe)}',
              style: texto.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Text(
                'Total',
                style: texto.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '\$${dinero(orden.total)}',
                style: texto.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (resumen.iniciada) ...[
          FilledButton(
            onPressed: () async {
              await context.push('/ordenes/${resumen.orden}/editar');
              ref.invalidate(ordenDetalleProvider(resumen.orden));
            },
            child: const Text('Editar'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () => _confirmar(
              context,
              'Completar orden',
              'La orden quedará completada y ya no se podrá editar.',
              () => _accion(
                context,
                ref,
                () => ref.read(ordenesApiProvider).completar(resumen.orden),
              ),
            ),
            child: const Text('Completar'),
          ),
        ],
        if (resumen.cancelable) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _confirmar(
              context,
              'Cancelar orden',
              'La orden pasará a cancelada.',
              () => _accion(
                context,
                ref,
                () => ref.read(ordenesApiProvider).cancelar(resumen.orden),
              ),
            ),
            child: const Text('Cancelar orden'),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/ordenes/${resumen.orden}/pdf?formato=${FormatoPdf.guia.name}',
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Guía'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  '/ordenes/${resumen.orden}/pdf?formato=${FormatoPdf.etiqueta.name}',
                ),
                icon: const Icon(Icons.label_outline),
                label: const Text('Etiqueta'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmar(
    BuildContext context,
    String titulo,
    String mensaje,
    VoidCallback accion,
  ) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );
    if (si == true) {
      accion();
    }
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto, required this.color});

  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icono, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            texto,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

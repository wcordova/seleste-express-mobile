import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/error_view.dart';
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
      appBar: AppBar(title: Text('Orden $id')),
      body: detalle.when(
        loading: () => const Center(child: CircularProgressIndicator()),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(resumen.estadoTexto, style: texto.titleMedium),
                IndicadoresOrden(orden: resumen),
                const SizedBox(height: 8),
                Text(resumen.rutaTexto, style: texto.titleLarge),
                const SizedBox(height: 8),
                Text(
                  resumen.cobraEnDestino
                      ? 'Cobro en destino'
                      : 'Cobro en origen',
                ),
                if (resumen.embarque != null)
                  Text('Embarque ${resumen.embarque}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Ítems', style: texto.titleMedium),
        const SizedBox(height: 8),
        if (orden.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Sin ítems.'),
          ),
        for (final item in orden.items)
          RegistroTile(
            titulo: Text(item.titulo),
            detalle: Text(
              '${item.descripcion}\n${dinero(item.peso)} lb · vol ${dinero(item.pesoVolumetrico)} lb',
            ),
            trailing: Text('\$${dinero(item.importe)}'),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total \$${dinero(orden.total)}',
                style: texto.titleLarge,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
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

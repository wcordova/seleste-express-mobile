import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../data/clientes_api.dart';
import '../domain/cliente.dart';

class ClienteFichaScreen extends ConsumerWidget {
  const ClienteFichaScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ficha = ref.watch(_fichaProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cliente'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: () async {
              final editado = await context.push<Cliente>(
                '/clientes/$id/editar',
              );
              if (editado != null) {
                ref.invalidate(_fichaProvider(id));
              }
            },
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: ficha.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(_fichaProvider(id)),
        ),
        data: (cliente) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              cliente.nombreCompleto,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Fila('País', cliente.paisNombre ?? cliente.pais),
                    _Fila(
                      'Ciudad',
                      cliente.ciudadNombre ?? 'Ciudad ${cliente.ciudad}',
                    ),
                    _Fila('Dirección', cliente.direccion),
                    _Fila('Teléfono', cliente.telefono ?? '—'),
                    _Fila('Correo', cliente.correo ?? '—'),
                    _Fila('NIT', cliente.nit ?? '—'),
                    _Fila('CUI', cliente.cui ?? '—'),
                    _Fila('Código postal', cliente.codigoPostal ?? '—'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _fichaProvider = FutureProvider.family<Cliente, int>((ref, id) {
  return ref.watch(clientesApiProvider).ficha(id);
});

class _Fila extends StatelessWidget {
  const _Fila(this.titulo, this.valor);

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            textAlign: TextAlign.left,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/efectos.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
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
        flexibleSpace: const FondoBarra(),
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
        loading: () => const EsqueletoDetalle(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(_fichaProvider(id)),
        ),
        data: (cliente) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Aparecer(child: _Cabecera(cliente: cliente)),
            const SizedBox(height: 16),
            Aparecer(
              posicion: 1,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Fila(
                        Icons.location_city_outlined,
                        'Ciudad',
                        cliente.ciudadNombre ?? 'Ciudad ${cliente.ciudad}',
                      ),
                      _Fila(
                        Icons.home_outlined,
                        'Dirección',
                        cliente.direccion,
                      ),
                      _Fila(
                        Icons.phone_outlined,
                        'Teléfono',
                        cliente.telefono ?? '—',
                      ),
                      _Fila(
                        Icons.mail_outline_rounded,
                        'Correo',
                        cliente.correo ?? '—',
                      ),
                      _Fila(Icons.badge_outlined, 'NIT', cliente.nit ?? '—'),
                      _Fila(
                        Icons.fingerprint_rounded,
                        'CUI',
                        cliente.cui ?? '—',
                      ),
                      _Fila(
                        Icons.markunread_mailbox_outlined,
                        'Código postal',
                        cliente.codigoPostal ?? '—',
                      ),
                    ],
                  ),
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

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.cliente});

  final Cliente cliente;

  String get _iniciales {
    final partes = cliente.nombreCompleto
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2);
    final letras = partes.map((p) => p[0].toUpperCase()).join();
    return letras.isEmpty ? '?' : letras;
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: Marca.degradadoProfundo,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Marca.azul.withValues(alpha: 0.3),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            _iniciales,
            style: texto.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cliente.nombreCompleto,
                style: texto.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  cliente.paisNombre ?? cliente.pais,
                  style: texto.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.icono, this.titulo, this.valor);

  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  textAlign: TextAlign.left,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

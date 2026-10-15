import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/json.dart';
import '../../../core/mensajes.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/registro_tile.dart';
import '../../clientes/domain/cliente.dart';
import '../../embarques/data/embarques_api.dart';
import '../../embarques/domain/embarque.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';
import 'wizard_controller.dart';

class OrdenWizardScreen extends ConsumerWidget {
  const OrdenWizardScreen({super.key, this.ordenId});

  final int? ordenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clave = ordenId ?? 0;
    final wizard = ref.watch(wizardProvider(clave));
    return wizard.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Orden')),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(wizardProvider(clave)),
        ),
      ),
      data: (data) => _Asistente(clave: clave, data: data),
    );
  }
}

class _Asistente extends ConsumerWidget {
  const _Asistente({required this.clave, required this.data});

  final int clave;
  final WizardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controlador = ref.read(wizardProvider(clave).notifier);
    const pasos = ['Clientes', 'Ítems', 'Resumen'];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          data.ordenId == null ? 'Nueva orden' : 'Orden ${data.ordenId}',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                for (var i = 0; i < pasos.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == data.paso
                                  ? Theme.of(context).colorScheme.primary
                                  : i < data.paso
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i <= data.paso
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.outline,
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: i == data.paso
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.onPrimary
                                        : Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pasos[i],
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: i == data.paso
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                  fontWeight: i == data.paso
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (data.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: MensajeError(texto: data.error!),
            ),
          Expanded(
            child: switch (data.paso) {
              0 => _PasoClientes(clave: clave, data: data),
              1 => _PasoItems(clave: clave, data: data),
              _ => _PasoResumen(clave: clave, data: data),
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (data.paso > 0)
                  OutlinedButton(
                    onPressed: data.guardando
                        ? null
                        : () => controlador.irA(data.paso - 1),
                    child: const Text('Atrás'),
                  ),
                const Spacer(),
                if (data.paso == 0)
                  FilledButton(
                    onPressed: data.guardando
                        ? null
                        : controlador.guardarEncabezado,
                    child: Text(
                      data.guardando ? 'Guardando…' : 'Guardar y seguir',
                    ),
                  ),
                if (data.paso == 1)
                  FilledButton(
                    onPressed: () => controlador.irA(2),
                    child: const Text('Ver resumen'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasoClientes extends ConsumerStatefulWidget {
  const _PasoClientes({required this.clave, required this.data});

  final int clave;
  final WizardData data;

  @override
  ConsumerState<_PasoClientes> createState() => _PasoClientesState();
}

class _PasoClientesState extends ConsumerState<_PasoClientes> {
  List<Embarque> _embarques = const [];
  var _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final lista = await ref.read(embarquesApiProvider).abiertos();
      if (mounted) {
        setState(() => _embarques = lista);
      }
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _buscar(
    String pais,
    void Function(Cliente cliente) alElegir,
  ) async {
    final cliente = await context.push<Cliente>('/clientes/elegir?pais=$pais');
    if (cliente != null) {
      alElegir(cliente);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controlador = ref.read(wizardProvider(widget.clave).notifier);
    final embarqueActual =
        _embarques.any((item) => item.embarque == widget.data.embarqueId)
        ? widget.data.embarqueId
        : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Lado(
          titulo: 'Origen · Guatemala',
          cliente: widget.data.origen,
          onPressed: () => _buscar('GT', controlador.elegirOrigen),
        ),
        const SizedBox(height: 12),
        _Lado(
          titulo: 'Destino · Estados Unidos',
          cliente: widget.data.destino,
          onPressed: () => _buscar('US', controlador.elegirDestino),
        ),
        const SizedBox(height: 16),
        if (_cargando)
          const LinearProgressIndicator()
        else
          DropdownButtonFormField<int?>(
            key: ValueKey('emb-$embarqueActual-${_embarques.length}'),
            initialValue: embarqueActual,
            decoration: const InputDecoration(labelText: 'Embarque abierto'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Sin embarque'),
              ),
              for (final embarque in _embarques)
                DropdownMenuItem(
                  value: embarque.embarque,
                  child: Text(
                    embarque.descripcion.isEmpty
                        ? 'Embarque ${embarque.embarque}'
                        : embarque.descripcion,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: controlador.elegirEmbarque,
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Cobrar en destino'),
          value: widget.data.cobroDestino,
          onChanged: controlador.cobrarEnDestino,
        ),
        Text(
          'Al continuar, la orden queda guardada como iniciada.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Lado extends StatelessWidget {
  const _Lado({
    required this.titulo,
    required this.cliente,
    required this.onPressed,
  });

  final String titulo;
  final Cliente? cliente;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(titulo),
        subtitle: Text(
          cliente == null
              ? 'Buscar o crear'
              : '${cliente!.nombreCompleto}\n${cliente!.direccion}',
        ),
        isThreeLine: cliente != null,
        trailing: const Icon(Icons.search),
        onTap: onPressed,
      ),
    );
  }
}

class _PasoItems extends ConsumerWidget {
  const _PasoItems({required this.clave, required this.data});

  final int clave;
  final WizardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controlador = ref.read(wizardProvider(clave).notifier);
    final ordenId = data.ordenId;
    final ciudad = data.destino?.ciudad ?? 0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton.icon(
          onPressed: ordenId == null
              ? null
              : () async {
                  await context.push<ItemOrden>(
                    '/ordenes/$ordenId/items/nuevo?ciudad=$ciudad',
                  );
                  await controlador.recargarItems();
                },
          icon: const Icon(Icons.add),
          label: const Text('Agregar ítem'),
        ),
        if (data.items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'Todavía no hay ítems. Puedes agregarlos ahora o dejar la orden iniciada.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final item in data.items)
          RegistroTile(
            titulo: Text(item.titulo),
            detalle: Text(
              '${item.descripcion}\nVolumétrico ${dinero(item.pesoVolumetrico)} lb',
            ),
            trailing: Text('\$${dinero(item.importe)}'),
            onTap: ordenId == null
                ? null
                : () async {
                    await context.push<ItemOrden>(
                      '/ordenes/$ordenId/items/${item.detalle}?ciudad=$ciudad',
                    );
                    await controlador.recargarItems();
                  },
          ),
      ],
    );
  }
}

class _PasoResumen extends ConsumerWidget {
  const _PasoResumen({required this.clave, required this.data});

  final int clave;
  final WizardData data;

  double get _total =>
      data.items.fold<double>(0, (suma, item) => suma + item.importe);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordenId = data.ordenId;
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
                Text(
                  data.origen?.nombreCompleto ?? 'Sin origen',
                  style: texto.titleMedium,
                ),
                const Icon(Icons.arrow_downward, size: 18),
                Text(
                  data.destino?.nombreCompleto ?? 'Sin destino',
                  style: texto.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  data.cobroDestino ? 'Cobro en destino' : 'Cobro en origen',
                ),
                Text(
                  data.embarqueId == null
                      ? 'Sin embarque'
                      : 'Embarque ${data.embarqueId}',
                ),
                const SizedBox(height: 12),
                Text(
                  '${data.items.length} ítems · total \$${dinero(_total)}',
                  style: texto.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'El total usa el mayor entre peso real y peso volumétrico, por la tarifa ya guardada en dólares.',
                  style: texto.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: ordenId == null
              ? null
              : () async {
                  try {
                    await ref.read(ordenesApiProvider).completar(ordenId);
                    if (context.mounted) {
                      context.go('/ordenes/$ordenId');
                    }
                  } catch (error) {
                    ref.read(wizardProvider(clave).notifier).irA(2);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(mensajeError(error))),
                      );
                    }
                  }
                },
          child: const Text('Completar'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: ordenId == null
              ? null
              : () => context.go('/ordenes/$ordenId'),
          child: const Text('Guardar como iniciada'),
        ),
      ],
    );
  }
}

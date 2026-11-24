import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/json.dart';
import '../../../core/mensajes.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../../../core/widgets/registro_tile.dart';
import '../../catalogos/domain/catalogo.dart';
import '../../catalogos/presentation/catalogos_controller.dart';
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
      loading: () => Scaffold(
        appBar: AppBar(
          flexibleSpace: const FondoBarra(),
          title: Text(ordenId == null ? 'Nueva orden' : 'Orden $ordenId'),
        ),
        body: const EsqueletoDetalle(),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          flexibleSpace: const FondoBarra(),
          title: const Text('Orden'),
        ),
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
        flexibleSpace: const FondoBarra(),
        title: Text(
          data.ordenId == null ? 'Nueva orden' : 'Orden ${data.ordenId}',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: _Pasos(pasos: pasos, actual: data.paso),
          ),
          if (data.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: MensajeError(texto: data.error!),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animacion) => FadeTransition(
                opacity: animacion,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animacion),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(data.paso),
                child: switch (data.paso) {
                  0 => _PasoClientes(clave: clave, data: data),
                  1 => _PasoItems(clave: clave, data: data),
                  _ => _PasoResumen(clave: clave, data: data),
                },
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Marca.azulProfundo.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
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

class _Pasos extends StatelessWidget {
  const _Pasos({required this.pasos, required this.actual});

  final List<String> pasos;
  final int actual;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    const duracion = Duration(milliseconds: 280);

    Widget circulo(int i) {
      final hecho = i < actual;
      final activo = i == actual;
      return AnimatedContainer(
        duration: duracion,
        curve: Curves.easeOutCubic,
        width: activo ? 34 : 30,
        height: activo ? 34 : 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: activo || hecho ? Marca.degradadoProfundo : null,
          color: activo || hecho ? null : Colors.white,
          shape: BoxShape.circle,
          border: activo || hecho
              ? null
              : Border.all(color: scheme.outline, width: 1.5),
          boxShadow: activo
              ? [
                  BoxShadow(
                    color: Marca.azul.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: hecho
            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
            : Text(
                '${i + 1}',
                style: texto.labelLarge?.copyWith(
                  color: activo ? Colors.white : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
      );
    }

    Widget linea(int i) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Stack(
            children: [
              Container(height: 3, color: scheme.outlineVariant),
              AnimatedFractionallySizedBox(
                duration: duracion,
                curve: Curves.easeOutCubic,
                widthFactor: i < actual ? 1 : 0,
                child: Container(height: 3, color: Marca.azul),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      children: [
        SizedBox(
          height: 34,
          child: Row(
            children: [
              for (var i = 0; i < pasos.length; i++) ...[
                if (i > 0) linea(i - 1),
                circulo(i),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < pasos.length; i++)
              Text(
                pasos[i],
                style: texto.labelMedium?.copyWith(
                  color: i == actual ? Marca.azul : scheme.onSurfaceVariant,
                  fontWeight: i == actual ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
          ],
        ),
      ],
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
    final data = widget.data;
    final catalogo = ref.watch(catalogosProvider).valueOrNull;
    final embarqueActual =
        _embarques.any((item) => item.embarque == data.embarqueId)
        ? data.embarqueId
        : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Ruta',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'GT', label: Text('GT → US')),
            ButtonSegment(value: 'US', label: Text('US → GT')),
          ],
          selected: {data.paisOrigen},
          onSelectionChanged: (valor) {
            if (valor.first != data.paisOrigen) {
              controlador.invertirRuta();
            }
          },
        ),
        const SizedBox(height: 16),
        _Lado(
          icono: Icons.trip_origin_rounded,
          titulo: 'Origen · ${nombrePais(data.paisOrigen)}',
          cliente: data.origen,
          onPressed: () => _buscar(data.paisOrigen, controlador.elegirOrigen),
        ),
        const SizedBox(height: 8),
        _CiudadEnvio(
          pais: data.paisOrigen,
          valor: data.ciudadOrigen,
          ciudades: catalogo?.ciudadesDe(data.paisOrigen) ?? const [],
          onChanged: controlador.elegirCiudadOrigen,
        ),
        const SizedBox(height: 12),
        _Lado(
          icono: Icons.place_outlined,
          titulo: 'Destino · ${nombrePais(data.paisDestino)}',
          cliente: data.destino,
          onPressed: () =>
              _buscar(data.paisDestino, controlador.elegirDestino),
        ),
        const SizedBox(height: 8),
        _CiudadEnvio(
          pais: data.paisDestino,
          valor: data.ciudadDestino,
          ciudades: catalogo?.ciudadesDe(data.paisDestino) ?? const [],
          onChanged: controlador.elegirCiudadDestino,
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
          value: data.cobroDestino,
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

class _CiudadEnvio extends StatelessWidget {
  const _CiudadEnvio({
    required this.pais,
    required this.valor,
    required this.ciudades,
    required this.onChanged,
  });

  final String pais;
  final int? valor;
  final List<Ciudad> ciudades;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final etiqueta = pais == 'GT'
        ? 'Departamento del envío'
        : 'Ciudad del envío';
    final elegido = ciudades.any((c) => c.ciudad == valor) ? valor : null;
    return DropdownButtonFormField<int>(
      key: ValueKey('ciudad-$pais-$elegido-${ciudades.length}'),
      initialValue: elegido,
      decoration: InputDecoration(
        labelText: etiqueta,
        helperText: 'Solo aplica a este envío, no al cliente.',
      ),
      items: [
        for (final ciudad in ciudades)
          DropdownMenuItem(
            value: ciudad.ciudad,
            child: Text(ciudad.nombre),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _Lado extends StatelessWidget {
  const _Lado({
    required this.icono,
    required this.titulo,
    required this.cliente,
    required this.onPressed,
  });

  final IconData icono;
  final String titulo;
  final Cliente? cliente;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return RegistroTile(
      icono: icono,
      titulo: Text(titulo),
      detalle: Text(
        cliente == null
            ? 'Buscar o crear'
            : '${cliente!.nombreCompleto}\n${cliente!.direccion}',
      ),
      trailing: Icon(
        cliente == null ? Icons.search_rounded : Icons.edit_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      onTap: onPressed,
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
    final pais = data.paisDestino;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton.icon(
          onPressed: ordenId == null
              ? null
              : () async {
                  await context.push<ItemOrden>(
                    '/ordenes/$ordenId/items/nuevo?pais=$pais',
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
        const SizedBox(height: 12),
        for (final (i, item) in data.items.indexed)
          RegistroTile(
            posicion: i,
            icono: Icons.inventory_2_outlined,
            titulo: Text(item.titulo),
            detalle: Text(
              '${item.descripcion}\nVolumétrico ${dinero(item.pesoVolumetrico)} lb',
            ),
            trailing: Text('\$${dinero(item.importe)}'),
            onTap: ordenId == null
                ? null
                : () async {
                    await context.push<ItemOrden>(
                      '/ordenes/$ordenId/items/${item.detalle}?pais=$pais',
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
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${data.items.length} ítems',
                        style: texto.titleSmall?.copyWith(
                          color: Marca.azulProfundo,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '\$${dinero(_total)}',
                        style: texto.headlineSmall?.copyWith(
                          color: Marca.azulProfundo,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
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

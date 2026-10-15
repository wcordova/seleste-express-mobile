import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/registro_tile.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';
import 'indicadores_orden.dart';

final filtroOrdenesProvider = StateProvider<int?>((ref) => 0);

/// Solo aplica a completadas. true consolidadas, false las que van solas.
final filtroConsolidadoProvider = StateProvider<bool?>((ref) => null);

/// Solo aplica a completadas. 0 sin enviar, 1 enviada, 2 recibida, 3 finalizada.
final filtroTrackingProvider = StateProvider<int?>((ref) => null);

class OrdenesScreen extends ConsumerStatefulWidget {
  const OrdenesScreen({super.key});

  @override
  ConsumerState<OrdenesScreen> createState() => _OrdenesScreenState();
}

class _OrdenesScreenState extends ConsumerState<OrdenesScreen> {
  final _busqueda = TextEditingController();
  Timer? _espera;
  var _page = 1;
  var _cargando = true;
  var _hayMas = false;
  Object? _error;
  final _items = <OrdenResumen>[];

  @override
  void initState() {
    super.initState();
    _cargar(reset: true);
  }

  @override
  void dispose() {
    _espera?.cancel();
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _cargar({required bool reset}) async {
    final estado = ref.read(filtroOrdenesProvider);
    final completadas = estado == 1;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final pagina = await ref
          .read(ordenesApiProvider)
          .listar(
            estado: estado,
            tracking: completadas ? ref.read(filtroTrackingProvider) : null,
            consolidado: completadas
                ? ref.read(filtroConsolidadoProvider)
                : null,
            q: _busqueda.text.trim(),
            page: reset ? 1 : _page,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        if (reset) {
          _items
            ..clear()
            ..addAll(pagina.data);
          _page = 1;
        } else {
          _items.addAll(pagina.data);
        }
        _hayMas = pagina.hayMas;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtro = ref.watch(filtroOrdenesProvider);
    ref.listen<int?>(filtroOrdenesProvider, (anterior, siguiente) {
      if (anterior != siguiente) {
        _cargar(reset: true);
      }
    });
    final consolidado = ref.watch(filtroConsolidadoProvider);
    final tracking = ref.watch(filtroTrackingProvider);
    ref.listen<bool?>(filtroConsolidadoProvider, (anterior, siguiente) {
      if (anterior != siguiente) {
        _cargar(reset: true);
      }
    });
    ref.listen<int?>(filtroTrackingProvider, (anterior, siguiente) {
      if (anterior != siguiente) {
        _cargar(reset: true);
      }
    });
    ref.listen<int>(listasVersionProvider, (anterior, siguiente) {
      if (anterior != siguiente) {
        _cargar(reset: true);
      }
    });

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _busqueda,
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) {
                _espera?.cancel();
                _espera = Timer(
                  const Duration(milliseconds: 350),
                  () => _cargar(reset: true),
                );
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                _chip('Iniciadas', 0, filtro),
                _chip('Completadas', 1, filtro),
                _chip('Canceladas', 3, filtro),
                _chip('Todas', null, filtro),
              ],
            ),
          ),
          if (filtro == 1) ...[
            _filaFiltros<bool?>(
              opciones: const {
                null: 'Todas',
                true: 'Consolidadas',
                false: 'Van solas',
              },
              seleccionado: consolidado,
              alElegir: (valor) =>
                  ref.read(filtroConsolidadoProvider.notifier).state = valor,
            ),
            _filaFiltros<int?>(
              opciones: const {
                null: 'Todo envío',
                0: 'Sin enviar',
                1: 'Enviadas',
                2: 'Recibidas',
                3: 'Finalizadas',
              },
              seleccionado: tracking,
              alElegir: (valor) =>
                  ref.read(filtroTrackingProvider.notifier).state = valor,
            ),
          ],
          Expanded(child: _lista()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/ordenes/nueva');
          if (mounted) {
            _cargar(reset: true);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Orden'),
      ),
    );
  }

  Color? _fondoEstado(int estado) {
    return switch (estado) {
      0 => const Color(0xFFFFF4D6),
      1 => const Color(0xFFE5F6EA),
      3 => const Color(0xFFFDECEC),
      _ => null,
    };
  }

  Color _tintaEstado(int estado) {
    final scheme = Theme.of(context).colorScheme;
    return switch (estado) {
      0 => const Color(0xFF8A6200),
      1 => const Color(0xFF1F7A3A),
      3 => const Color(0xFFB42318),
      _ => scheme.onSurfaceVariant,
    };
  }

  Widget _chip(String texto, int? valor, int? seleccionado) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: seleccionado == valor,
        onSelected: (_) =>
            ref.read(filtroOrdenesProvider.notifier).state = valor,
      ),
    );
  }

  Widget _filaFiltros<T>({
    required Map<T, String> opciones,
    required T seleccionado,
    required ValueChanged<T> alElegir,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (final opcion in opciones.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(opcion.value),
                selected: seleccionado == opcion.key,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => alElegir(opcion.key),
              ),
            ),
        ],
      ),
    );
  }

  Widget _lista() {
    if (_cargando && _items.isEmpty) {
      return const EsqueletoLista();
    }
    if (_error != null && _items.isEmpty) {
      return ErrorView(error: _error!, onRetry: () => _cargar(reset: true));
    }
    if (_items.isEmpty) {
      return const EmptyView(texto: 'No hay órdenes en este filtro.');
    }
    return RefreshIndicator(
      onRefresh: () => _cargar(reset: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: _items.length + (_hayMas ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            return TextButton(
              onPressed: () {
                _page += 1;
                _cargar(reset: false);
              },
              child: const Text('Cargar más'),
            );
          }
          final orden = _items[index];
          final tinta = _tintaEstado(orden.estado);
          return RegistroTile(
            posicion: index,
            color: _fondoEstado(orden.estado),
            icono: Icons.inventory_2_outlined,
            titulo: Text(
              'Orden ${orden.orden}${orden.anio == null ? '' : ' · ${orden.anio}'}',
            ),
            detalle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(orden.rutaTexto),
                IndicadoresOrden(orden: orden),
              ],
            ),
            trailing: Text(
              orden.estadoTexto,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tinta,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () => context.push('/ordenes/${orden.orden}'),
          );
        },
      ),
    );
  }
}

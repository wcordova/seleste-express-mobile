import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../../catalogos/data/catalogos_api.dart';
import '../../catalogos/domain/catalogo.dart';
import '../../catalogos/presentation/catalogos_controller.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';
import '../domain/peso.dart';

class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({
    super.key,
    required this.ordenId,
    required this.ciudadDestino,
    required this.paisDestino,
    this.itemId,
  });

  final int ordenId;
  final int ciudadDestino;
  /// País de destino de la orden (`GT` o `US`); filtra tipos con tarifa.
  final String paisDestino;
  final int? itemId;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _tarifa = TextEditingController();
  final _valor = TextEditingController();
  final _peso = TextEditingController();
  final _largo = TextEditingController();
  final _ancho = TextEditingController();
  final _alto = TextEditingController();
  final _descripcion = TextEditingController();
  int? _tipo;
  int? _producto;
  var _monedaTarifa = 0;
  var _monedaValor = 0;
  var _cargando = false;
  var _listo = false;
  String? _error;
  String? _avisoTarifa;
  List<Producto> _productos = const [];

  @override
  void initState() {
    super.initState();
    if (widget.itemId != null) {
      _cargarItem();
    } else {
      _listo = true;
    }
  }

  Future<void> _cargarItem() async {
    try {
      final detalle = await ref.read(ordenesApiProvider).ficha(widget.ordenId);
      ItemOrden? item;
      for (final row in detalle.items) {
        if (row.detalle == widget.itemId) {
          item = row;
        }
      }
      if (!mounted) {
        return;
      }
      if (item == null) {
        setState(() {
          _error = 'El ítem no existe.';
          _listo = true;
        });
        return;
      }
      _tarifa.text = dinero(item.tarifa);
      _valor.text = dinero(item.valorDeclarado);
      _peso.text = dinero(item.peso);
      _largo.text = dinero(item.largo);
      _ancho.text = dinero(item.ancho);
      _alto.text = dinero(item.alto);
      _descripcion.text = item.descripcion;
      _monedaTarifa = item.monedaTarifa;
      _monedaValor = item.moneda;
      final tipo = item.tipoProducto;
      final productoId = item.producto;
      final productos = await ref
          .read(catalogosProvider.notifier)
          .productosDe(tipo);
      if (!mounted) {
        return;
      }
      setState(() {
        _tipo = tipo;
        _producto = productoId;
        _productos = productos;
        _listo = true;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is ApiException
              ? error.detalle
              : 'No se pudo cargar el ítem.';
          _listo = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _tarifa.dispose();
    _valor.dispose();
    _peso.dispose();
    _largo.dispose();
    _ancho.dispose();
    _alto.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  double get _volumetrico {
    return pesoVolumetrico(
      largo: leerDecimal(_largo.text) ?? 0,
      ancho: leerDecimal(_ancho.text) ?? 0,
      alto: leerDecimal(_alto.text) ?? 0,
    );
  }

  Future<void> _alCambiarTipo(int? tipo) async {
    setState(() {
      _tipo = tipo;
      _producto = null;
      _productos = const [];
    });
    if (tipo == null) {
      return;
    }
    final lista = await ref.read(catalogosProvider.notifier).productosDe(tipo);
    if (mounted) {
      setState(() => _productos = lista);
    }
  }

  Future<void> _alCambiarProducto(int? producto) async {
    setState(() => _producto = producto);
    if (producto == null || widget.ciudadDestino <= 0) {
      return;
    }
    try {
      final tarifa = await ref
          .read(catalogosApiProvider)
          .tarifa(producto: producto, ciudad: widget.ciudadDestino);
      if (mounted) {
        setState(() {
          _tarifa.text = dinero(tarifa.monto);
          _avisoTarifa = null;
        });
      }
    } on ApiException catch (error) {
      if (mounted && error.status == 404) {
        setState(
          () => _avisoTarifa = widget.paisDestino == 'GT'
              ? 'No hay tarifa nacional para Guatemala. Escríbela.'
              : 'No hay tarifa para esta ciudad. Escríbela.',
        );
      }
    }
  }

  Future<void> _guardar() async {
    final tarifa = leerDecimal(_tarifa.text);
    final valor = leerDecimal(_valor.text);
    final peso = leerDecimal(_peso.text);
    final largo = leerDecimal(_largo.text);
    final ancho = leerDecimal(_ancho.text);
    final alto = leerDecimal(_alto.text);
    if (_tipo == null ||
        _producto == null ||
        tarifa == null ||
        valor == null ||
        peso == null ||
        largo == null ||
        ancho == null ||
        alto == null) {
      setState(
        () =>
            _error = 'Completa tipo, producto, tarifa, valor, peso y medidas.',
      );
      return;
    }
    if (_descripcion.text.trim().isEmpty) {
      setState(() => _error = 'La descripción es obligatoria.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final item = await ref
          .read(ordenesApiProvider)
          .guardarItem(
            ordenId: widget.ordenId,
            itemId: widget.itemId,
            body: {
              'tipo_producto': _tipo,
              'producto': _producto,
              'moneda_tarifa': _monedaTarifa,
              'tarifa': tarifa,
              'moneda': _monedaValor,
              'valor_declarado': valor,
              'peso': peso,
              'largo': largo,
              'ancho': ancho,
              'alto': alto,
              'unidad_medida': 'in',
              'descripcion': _descripcion.text.trim(),
              'envios_domesticos': 0,
            },
          );
      if (mounted) {
        context.pop(item);
      }
    } on ApiException catch (error) {
      setState(() => _error = error.detalle);
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _eliminar() async {
    final id = widget.itemId;
    if (id == null) {
      return;
    }
    setState(() => _cargando = true);
    try {
      await ref
          .read(ordenesApiProvider)
          .eliminarItem(ordenId: widget.ordenId, itemId: id);
      if (mounted) {
        context.pop();
      }
    } on ApiException catch (error) {
      setState(() => _error = error.detalle);
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipos =
        ref.watch(catalogosProvider).valueOrNull?.tiposDe(widget.paisDestino) ??
        const <TipoProducto>[];
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const FondoBarra(),
        title: Text(widget.itemId == null ? 'Nuevo ítem' : 'Editar ítem'),
      ),
      body: !_listo
          ? const EsqueletoDetalle()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  key: ValueKey('tipo-$_tipo'),
                  initialValue: tipos.any((tipo) => tipo.tipoProducto == _tipo)
                      ? _tipo
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de producto',
                  ),
                  items: [
                    for (final tipo in tipos)
                      DropdownMenuItem(
                        value: tipo.tipoProducto,
                        child: Text(tipo.nombre),
                      ),
                  ],
                  onChanged: _alCambiarTipo,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey('prod-$_tipo-$_producto'),
                  initialValue:
                      _productos.any(
                        (producto) => producto.producto == _producto,
                      )
                      ? _producto
                      : null,
                  decoration: const InputDecoration(labelText: 'Producto'),
                  items: [
                    for (final producto in _productos)
                      DropdownMenuItem(
                        value: producto.producto,
                        child: Text(producto.nombre),
                      ),
                  ],
                  onChanged: _alCambiarProducto,
                ),
                const SizedBox(height: 12),
                _Moneda(
                  titulo: 'Tarifa',
                  controller: _tarifa,
                  moneda: _monedaTarifa,
                  onMoneda: (valor) => setState(() => _monedaTarifa = valor),
                ),
                if (_avisoTarifa != null) Text(_avisoTarifa!),
                const SizedBox(height: 12),
                _Moneda(
                  titulo: 'Valor declarado',
                  controller: _valor,
                  moneda: _monedaValor,
                  onMoneda: (valor) => setState(() => _monedaValor = valor),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _peso,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Peso (lb)',
                    suffixText: 'lb',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _medida(_largo, 'Largo (in)')),
                    const SizedBox(width: 8),
                    Expanded(child: _medida(_ancho, 'Ancho (in)')),
                    const SizedBox(width: 8),
                    Expanded(child: _medida(_alto, 'Alto (in)')),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Peso volumétrico: ${dinero(_volumetrico)} lb',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descripcion,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  MensajeError(texto: _error!),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _cargando ? null : _guardar,
                  child: Text(_cargando ? 'Guardando…' : 'Guardar ítem'),
                ),
                if (widget.itemId != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _cargando ? null : _eliminar,
                    child: const Text('Eliminar ítem'),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _medida(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    );
  }
}

class _Moneda extends StatelessWidget {
  const _Moneda({
    required this.titulo,
    required this.controller,
    required this.moneda,
    required this.onMoneda,
  });

  final String titulo;
  final TextEditingController controller;
  final int moneda;
  final ValueChanged<int> onMoneda;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: titulo),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SegmentedButton<int>(
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            segments: const [
              ButtonSegment(value: 0, label: Text('USD')),
              ButtonSegment(value: 1, label: Text('GTQ')),
            ],
            selected: {moneda == 1 ? 1 : 0},
            onSelectionChanged: (valor) => onMoneda(valor.first),
          ),
        ),
      ],
    );
  }
}

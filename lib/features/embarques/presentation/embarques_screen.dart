import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/registro_tile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/embarques_api.dart';
import '../domain/embarque.dart';

class EmbarquesScreen extends ConsumerStatefulWidget {
  const EmbarquesScreen({super.key});

  @override
  ConsumerState<EmbarquesScreen> createState() => _EmbarquesScreenState();
}

class _EmbarquesScreenState extends ConsumerState<EmbarquesScreen> {
  int? _estado = 0;
  var _page = 1;
  var _cargando = true;
  var _hayMas = false;
  Object? _error;
  final _items = <Embarque>[];

  @override
  void initState() {
    super.initState();
    _cargar(reset: true);
  }

  Future<void> _cargar({required bool reset}) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final pagina = await ref
          .read(embarquesApiProvider)
          .listar(estado: _estado, page: reset ? 1 : _page);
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

  Future<void> _dialogo({Embarque? actual}) async {
    final descripcion = await showDialog<String>(
      context: context,
      builder: (context) => _DescripcionDialog(
        titulo: actual == null ? 'Nuevo embarque' : 'Editar embarque',
        inicial: actual?.descripcion ?? '',
      ),
    );
    if (descripcion == null || !mounted) {
      return;
    }
    final texto = descripcion.trim();
    try {
      final api = ref.read(embarquesApiProvider);
      if (actual == null) {
        await api.crear(texto);
      } else {
        await api.actualizar(actual.embarque, texto);
      }
      await _cargar(reset: true);
    } on ApiException catch (error) {
      if (mounted) {
        _aviso(error.detalle);
      }
    }
  }

  Future<void> _cerrar(Embarque embarque) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar embarque'),
        content: const Text(
          'Un embarque cerrado ya no se puede asignar a órdenes nuevas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
    if (si != true) {
      return;
    }
    try {
      await ref.read(embarquesApiProvider).cerrar(embarque.embarque);
      await _cargar(reset: true);
    } on ApiException catch (error) {
      if (mounted) {
        _aviso(error.detalle);
      }
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(sesionProvider).valueOrNull?.esAdmin == true;
    final estado = admin ? _estado : 0;

    return Scaffold(
      body: Column(
        children: [
          if (admin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Abiertos'),
                    selected: estado == 0,
                    onSelected: (_) => _filtrar(0),
                  ),
                  ChoiceChip(
                    label: const Text('Cerrados'),
                    selected: estado == 1,
                    onSelected: (_) => _filtrar(1),
                  ),
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: estado == null,
                    onSelected: (_) => _filtrar(null),
                  ),
                ],
              ),
            ),
          Expanded(child: _lista(admin)),
        ],
      ),
      floatingActionButton: admin
          ? FloatingActionButton.extended(
              onPressed: () => _dialogo(),
              icon: const Icon(Icons.add),
              label: const Text('Embarque'),
            )
          : null,
    );
  }

  void _filtrar(int? estado) {
    setState(() => _estado = estado);
    _cargar(reset: true);
  }

  Widget _lista(bool admin) {
    if (_cargando && _items.isEmpty) {
      return const EsqueletoLista();
    }
    if (_error != null && _items.isEmpty) {
      return ErrorView(error: _error!, onRetry: () => _cargar(reset: true));
    }
    if (_items.isEmpty) {
      return const EmptyView(texto: 'No hay embarques en este filtro.');
    }
    return RefreshIndicator(
      onRefresh: () => _cargar(reset: true),
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(16, 8, 16, admin ? 88 : 24),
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
          final embarque = _items[index];
          return RegistroTile(
            posicion: index,
            icono: Icons.local_shipping_outlined,
            titulo: Text(
              embarque.descripcion.isEmpty
                  ? 'Embarque ${embarque.embarque}'
                  : embarque.descripcion,
            ),
            detalle: Text(
              '${embarque.estadoTexto} · ${embarque.cantOrdenes} órdenes',
            ),
            trailing: admin
                ? PopupMenuButton<String>(
                    onSelected: (accion) {
                      if (accion == 'editar') {
                        _dialogo(actual: embarque);
                      } else if (accion == 'cerrar' && embarque.abierto) {
                        _cerrar(embarque);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'editar',
                        child: Text('Editar'),
                      ),
                      if (embarque.abierto)
                        const PopupMenuItem(
                          value: 'cerrar',
                          child: Text('Cerrar'),
                        ),
                    ],
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _DescripcionDialog extends StatefulWidget {
  const _DescripcionDialog({required this.titulo, required this.inicial});

  final String titulo;
  final String inicial;

  @override
  State<_DescripcionDialog> createState() => _DescripcionDialogState();
}

class _DescripcionDialogState extends State<_DescripcionDialog> {
  late final _campo = TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _campo,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Descripción'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _campo.text),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

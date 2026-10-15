import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/registro_tile.dart';
import '../data/clientes_api.dart';
import '../domain/cliente.dart';

class ClientesScreen extends ConsumerStatefulWidget {
  const ClientesScreen({super.key});

  @override
  ConsumerState<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends ConsumerState<ClientesScreen> {
  final _busqueda = TextEditingController();
  Timer? _espera;
  var _pais = '';
  var _page = 1;
  var _total = 0;
  var _cargando = false;
  var _hayMas = false;
  Object? _errorObjeto;
  final _items = <Cliente>[];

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
    if (_cargando) {
      return;
    }
    setState(() {
      _cargando = true;
      _errorObjeto = null;
      if (reset) {
        _page = 1;
      }
    });
    try {
      final pagina = await ref
          .read(clientesApiProvider)
          .listar(
            q: _busqueda.text.trim(),
            pais: _pais,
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
        } else {
          _items.addAll(pagina.data);
        }
        _page = pagina.page;
        _total = pagina.total;
        _hayMas = pagina.hayMas;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _errorObjeto = error);
      }
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                labelText: 'Buscar cliente',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (valor) {
                _espera?.cancel();
                _espera = Timer(
                  const Duration(milliseconds: 350),
                  () => _cargar(reset: true),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              alignment: WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: _pais.isEmpty,
                  onSelected: (_) => _filtrar(''),
                ),
                ChoiceChip(
                  label: const Text('Guatemala'),
                  selected: _pais == 'GT',
                  onSelected: (_) => _filtrar('GT'),
                ),
                ChoiceChip(
                  label: const Text('Estados Unidos'),
                  selected: _pais == 'US',
                  onSelected: (_) => _filtrar('US'),
                ),
              ],
            ),
          ),
          Expanded(child: _cuerpo()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final creado = await context.push<Cliente>('/clientes/nuevo');
          if (creado != null) {
            _cargar(reset: true);
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Cliente'),
      ),
    );
  }

  void _filtrar(String pais) {
    setState(() => _pais = pais);
    _cargar(reset: true);
  }

  Widget _cuerpo() {
    if (_cargando && _items.isEmpty) {
      return const EsqueletoLista();
    }
    if (_errorObjeto != null && _items.isEmpty) {
      return ErrorView(
        error: _errorObjeto!,
        onRetry: () => _cargar(reset: true),
      );
    }
    if (_items.isEmpty) {
      return const EmptyView(texto: 'No hay clientes con ese filtro.');
    }
    return RefreshIndicator(
      onRefresh: () => _cargar(reset: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: _items.length + 1,
        itemBuilder: (context, index) {
          if (index == _items.length) {
            if (!_hayMas) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '$_total clientes',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            return TextButton(
              onPressed: _cargando
                  ? null
                  : () {
                      _page += 1;
                      _cargar(reset: false);
                    },
              child: const Text('Cargar más'),
            );
          }
          final cliente = _items[index];
          return RegistroTile(
            posicion: index,
            icono: Icons.person_outline,
            titulo: Text(cliente.nombreCompleto),
            detalle: Text('${cliente.pais} · ${cliente.direccion}'),
            onTap: () => context.push('/clientes/${cliente.cliente}'),
          );
        },
      ),
    );
  }
}

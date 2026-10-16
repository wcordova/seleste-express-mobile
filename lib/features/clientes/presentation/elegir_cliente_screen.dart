import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../../../core/widgets/registro_tile.dart';
import '../data/clientes_api.dart';
import '../domain/cliente.dart';
import 'recientes_controller.dart';

class ElegirClienteScreen extends ConsumerStatefulWidget {
  const ElegirClienteScreen({super.key, required this.pais});

  final String pais;

  @override
  ConsumerState<ElegirClienteScreen> createState() =>
      _ElegirClienteScreenState();
}

class _ElegirClienteScreenState extends ConsumerState<ElegirClienteScreen> {
  final _busqueda = TextEditingController();
  Timer? _espera;
  var _cargando = false;
  Object? _error;
  List<Cliente> _items = const [];

  @override
  void dispose() {
    _espera?.cancel();
    _busqueda.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final pagina = await ref
          .read(clientesApiProvider)
          .listar(q: _busqueda.text.trim(), pais: widget.pais);
      if (mounted) {
        setState(() => _items = pagina.data);
      }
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

  Future<void> _elegir(Cliente cliente) async {
    await ref.read(recientesProvider.notifier).recordar(cliente);
    if (mounted) {
      context.pop(cliente);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.pais == 'US'
        ? 'Cliente en Estados Unidos'
        : 'Cliente en Guatemala';
    final recientes =
        ref.watch(recientesProvider).valueOrNull ?? const <Cliente>[];
    final delPais = recientes
        .where((cliente) => cliente.pais == widget.pais)
        .take(6)
        .toList();

    return Scaffold(
      appBar: AppBar(flexibleSpace: const FondoBarra(), title: Text(titulo)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _busqueda,
              decoration: const InputDecoration(
                labelText: 'Nombre, apellido o NIT',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) {
                _espera?.cancel();
                _espera = Timer(const Duration(milliseconds: 350), _buscar);
              },
            ),
          ),
          if (delPais.isNotEmpty && _busqueda.text.isEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final cliente in delPais)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 16),
                        label: Text(cliente.nombreCompleto),
                        onPressed: () => _elegir(cliente),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(child: _lista()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final creado = await context.push<Cliente>(
            '/clientes/nuevo?pais=${widget.pais}',
          );
          if (creado != null && context.mounted) {
            context.pop(creado);
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Crear'),
      ),
    );
  }

  Widget _lista() {
    if (_cargando) {
      return const EsqueletoLista();
    }
    if (_error != null) {
      return ErrorView(error: _error!, onRetry: _buscar);
    }
    if (_items.isEmpty) {
      return const EmptyView(texto: 'Busca un cliente o crea uno nuevo.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final cliente = _items[index];
        return RegistroTile(
          posicion: index,
          icono: Icons.person_outline,
          titulo: Text(cliente.nombreCompleto),
          detalle: Text(cliente.direccion),
          onTap: () => _elegir(cliente),
        );
      },
    );
  }
}

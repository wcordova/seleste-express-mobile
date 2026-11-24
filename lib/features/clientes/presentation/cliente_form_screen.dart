import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../data/clientes_api.dart';
import '../domain/cliente.dart';
import 'recientes_controller.dart';

class ClienteFormScreen extends ConsumerStatefulWidget {
  const ClienteFormScreen({super.key, this.clienteId, this.paisInicial});

  final int? clienteId;
  final String? paisInicial;

  @override
  ConsumerState<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends ConsumerState<ClienteFormScreen> {
  final _nombres = TextEditingController();
  final _apellidos = TextEditingController();
  final _direccion = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();
  final _nit = TextEditingController();
  final _cui = TextEditingController();
  final _postal = TextEditingController();
  var _pais = 'GT';
  var _cargando = false;
  var _listo = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pais = widget.paisInicial == 'US' ? 'US' : 'GT';
    if (widget.clienteId != null) {
      _cargar();
    } else {
      _listo = true;
    }
  }

  Future<void> _cargar() async {
    try {
      final cliente = await ref
          .read(clientesApiProvider)
          .ficha(widget.clienteId!);
      if (!mounted) {
        return;
      }
      _nombres.text = cliente.nombres;
      _apellidos.text = cliente.apellidos;
      _direccion.text = cliente.direccion;
      _telefono.text = cliente.telefono ?? '';
      _correo.text = cliente.correo ?? '';
      _nit.text = cliente.nit ?? '';
      _cui.text = cliente.cui ?? '';
      _postal.text = cliente.codigoPostal ?? '';
      setState(() {
        _pais = cliente.pais == 'US' ? 'US' : 'GT';
        _listo = true;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is ApiException
              ? error.detalle
              : 'No se pudo cargar el cliente.';
          _listo = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _nombres.dispose();
    _apellidos.dispose();
    _direccion.dispose();
    _telefono.dispose();
    _correo.dispose();
    _nit.dispose();
    _cui.dispose();
    _postal.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final borrador = Cliente(
      cliente: widget.clienteId ?? 0,
      nombres: _nombres.text.trim(),
      apellidos: _apellidos.text.trim(),
      direccion: _direccion.text.trim(),
      pais: _pais,
      telefono: _vacio(_telefono.text),
      correo: _vacio(_correo.text),
      nit: _vacio(_nit.text),
      cui: _vacio(_cui.text),
      codigoPostal: _vacio(_postal.text),
    );
    try {
      final api = ref.read(clientesApiProvider);
      final guardado = widget.clienteId == null
          ? await api.crear(borrador)
          : await api.actualizar(widget.clienteId!, borrador);
      await ref.read(recientesProvider.notifier).recordar(guardado);
      ref.read(listasVersionProvider.notifier).state++;
      if (mounted) {
        context.pop(guardado);
      }
    } on ApiException catch (error) {
      setState(() => _error = error.detalle);
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  String? _vacio(String raw) {
    final text = raw.trim();
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final paisBloqueado =
        widget.paisInicial == 'GT' || widget.paisInicial == 'US';
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const FondoBarra(),
        title: Text(
          widget.clienteId == null ? 'Nuevo cliente' : 'Editar cliente',
        ),
      ),
      body: !_listo
          ? const EsqueletoDetalle()
          : _error != null &&
                _nombres.text.isEmpty &&
                widget.clienteId != null
          ? ErrorView(error: _error!, onRetry: _cargar)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _nombres,
                  decoration: const InputDecoration(labelText: 'Nombres'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apellidos,
                  decoration: const InputDecoration(labelText: 'Apellidos'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _direccion,
                  decoration: const InputDecoration(labelText: 'Dirección'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _pais,
                  decoration: const InputDecoration(
                    labelText: 'País',
                    helperText:
                        'El cliente se asocia al país; la ciudad se elige en cada envío.',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'GT', child: Text('Guatemala')),
                    DropdownMenuItem(
                      value: 'US',
                      child: Text('Estados Unidos'),
                    ),
                  ],
                  onChanged: paisBloqueado
                      ? null
                      : (valor) {
                          if (valor != null) {
                            setState(() => _pais = valor);
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _telefono,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nit,
                  decoration: const InputDecoration(labelText: 'NIT'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cui,
                  decoration: const InputDecoration(labelText: 'CUI'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _postal,
                  decoration: const InputDecoration(labelText: 'Código postal'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  MensajeError(texto: _error!),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _cargando ? null : _guardar,
                  child: Text(_cargando ? 'Guardando…' : 'Guardar'),
                ),
              ],
            ),
    );
  }
}

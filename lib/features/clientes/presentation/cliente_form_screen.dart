import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../../core/widgets/marca.dart';
import '../../catalogos/domain/catalogo.dart';
import '../../catalogos/presentation/catalogos_controller.dart';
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
  int? _ciudad;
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
        _ciudad = cliente.ciudad;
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
    if (_ciudad == null) {
      setState(() => _error = 'Elige la ciudad.');
      return;
    }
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
      ciudad: _ciudad!,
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
    final catalogo = ref.watch(catalogosProvider);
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
          : catalogo.when(
              loading: () => const EsqueletoDetalle(),
              error: (error, _) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(catalogosProvider),
              ),
              data: (datos) => _formulario(datos, paisBloqueado),
            ),
    );
  }

  Widget _formulario(Catalogo datos, bool paisBloqueado) {
    final ciudades = datos.ciudadesDe(_pais);
    return ListView(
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
          decoration: const InputDecoration(labelText: 'País'),
          items: const [
            DropdownMenuItem(value: 'GT', child: Text('Guatemala')),
            DropdownMenuItem(value: 'US', child: Text('Estados Unidos')),
          ],
          onChanged: paisBloqueado
              ? null
              : (valor) {
                  if (valor == null) {
                    return;
                  }
                  setState(() {
                    _pais = valor;
                    _ciudad = null;
                  });
                },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: ciudades.any((ciudad) => ciudad.ciudad == _ciudad)
              ? _ciudad
              : null,
          decoration: const InputDecoration(labelText: 'Ciudad'),
          items: [
            for (final ciudad in ciudades)
              DropdownMenuItem(
                value: ciudad.ciudad,
                child: Text(ciudad.nombre),
              ),
          ],
          onChanged: (valor) => setState(() => _ciudad = valor),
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
    );
  }
}

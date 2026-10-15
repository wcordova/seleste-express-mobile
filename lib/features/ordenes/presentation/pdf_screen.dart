import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/error_view.dart';
import '../data/ordenes_api.dart';

class PdfScreen extends ConsumerStatefulWidget {
  const PdfScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends ConsumerState<PdfScreen> {
  List<int>? _bytes;
  Object? _error;
  var _cargando = true;

  @override
  void initState() {
    super.initState();
    _descargar();
  }

  Future<void> _descargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final bytes = await ref.read(ordenesApiProvider).pdf(widget.id);
      if (mounted) {
        setState(() => _bytes = bytes);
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

  Future<void> _compartir() async {
    final bytes = _bytes;
    if (bytes == null) {
      return;
    }
    final dir = await getTemporaryDirectory();
    final archivo = File('${dir.path}/orden-${widget.id}.pdf');
    await archivo.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([
      XFile(
        archivo.path,
        mimeType: 'application/pdf',
        name: 'orden-${widget.id}.pdf',
      ),
    ], subject: 'Orden ${widget.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PDF ${widget.id}'),
        actions: [
          IconButton(
            tooltip: 'Compartir',
            onPressed: _bytes == null ? null : _compartir,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: _cuerpo(),
    );
  }

  Widget _cuerpo() {
    if (_cargando) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text('Cargando PDF', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }
    if (_error != null) {
      return ErrorView(error: _error!, onRetry: _descargar);
    }
    final bytes = _bytes ?? const <int>[];
    return PdfPreview(
      canChangeOrientation: false,
      canChangePageFormat: false,
      allowPrinting: false,
      allowSharing: false,
      build: (format) async => Uint8List.fromList(bytes),
    );
  }
}

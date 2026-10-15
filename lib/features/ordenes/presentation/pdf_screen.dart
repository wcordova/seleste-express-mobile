import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/marca.dart';
import '../data/ordenes_api.dart';
import '../domain/orden.dart';

/// Tamaño de la etiqueta que genera el servidor: 141 × 566.92 pt (≈ 50 × 200 mm).
const formatoEtiqueta = PdfPageFormat(141, 566.92);

class PdfScreen extends ConsumerStatefulWidget {
  const PdfScreen({super.key, required this.id, required this.formato});

  final int id;
  final FormatoPdf formato;

  @override
  ConsumerState<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends ConsumerState<PdfScreen> {
  Uint8List? _bytes;
  Object? _error;
  var _cargando = true;

  bool get _etiqueta => widget.formato == FormatoPdf.etiqueta;

  String get _nombre => '${_etiqueta ? 'etiqueta' : 'guia'}-${widget.id}.pdf';

  PdfPageFormat get _papel =>
      _etiqueta ? formatoEtiqueta : PdfPageFormat.letter;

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
      final bytes = await ref
          .read(ordenesApiProvider)
          .pdf(widget.id, formato: widget.formato);
      if (mounted) {
        setState(() => _bytes = Uint8List.fromList(bytes));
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
    final archivo = File('${dir.path}/$_nombre');
    await archivo.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([
      XFile(archivo.path, mimeType: 'application/pdf', name: _nombre),
    ], subject: '${_etiqueta ? 'Etiqueta' : 'Guía'} #${widget.id}');
  }

  Future<void> _imprimir() async {
    final bytes = _bytes;
    if (bytes == null) {
      return;
    }
    await Printing.layoutPdf(
      name: _nombre,
      format: _papel,
      usePrinterSettings: !_etiqueta,
      onLayout: (_) async => bytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final listo = _bytes != null;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const FondoBarra(),
        title: Text(
          _etiqueta ? 'Etiqueta #${widget.id}' : 'Guía #${widget.id}',
        ),
        actions: [
          IconButton(
            tooltip: 'Imprimir',
            onPressed: listo ? _imprimir : null,
            icon: const Icon(Icons.print),
          ),
          IconButton(
            tooltip: 'Compartir',
            onPressed: listo ? _compartir : null,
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
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _etiqueta
                    ? Icons.label_outline_rounded
                    : Icons.description_outlined,
                size: 34,
                color: Marca.azul,
              ),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 140,
              child: LinearProgressIndicator(
                minHeight: 4,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Generando PDF…',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }
    if (_error != null) {
      return ErrorView(error: _error!, onRetry: _descargar);
    }
    final bytes = _bytes ?? Uint8List(0);
    return PdfPreview(
      initialPageFormat: _papel,
      canChangeOrientation: false,
      canChangePageFormat: false,
      canDebug: false,
      allowPrinting: false,
      allowSharing: false,
      build: (_) async => bytes,
    );
  }
}

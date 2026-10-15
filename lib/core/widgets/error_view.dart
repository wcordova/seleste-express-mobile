import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../mensajes.dart';
import 'efectos.dart';

class _Estado extends StatelessWidget {
  const _Estado({
    required this.icono,
    required this.fondo,
    required this.tinta,
    required this.texto,
    this.accion,
  });

  final IconData icono;
  final Color fondo;
  final Color tinta;
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Aparecer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
                child: Icon(icono, size: 36, color: tinta),
              ),
              const SizedBox(height: 16),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: estilo.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
              if (accion != null) ...[const SizedBox(height: 18), accion!],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Estado(
      icono: Icons.cloud_off_rounded,
      fondo: scheme.errorContainer,
      tinta: scheme.error,
      texto: mensajeError(error),
      accion: onRetry == null
          ? null
          : FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Estado(
      icono: Icons.inbox_rounded,
      fondo: scheme.primaryContainer,
      tinta: scheme.primary,
      texto: texto,
    );
  }
}

/// Aviso de error en línea. Al aparecer o cambiar de texto se sacude y vibra,
/// salvo que el contenedor ya lo haga (`sacudir: false`).
class MensajeError extends StatefulWidget {
  const MensajeError({super.key, required this.texto, this.sacudir = true});

  final String texto;
  final bool sacudir;

  @override
  State<MensajeError> createState() => _MensajeErrorState();
}

class _MensajeErrorState extends State<MensajeError>
    with SingleTickerProviderStateMixin {
  late final _sacudida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    _avisar();
  }

  @override
  void didUpdateWidget(covariant MensajeError anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.texto != widget.texto) {
      _avisar();
    }
  }

  void _avisar() {
    if (!widget.sacudir) {
      return;
    }
    HapticFeedback.mediumImpact();
    _sacudida.forward(from: 0);
  }

  @override
  void dispose() {
    _sacudida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _sacudida,
      builder: (context, child) {
        final t = _sacudida.value;
        return Transform.translate(
          offset: Offset(math.sin(t * math.pi * 4) * 8 * (1 - t), 0),
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.error.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 20, color: scheme.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.texto,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onErrorContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

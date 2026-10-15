import 'package:flutter/material.dart';

import '../../../core/widgets/marca.dart';
import '../domain/orden.dart';

class IndicadoresOrden extends StatelessWidget {
  const IndicadoresOrden({super.key, required this.orden});

  final OrdenResumen orden;

  @override
  Widget build(BuildContext context) {
    final tracking = orden.trackingTexto;
    final consolidado = orden.consolidado;
    if (tracking == null && consolidado == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          if (tracking != null)
            _Pildora(
              icono: _iconoTracking(orden.tracking),
              texto: tracking,
              tinta: _tintaTracking(orden.tracking),
            ),
          if (consolidado != null)
            _Pildora(
              icono: Icons.layers_outlined,
              texto: 'Consolidado $consolidado',
              tinta: Marca.azulProfundo,
            ),
          if (orden.vaSola)
            const _Pildora(
              icono: Icons.inventory_2_outlined,
              texto: 'Va sola',
              tinta: Color(0xFF5C6B7A),
            ),
        ],
      ),
    );
  }
}

IconData _iconoTracking(int? tracking) {
  return switch (tracking) {
    1 => Icons.local_shipping_outlined,
    2 => Icons.move_to_inbox_outlined,
    3 => Icons.check_circle_outline,
    _ => Icons.schedule,
  };
}

Color _tintaTracking(int? tracking) {
  return switch (tracking) {
    1 => Marca.azul,
    2 => Marca.azulProfundo,
    3 => const Color(0xFF1F7A3A),
    _ => const Color(0xFF5C6B7A),
  };
}

class _Pildora extends StatelessWidget {
  const _Pildora({
    required this.icono,
    required this.texto,
    required this.tinta,
  });

  final IconData icono;
  final String texto;
  final Color tinta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tinta.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: tinta),
          const SizedBox(width: 4),
          Text(
            texto,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tinta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

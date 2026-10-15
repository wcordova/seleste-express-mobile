import 'package:flutter/material.dart';

import 'efectos.dart';

class RegistroTile extends StatelessWidget {
  const RegistroTile({
    super.key,
    required this.titulo,
    this.detalle,
    this.trailing,
    this.icono,
    this.onTap,
    this.color,
    this.posicion,
  });

  final Widget titulo;
  final Widget? detalle;
  final Widget? trailing;
  final IconData? icono;
  final VoidCallback? onTap;
  final Color? color;

  /// Índice en la lista; si se indica, la fila entra con animación escalonada.
  final int? posicion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final accion =
        trailing ??
        (onTap == null
            ? null
            : Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ));

    final tarjeta = Presionable(
      activo: onTap != null,
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        color: color,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  if (icono != null) ...[
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color == null
                            ? scheme.primaryContainer
                            : Colors.white.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icono, size: 22, color: scheme.primary),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle(
                          style:
                              texto.titleMedium?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ) ??
                              const TextStyle(),
                          child: titulo,
                        ),
                        if (detalle != null) ...[
                          const SizedBox(height: 2),
                          DefaultTextStyle(
                            style:
                                texto.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ) ??
                                const TextStyle(),
                            child: detalle!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (accion != null) ...[const SizedBox(width: 8), accion],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final indice = posicion;
    return indice == null
        ? tarjeta
        : Aparecer(posicion: indice, child: tarjeta);
  }
}

import 'package:flutter/material.dart';

class RegistroTile extends StatelessWidget {
  const RegistroTile({
    super.key,
    required this.titulo,
    this.detalle,
    this.trailing,
    this.icono,
    this.onTap,
    this.color,
  });

  final Widget titulo;
  final Widget? detalle;
  final Widget? trailing;
  final IconData? icono;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final accion =
        trailing ??
        (onTap == null
            ? null
            : Icon(Icons.chevron_right, color: scheme.onSurfaceVariant));

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                if (icono != null) ...[
                  Icon(icono, color: scheme.primary),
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
    );
  }
}

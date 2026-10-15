import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/json.dart';
import '../../../core/mensajes.dart';
import '../../../core/widgets/efectos.dart';
import '../../../core/widgets/esqueleto.dart';
import '../../ordenes/presentation/ordenes_screen.dart';
import '../data/dashboard_api.dart';
import '../domain/dashboard.dart';

/// Dashboard reducido de la web: indicadores del mes, guías por etapa,
/// consolidados y guías sin movimiento.
class ResumenDashboard extends ConsumerWidget {
  const ResumenDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(dashboardProvider);

    return resumen.when(
      skipLoadingOnRefresh: true,
      loading: () => const EsqueletoDashboard(),
      error: (error, _) => Card(
        child: ListTile(
          leading: Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          title: const Text('No se pudo cargar el resumen'),
          subtitle: Text(mensajeError(error)),
          trailing: IconButton(
            tooltip: 'Reintentar',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(dashboardProvider),
          ),
        ),
      ),
      data: (datos) =>
          datos == null ? const SizedBox.shrink() : _Contenido(datos: datos),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.datos});

  final Dashboard datos;

  void _abrirEtapa(BuildContext context, WidgetRef ref, String clave) {
    final filtro = FiltroEtapa.de(clave);
    if (filtro == null) {
      return;
    }
    ref.read(filtroTrackingProvider.notifier).state = filtro.tracking;
    ref.read(filtroConsolidadoProvider.notifier).state = filtro.consolidado;
    ref.read(filtroOrdenesProvider.notifier).state = filtro.estado;
    context.go('/ordenes');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texto = Theme.of(context).textTheme;
    final mes = datos.mes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Resumen · ${datos.etiqueta}',
          style: texto.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 12),
        if (mes != null) ...[
          Row(
            children: [
              Expanded(
                child: _Kpi(
                  icono: Icons.payments_outlined,
                  titulo: 'Ingresos',
                  valor: '\$ ${dinero(mes.ingresosUsd)}',
                  detalle: _variacion(mes.ingresosVariacion),
                  tendencia: mes.ingresosVariacion,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Kpi(
                  icono: Icons.receipt_long_outlined,
                  titulo: 'Guías',
                  valor: '${mes.guias}',
                  detalle: _variacion(mes.guiasVariacion),
                  tendencia: mes.guiasVariacion,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Kpi(
                  icono: Icons.account_balance_wallet_outlined,
                  titulo: 'Por cobrar',
                  valor: '\$ ${dinero(mes.porCobrarUsd)}',
                  detalle:
                      '${mes.porCobrarGuias} guía${mes.porCobrarGuias == 1 ? '' : 's'}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        LayoutBuilder(
          builder: (context, limites) {
            const espacio = 8.0;
            final columnas = datos.flujo.length <= 2 ? 2 : 3;
            final ancho =
                (limites.maxWidth - espacio * (columnas - 1)) / columnas;
            return Wrap(
              spacing: espacio,
              runSpacing: espacio,
              children: [
                for (final etapa in datos.flujo)
                  SizedBox(
                    width: ancho,
                    child: _Etapa(
                      etapa: etapa,
                      onTap: () => _abrirEtapa(context, ref, etapa.clave),
                    ),
                  ),
              ],
            );
          },
        ),
        if (datos.consolidados.isNotEmpty) ...[
          const SizedBox(height: 8),
          _Consolidados(conteos: datos.consolidados),
        ],
        if (datos.estancadas.isNotEmpty) ...[
          const SizedBox(height: 8),
          _Estancadas(guias: datos.estancadas, dias: datos.diasEstancada),
        ],
      ],
    );
  }

  static String? _variacion(double? valor) {
    if (valor == null) {
      return null;
    }
    final signo = valor > 0 ? '+' : '';
    return '$signo${valor.toStringAsFixed(1)}% vs mes ant.';
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.icono,
    required this.titulo,
    required this.valor,
    this.detalle,
    this.tendencia,
  });

  final IconData icono;
  final String titulo;
  final String valor;
  final String? detalle;
  final double? tendencia;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final t = tendencia;
    final colorDetalle = t == null || t == 0
        ? scheme.onSurfaceVariant
        : t > 0
        ? const Color(0xFF1F7A3A)
        : scheme.error;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icono, size: 17, color: scheme.primary),
            ),
            const SizedBox(height: 10),
            Text(
              titulo,
              style: texto.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                valor,
                style: texto.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (detalle != null)
              Text(
                detalle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texto.labelSmall?.copyWith(
                  color: colorDetalle,
                  fontWeight: t == null ? null : FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Etapa extends StatelessWidget {
  const _Etapa({required this.etapa, required this.onTap});

  final EtapaFlujo etapa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    final radio = BorderRadius.circular(16);
    return Presionable(
      child: Material(
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: radio,
        child: InkWell(
          onTap: onTap,
          borderRadius: radio,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${etapa.total}',
                  style: texto.headlineSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  etapa.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: texto.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Consolidados extends StatelessWidget {
  const _Consolidados({required this.conteos});

  final List<ConteoConsolidado> conteos;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.all_inbox_outlined, size: 20, color: scheme.secondary),
            const SizedBox(width: 8),
            Text('Consolidados', style: texto.labelLarge),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final c in conteos)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${c.total} ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: c.nombre.toLowerCase()),
                        ],
                      ),
                      style: texto.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Estancadas extends StatelessWidget {
  const _Estancadas({required this.guias, required this.dias});

  final List<GuiaEstancada> guias;
  final int dias;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Row(
              children: [
                Icon(Icons.schedule, size: 20, color: scheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sin movimiento (+$dias días)',
                    style: texto.labelLarge,
                  ),
                ),
              ],
            ),
          ),
          for (final g in guias)
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              title: Text('${g.codigo} · ${g.etapa}'),
              subtitle: Text(
                [g.destino, g.ciudad].where((s) => s.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                '${g.dias} d',
                style: texto.labelLarge?.copyWith(color: scheme.error),
              ),
              onTap: () => context.push('/ordenes/${g.orden}'),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Pulso suave que envuelve los bloques de un esqueleto de carga.
class Esqueleto extends StatefulWidget {
  const Esqueleto({super.key, required this.child});

  final Widget child;

  @override
  State<Esqueleto> createState() => _EsqueletoState();
}

class _EsqueletoState extends State<Esqueleto>
    with SingleTickerProviderStateMixin {
  late final _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando',
      child: FadeTransition(
        opacity: Tween(begin: 0.45, end: 1.0).animate(
          CurvedAnimation(parent: _controlador, curve: Curves.easeInOut),
        ),
        child: widget.child,
      ),
    );
  }
}

class Bloque extends StatelessWidget {
  const Bloque({super.key, this.ancho, this.alto = 12, this.radio = 6});

  final double? ancho;
  final double alto;
  final double radio;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        color: const Color(0xFFE3EAF3),
        borderRadius: BorderRadius.circular(radio),
      ),
    );
  }
}

class _TarjetaVacia extends StatelessWidget {
  const _TarjetaVacia({required this.child, this.padding = 14});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

class _FilaVacia extends StatelessWidget {
  const _FilaVacia({required this.factor});

  final double factor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _TarjetaVacia(
        child: Row(
          children: [
            const Bloque(ancho: 40, alto: 40, radio: 12),
            const SizedBox(width: 14),
            Expanded(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: factor,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bloque(alto: 14),
                    SizedBox(height: 8),
                    FractionallySizedBox(
                      widthFactor: 0.7,
                      child: Bloque(alto: 10),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder de listas hechas con `RegistroTile`.
class EsqueletoLista extends StatelessWidget {
  const EsqueletoLista({super.key, this.cantidad = 7});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    return Esqueleto(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          for (var i = 0; i < cantidad; i++)
            _FilaVacia(factor: const [0.9, 0.7, 0.8, 0.6][i % 4]),
        ],
      ),
    );
  }
}

/// Placeholder de fichas y formularios: encabezado y filas.
class EsqueletoDetalle extends StatelessWidget {
  const EsqueletoDetalle({super.key});

  @override
  Widget build(BuildContext context) {
    return Esqueleto(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          _TarjetaVacia(
            padding: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bloque(ancho: 90, alto: 20, radio: 10),
                SizedBox(height: 14),
                Bloque(alto: 22),
                SizedBox(height: 10),
                Bloque(ancho: 160),
                SizedBox(height: 8),
                Bloque(ancho: 120),
              ],
            ),
          ),
          SizedBox(height: 20),
          Bloque(ancho: 80, alto: 16),
          SizedBox(height: 12),
          _FilaVacia(factor: 0.85),
          _FilaVacia(factor: 0.7),
          _FilaVacia(factor: 0.8),
        ],
      ),
    );
  }
}

/// Placeholder del resumen del inicio.
class EsqueletoDashboard extends StatelessWidget {
  const EsqueletoDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    Widget kpi() => const Expanded(
      child: _TarjetaVacia(
        padding: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bloque(ancho: 28, alto: 28, radio: 9),
            SizedBox(height: 10),
            Bloque(ancho: 50, alto: 10),
            SizedBox(height: 6),
            Bloque(alto: 16),
          ],
        ),
      ),
    );
    return Esqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Bloque(ancho: 140, alto: 16),
          const SizedBox(height: 12),
          Row(
            children: [
              kpi(),
              const SizedBox(width: 8),
              kpi(),
              const SizedBox(width: 8),
              kpi(),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                const Expanded(child: Bloque(alto: 64, radio: 16)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

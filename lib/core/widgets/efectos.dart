import 'package:flutter/material.dart';

/// Entrada con fundido y deslizamiento. Solo se escalonan las primeras
/// posiciones; las demás aparecen sin animación para no penalizar el scroll.
class Aparecer extends StatefulWidget {
  const Aparecer({super.key, required this.child, this.posicion = 0});

  static const _maximo = 10;

  final Widget child;
  final int posicion;

  @override
  State<Aparecer> createState() => _AparecerState();
}

class _AparecerState extends State<Aparecer>
    with SingleTickerProviderStateMixin {
  static const _entrada = 380;
  static const _paso = 45;

  late final int _espera = widget.posicion.clamp(0, Aparecer._maximo) * _paso;
  late final _controlador = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _espera + _entrada),
  );
  late final _curva = CurvedAnimation(
    parent: _controlador,
    curve: Interval(
      _espera / (_espera + _entrada),
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void initState() {
    super.initState();
    if (widget.posicion >= Aparecer._maximo) {
      _controlador.value = 1;
    } else {
      _controlador.forward();
    }
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curva,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(_curva),
        child: widget.child,
      ),
    );
  }
}

/// Reduce levemente el tamaño mientras se presiona. No consume el toque, así
/// que el `InkWell` o botón interno sigue funcionando.
class Presionable extends StatefulWidget {
  const Presionable({super.key, required this.child, this.activo = true});

  final Widget child;
  final bool activo;

  @override
  State<Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<Presionable> {
  var _presionado = false;
  var _inicio = Offset.zero;

  void _cambiar(bool valor) {
    if (widget.activo && _presionado != valor) {
      setState(() => _presionado = valor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (evento) {
        _inicio = evento.position;
        _cambiar(true);
      },
      onPointerMove: (evento) {
        if ((evento.position - _inicio).distance > 8) {
          _cambiar(false);
        }
      },
      onPointerUp: (_) => _cambiar(false),
      onPointerCancel: (_) => _cambiar(false),
      child: AnimatedScale(
        scale: _presionado ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Marca {
  static const azulClaro = Color(0xFF5B9BFF);
  static const azul = Color(0xFF1F5FD1);
  static const azulProfundo = Color(0xFF143F94);

  static const degradado = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azulClaro, azul],
  );

  static const degradadoFondo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azulClaro, azul, azulProfundo],
    stops: [0, 0.55, 1],
  );

  /// Para fondos con texto blanco pequeño: el azul claro no da contraste.
  static const degradadoProfundo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azul, azulProfundo],
  );

  static const heroLogo = 'logo-seleste';
}

/// `flexibleSpace` de los AppBar con el degradado de marca.
class FondoBarra extends StatelessWidget {
  const FondoBarra({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: Marca.degradadoProfundo),
    );
  }
}

/// Réplica del logo web (`logo-seleste.svg`), dibujado sobre un lienzo de 64×64.
class LogoSeleste extends StatelessWidget {
  const LogoSeleste({super.key, this.size = 64, this.conBorde = false});

  final double size;
  final bool conBorde;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(size * 14 / 64);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: Marca.degradado,
        borderRadius: radio,
        border: conBorde
            ? Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Marca.azulProfundo.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LineasVelocidad(),
        child: Align(
          alignment: const Alignment(0.3, 0.1),
          child: Text(
            'S',
            style: GoogleFonts.inter(
              fontSize: size * 40 / 64,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              color: Colors.white,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _LineasVelocidad extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.width / 64;
    final pincel = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 3.5 * escala
      ..strokeCap = StrokeCap.round;
    for (final (x1, y, x2) in const [
      (9.0, 24.0, 20.0),
      (6.0, 32.0, 18.0),
      (9.0, 40.0, 18.0),
    ]) {
      canvas.drawLine(
        Offset(x1 * escala, y * escala),
        Offset(x2 * escala, y * escala),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

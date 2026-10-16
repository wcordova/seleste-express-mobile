import 'package:flutter/material.dart';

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
  static const assetLogo = 'assets/branding/app_icon.png';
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

/// Logo de marca (caja + S), mismo asset que el icono del teléfono y la web.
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
      child: ClipRRect(
        borderRadius: radio,
        child: Image.asset(
          Marca.assetLogo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

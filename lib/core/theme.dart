import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/marca.dart';

ThemeData buildTheme() {
  const azul = Marca.azul;
  const profundo = Marca.azulProfundo;
  const surface = Color(0xFFF4F7FB);
  const ink = Color(0xFF1A2B3C);

  final scheme =
      ColorScheme.fromSeed(
        seedColor: azul,
        brightness: Brightness.light,
      ).copyWith(
        primary: azul,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFDCE8FF),
        onPrimaryContainer: profundo,
        secondary: const Color(0xFF3B7BEA),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFE8F0FF),
        onSecondaryContainer: profundo,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: const Color(0xFF5C6B7A),
        outline: const Color(0xFFC5D0DC),
        outlineVariant: const Color(0xFFDDE4EE),
      );

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: surface,
  );

  final radius = BorderRadius.circular(16);
  final campo = BorderRadius.circular(14);
  const textoBoton = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(
      base.textTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    appBarTheme: AppBarTheme(
      backgroundColor: azul,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: profundo.withValues(alpha: 0.10),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 8,
      shadowColor: profundo.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      height: 70,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? azul : scheme.onSurfaceVariant);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.inter(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? azul : scheme.onSurfaceVariant,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: textoBoton,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: textoBoton,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: textoBoton,
        foregroundColor: azul,
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: textoBoton),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: scheme.primaryContainer,
        selectedForegroundColor: profundo,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? azul
            : scheme.onSurfaceVariant,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: campo),
      enabledBorder: OutlineInputBorder(
        borderRadius: campo,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: campo,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: campo,
        borderSide: const BorderSide(color: azul, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: campo,
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: campo,
        borderSide: BorderSide(color: scheme.error, width: 1.6),
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error) ? scheme.error : azul,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: azul),
    listTileTheme: ListTileThemeData(
      iconColor: azul,
      textColor: scheme.onSurface,
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? azul : Colors.white,
      ),
      // El chip solo resuelve por estado el color del texto, no el estilo
      // completo; por eso el color va como WidgetStateColor.
      labelStyle: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurfaceVariant;
          }
          return states.contains(WidgetState.selected) ? Colors.white : ink;
        }),
      ),
      iconTheme: const IconThemeData(color: azul, size: 16),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      side: WidgetStateBorderSide.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const BorderSide(color: azul)
            : BorderSide(color: scheme.outlineVariant),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: azul,
      foregroundColor: Colors.white,
      elevation: 4,
      highlightElevation: 2,
      extendedTextStyle: textoBoton,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : scheme.outline,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: azul),
  );
}

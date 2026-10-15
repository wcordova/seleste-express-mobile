import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seleste_express_mobile/core/theme.dart';
import 'package:seleste_express_mobile/core/widgets/error_view.dart';
import 'package:seleste_express_mobile/core/widgets/registro_tile.dart';
import 'package:seleste_express_mobile/features/auth/presentation/splash_screen.dart';

void main() {
  testWidgets('splash, vacío, error y registro usan el tema', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: buildTheme(), home: const SplashScreen()),
    );
    expect(find.text('Seleste Express'), findsOneWidget);
    expect(
      Theme.of(
        tester.element(find.text('Seleste Express')),
      ).colorScheme.primary,
      const Color(0xFF0E3A5D),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: ListView(
            children: const [
              EmptyView(texto: 'No hay órdenes en este filtro.'),
              ErrorView(error: 'x'),
              RegistroTile(titulo: Text('Orden 12')),
            ],
          ),
        ),
      ),
    );
    expect(find.text('No hay órdenes en este filtro.'), findsOneWidget);
    expect(find.text('Ocurrió un error inesperado.'), findsOneWidget);
    expect(find.text('Orden 12'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(
          body: SizedBox(
            width: 320,
            child: RegistroTile(
              icono: Icons.person_outline,
              titulo: Text(
                'Cliente con un nombre bastante largo para el teléfono',
              ),
              detalle: Text(
                'GT · 12 avenida 5-55 zona 1, ciudad de Guatemala, dirección completa',
              ),
              color: Color(0xFFFFF4D6),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.textContaining('Cliente con')).dx,
      lessThan(90),
    );
    expect(
      tester.widget<Card>(find.byType(Card)).color,
      const Color(0xFFFFF4D6),
    );
  });
}

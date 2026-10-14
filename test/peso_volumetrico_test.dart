import 'package:flutter_test/flutter_test.dart';
import 'package:seleste_express_mobile/features/ordenes/domain/peso.dart';

void main() {
  test('10 x 10 x 14 pulgadas da 11 lb', () {
    expect(pesoVolumetrico(largo: 10, ancho: 10, alto: 14), 11);
  });

  test('una medida en cero deja el peso volumétrico en 0', () {
    expect(pesoVolumetrico(largo: 0, ancho: 10, alto: 14), 0);
  });

  test('el cobro usa el mayor entre peso real y volumétrico', () {
    expect(baseCobrable(peso: 2, pesoVolumetrico: 11), 11);
    expect(baseCobrable(peso: 20, pesoVolumetrico: 11), 20);
  });
}

/// Misma fórmula que OrdenService::pesoVolumetrico con unidad `in` (divisor 139).
double pesoVolumetrico({
  required double largo,
  required double ancho,
  required double alto,
}) {
  if (largo <= 0 || ancho <= 0 || alto <= 0) {
    return 0;
  }
  return ((largo * ancho * alto) / 139).ceilToDouble();
}

double baseCobrable({required double peso, required double pesoVolumetrico}) {
  return pesoVolumetrico > peso ? pesoVolumetrico : peso;
}

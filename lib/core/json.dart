int asInt(Object? value, [int fallback = 0]) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value == null) {
    return fallback;
  }
  return int.tryParse(value.toString()) ?? fallback;
}

int? asIntOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value.toString());
}

double asDouble(Object? value, [double fallback = 0]) {
  if (value is num) {
    return value.toDouble();
  }
  if (value == null) {
    return fallback;
  }
  return double.tryParse(value.toString()) ?? fallback;
}

String asString(Object? value) => value == null ? '' : value.toString();

String? asStringOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double? leerDecimal(String raw) {
  final text = raw.trim().replaceAll(',', '.');
  if (text.isEmpty) {
    return null;
  }
  return double.tryParse(text);
}

String dinero(double value) => value.toStringAsFixed(2);

/// Fecha de la API (`yyyy-MM-dd` con u sin hora) como `dd/MM/yyyy`.
String fechaCorta(String? raw) {
  final texto = raw?.trim() ?? '';
  final fecha = DateTime.tryParse(texto);
  if (fecha == null) {
    return texto;
  }
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year}';
}

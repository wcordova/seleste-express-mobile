import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/cliente.dart';

final recientesStoreProvider = Provider<RecientesStore>(
  (ref) => RecientesStore(),
);

class RecientesStore {
  static const _clave = 'clientes_recientes';
  static const _maximo = 8;

  Future<List<Cliente>> leer() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_clave);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }
    return [
      for (final row in decoded)
        if (row is Map) Cliente.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  Future<void> recordar(Cliente cliente) async {
    if (cliente.cliente <= 0) {
      return;
    }
    final actuales = await leer();
    final siguientes = [
      cliente,
      ...actuales.where((item) => item.cliente != cliente.cliente),
    ].take(_maximo).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clave,
      jsonEncode([
        for (final item in siguientes)
          {'cliente': item.cliente, ...item.toJson()},
      ]),
    );
  }
}

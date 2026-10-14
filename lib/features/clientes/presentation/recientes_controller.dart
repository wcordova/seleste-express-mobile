import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/recientes_store.dart';
import '../domain/cliente.dart';

final recientesProvider =
    AsyncNotifierProvider<RecientesController, List<Cliente>>(
      RecientesController.new,
    );

class RecientesController extends AsyncNotifier<List<Cliente>> {
  @override
  Future<List<Cliente>> build() => ref.read(recientesStoreProvider).leer();

  Future<void> recordar(Cliente cliente) async {
    await ref.read(recientesStoreProvider).recordar(cliente);
    state = AsyncData(await ref.read(recientesStoreProvider).leer());
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../domain/pausa_concluida.dart';

/// Histórico local das pausas concluídas, mais recente primeiro (issue #44).
///
/// Grava no aparelho, então funciona sem rede. Só existe `registrar`: não há
/// editar nem apagar uma linha.
class HistoricoStore extends Notifier<List<PausaConcluida>> {
  static const _chave = 'historico';

  @override
  List<PausaConcluida> build() {
    final salvo = ref.read(prefsProvider).getString(_chave);
    if (salvo == null) return const [];
    return [
      for (final item in jsonDecode(salvo) as List)
        PausaConcluida.fromJson(item as Map<String, dynamic>),
    ];
  }

  void registrar(PausaConcluida pausa) {
    debugPrint(
      'Pausa concluída: ${pausa.rotulo}, ${pausa.duracao.inSeconds} s',
    );
    state = [pausa, ...state];
    ref
        .read(prefsProvider)
        .setString(_chave, jsonEncode([for (final p in state) p.toJson()]));
  }
}

final historicoProvider =
    NotifierProvider<HistoricoStore, List<PausaConcluida>>(HistoricoStore.new);

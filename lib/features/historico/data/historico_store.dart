import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../../../core/storage/prefs.dart';
import '../../conta/data/conta_repository.dart';
import '../domain/pausa_concluida.dart';

/// Histórico das pausas concluídas, mais recente primeiro (issue #44).
///
/// Grava no aparelho primeiro, então funciona sem rede, e espelha no
/// Firestore da conta. Não há editar nem apagar uma linha.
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

  void _gravarLocal(List<PausaConcluida> lista) {
    state = lista;
    ref
        .read(prefsProvider)
        .setString(_chave, jsonEncode([for (final p in lista) p.toJson()]));
  }

  void registrar(PausaConcluida pausa) {
    debugPrint(
      'Pausa concluída: ${pausa.rotulo}, ${pausa.duracao.inSeconds} s',
    );
    _gravarLocal([pausa, ...state]);
    final uid = ref.read(uidProvider);
    if (uid != null) {
      ref
          .read(nuvemProvider)
          .salvarPausa(uid, pausa)
          .catchError((Object e) => debugPrint('Pausa fica no aparelho: $e'));
    }
  }

  /// Junta o que veio da nuvem com o que já está no aparelho, sem repetir.
  void restaurar(List<PausaConcluida> remotas) {
    final porId = {
      for (final p in [...remotas, ...state]) p.id: p,
    };
    final lista = porId.values.toList()
      ..sort((a, b) => b.instante.compareTo(a.instante));
    _gravarLocal(lista);
  }
}

final historicoProvider =
    NotifierProvider<HistoricoStore, List<PausaConcluida>>(HistoricoStore.new);

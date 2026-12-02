import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../../../core/storage/prefs.dart';
import '../../conta/data/conta_repository.dart';
import '../../timer/data/contagem_store.dart';
import '../domain/jornada.dart';

/// Guarda a jornada no aparelho e espelha no Firestore (issues #36 e #37).
///
/// Cada mudança grava na hora. Não há excluir: voltar ao padrão é uma
/// atualização. Sem rede, o valor do aparelho continua valendo.
class JornadaStore extends Notifier<Jornada> {
  static const _chave = 'jornada';

  @override
  Jornada build() {
    final salvo = ref.read(prefsProvider).getString(_chave);
    if (salvo == null) return const Jornada();
    return Jornada.fromJson(jsonDecode(salvo) as Map<String, dynamic>);
  }

  void _gravarLocal(Jornada nova) {
    state = nova;
    final prefs = ref.read(prefsProvider);
    prefs.setString(_chave, jsonEncode(nova.toJson()));
    prefs.setBool('jornadaConfigurada', true);
  }

  void atualizar(Jornada nova) {
    _gravarLocal(nova);
    final uid = ref.read(uidProvider);
    if (uid != null) {
      ref
          .read(nuvemProvider)
          .salvarJornada(uid, nova)
          .catchError((Object e) => debugPrint('Jornada fica no aparelho: $e'));
    }
    ref.read(contagemProvider.notifier).reagendar();
  }

  /// A jornada que veio da nuvem ao entrar na conta. Não reenvia.
  void restaurar(Jornada remota) => _gravarLocal(remota);

  void voltarAoPadrao() => atualizar(const Jornada());
}

final jornadaProvider = NotifierProvider<JornadaStore, Jornada>(
  JornadaStore.new,
);

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../domain/jornada.dart';

/// Guarda a jornada no aparelho. Cada mudança grava na hora (issue #36).
///
/// Não há excluir: voltar ao padrão é uma atualização.
class JornadaStore extends Notifier<Jornada> {
  static const _chave = 'jornada';

  @override
  Jornada build() {
    final salvo = ref.read(prefsProvider).getString(_chave);
    if (salvo == null) return const Jornada();
    return Jornada.fromJson(jsonDecode(salvo) as Map<String, dynamic>);
  }

  void atualizar(Jornada nova) {
    state = nova;
    ref.read(prefsProvider).setString(_chave, jsonEncode(nova.toJson()));
  }

  void voltarAoPadrao() => atualizar(const Jornada());
}

final jornadaProvider = NotifierProvider<JornadaStore, Jornada>(
  JornadaStore.new,
);

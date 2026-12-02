import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../../lembretes/data/jornada_store.dart';
import '../domain/contagem.dart';

/// Gestos do timer, gravados no aparelho a cada mudança (issues #39 e #40).
///
/// Nenhum gesto daqui grava pausa no histórico. Encerrar abandona a contagem.
class ContagemStore extends Notifier<Contagem> {
  static const _chave = 'contagem';
  static const _chaveTeste = 'lembreteTeste';

  DateTime Function() agora = DateTime.now;

  @override
  Contagem build() {
    final salvo = ref.read(prefsProvider).getString(_chave);
    if (salvo == null) return const Contagem.pronta();
    return Contagem.fromJson(jsonDecode(salvo) as Map<String, dynamic>);
  }

  Duration get _intervalo =>
      Duration(minutes: ref.read(jornadaProvider).intervaloMinutos);

  void _gravar(Contagem nova) {
    state = nova;
    ref.read(prefsProvider).setString(_chave, jsonEncode(nova.toJson()));
  }

  void iniciar() {
    final t = agora();
    _gravar(Contagem.emAndamento(inicio: t, fim: t.add(_intervalo)));
  }

  void pausar() {
    final atual = state;
    if (atual.inicio == null) return;
    _gravar(
      Contagem.pausada(
        inicio: atual.inicio!,
        restantePausado: atual.restante(agora(), _intervalo),
      ),
    );
  }

  void retomar() {
    final atual = state;
    if (atual.restantePausado == null) return;
    _gravar(
      Contagem.emAndamento(
        inicio: atual.inicio!,
        fim: agora().add(atual.restantePausado!),
      ),
    );
  }

  void encerrar() => _gravar(const Contagem.pronta());

  /// Marca o lembrete de teste para daqui a 10 segundos (issue #41).
  /// Não mexe na contagem e não grava pausa.
  DateTime marcarTeste() {
    final quando = agora().add(const Duration(seconds: 10));
    ref.read(prefsProvider).setString(_chaveTeste, quando.toIso8601String());
    return quando;
  }
}

final contagemProvider = NotifierProvider<ContagemStore, Contagem>(
  ContagemStore.new,
);

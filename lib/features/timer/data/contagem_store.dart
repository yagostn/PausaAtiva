import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../../lembretes/data/jornada_store.dart';
import '../../lembretes/data/notificacoes.dart';
import '../domain/contagem.dart';
import '../domain/timer_status.dart';

/// Gestos do timer, gravados no aparelho a cada mudança (issues #39 e #40).
///
/// Iniciar e retomar agendam os avisos da rotina (#42); pausar e encerrar
/// cancelam. Nenhum gesto daqui grava pausa no histórico.
class ContagemStore extends Notifier<Contagem> {
  static const _chave = 'contagem';

  DateTime Function() agora = DateTime.now;

  @override
  Contagem build() {
    final salvo = ref.read(prefsProvider).getString(_chave);
    if (salvo == null) return const Contagem.pronta();
    return Contagem.fromJson(jsonDecode(salvo) as Map<String, dynamic>);
  }

  Duration get _intervalo =>
      Duration(minutes: ref.read(jornadaProvider).intervaloMinutos);

  Notificacoes get _avisos => ref.read(notificacoesProvider);

  void _gravar(Contagem nova) {
    state = nova;
    ref.read(prefsProvider).setString(_chave, jsonEncode(nova.toJson()));
  }

  void _seguro(Future<void> Function() acao) =>
      acao().catchError((Object e) => debugPrint('Aviso não agendado: $e'));

  void iniciar() {
    final t = agora();
    _gravar(Contagem.emAndamento(inicio: t, fim: t.add(_intervalo)));
    _seguro(() async {
      await _avisos.pedirPermissao();
      await reagendarAgora();
    });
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
    _seguro(_avisos.cancelarRotina);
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
    _seguro(reagendarAgora);
  }

  void encerrar() {
    _gravar(const Contagem.pronta());
    _seguro(_avisos.cancelarRotina);
  }

  /// Depois de concluir a pausa, a rotina recomeça a partir de agora.
  void recomecarSeEmAndamento() {
    if (state.status == TimerStatus.emAndamento) iniciar();
  }

  /// A jornada mudou: refaz os avisos da contagem em andamento.
  void reagendar() {
    if (state.status == TimerStatus.emAndamento) _seguro(reagendarAgora);
  }

  Future<void> reagendarAgora() => _avisos.agendarRotina(
    state.proximaPausa(agora(), _intervalo)!,
    ref.read(jornadaProvider),
  );

  /// Aviso de teste em 10 segundos (issue #41). Não mexe na contagem e não
  /// grava pausa.
  DateTime marcarTeste() {
    _seguro(() => _avisos.testar(ref.read(jornadaProvider)));
    return agora().add(const Duration(seconds: 10));
  }
}

final contagemProvider = NotifierProvider<ContagemStore, Contagem>(
  ContagemStore.new,
);

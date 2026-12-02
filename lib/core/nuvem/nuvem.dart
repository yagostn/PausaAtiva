import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/historico/domain/pausa_concluida.dart';
import '../../features/lembretes/domain/jornada.dart';

/// Espelho dos dados da conta no Cloud Firestore (issues #37, #44 e #54).
///
/// O aparelho é a fonte do ciclo: a nuvem completa a conta, mas não é
/// condição para o timer, o alongamento ou o histórico. Caminhos, do modelo
/// da decisão de escopo (Caminho A):
/// - `users/{uid}`: nome e e-mail;
/// - `users/{uid}/settings/pause`: a jornada;
/// - `users/{uid}/pauses/{pauseId}`: as pausas concluídas.
abstract class Nuvem {
  Future<void> salvarConta(
    String uid, {
    required String nome,
    required String email,
  });
  Future<void> salvarJornada(String uid, Jornada jornada);
  Future<void> salvarPausa(String uid, PausaConcluida pausa);
  Future<({Jornada? jornada, List<PausaConcluida> pausas, String? nome})>
  baixar(String uid);
  Future<void> apagarTudo(String uid);

  /// Espera o envio do que foi gravado sem rede. `false` se não deu tempo.
  Future<bool> aguardarEnvio();
}

class NuvemFirestore implements Nuvem {
  NuvemFirestore(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _conta(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<void> salvarConta(
    String uid, {
    required String nome,
    required String email,
  }) => _conta(uid).set({'name': nome, 'email': email});

  @override
  Future<void> salvarJornada(String uid, Jornada jornada) =>
      _conta(uid)
          .collection('settings')
          .doc('pause')
          .set(jornadaParaFirestore(jornada));

  /// O ID da pausa é estável, então reenviar não duplica o registro.
  @override
  Future<void> salvarPausa(String uid, PausaConcluida pausa) =>
      _conta(uid).collection('pauses').doc(pausa.id).set({
        'completedAt': Timestamp.fromDate(pausa.instante.toUtc()),
        'durationSeconds': pausa.duracao.inSeconds < 1
            ? 1
            : pausa.duracao.inSeconds,
        'label': pausa.rotulo,
      });

  @override
  Future<({Jornada? jornada, List<PausaConcluida> pausas, String? nome})>
  baixar(String uid) async {
    final conta = await _conta(uid).get();
    final config = await _conta(uid).collection('settings').doc('pause').get();
    final pausas = await _conta(uid).collection('pauses').get();
    return (
      nome: conta.data()?['name'] as String?,
      jornada: config.exists ? jornadaDoFirestore(config.data()!) : null,
      pausas: [
        for (final doc in pausas.docs)
          PausaConcluida(
            id: doc.id,
            instante: (doc['completedAt'] as Timestamp).toDate(),
            duracao: Duration(seconds: doc['durationSeconds'] as int),
            rotulo: doc['label'] as String,
          ),
      ],
    );
  }

  /// Exclusão da conta (#50): pausas, configuração e o documento da conta.
  @override
  Future<void> apagarTudo(String uid) async {
    final lote = _db.batch();
    final pausas = await _conta(uid).collection('pauses').get();
    for (final doc in pausas.docs) {
      lote.delete(doc.reference);
    }
    lote.delete(_conta(uid).collection('settings').doc('pause'));
    lote.delete(_conta(uid));
    await lote.commit();
  }

  @override
  Future<bool> aguardarEnvio() => _db
      .waitForPendingWrites()
      .then((_) => true)
      .timeout(const Duration(seconds: 5), onTimeout: () => false);
}

/// Usada nos testes e quando não há Firebase: não guarda nada fora do aparelho.
class NuvemDesligada implements Nuvem {
  @override
  Future<void> salvarConta(
    String uid, {
    required String nome,
    required String email,
  }) async {}
  @override
  Future<void> salvarJornada(String uid, Jornada jornada) async {}
  @override
  Future<void> salvarPausa(String uid, PausaConcluida pausa) async {}
  @override
  Future<({Jornada? jornada, List<PausaConcluida> pausas, String? nome})>
  baixar(String uid) async =>
      (jornada: null, pausas: <PausaConcluida>[], nome: null);
  @override
  Future<void> apagarTudo(String uid) async {}
  @override
  Future<bool> aguardarEnvio() async => true;
}

const _tipos = {
  TipoLembrete.silencioso: 'silent',
  TipoLembrete.vibracao: 'vibration',
  TipoLembrete.som: 'sound',
};

String _hhmm(int minutos) =>
    '${(minutos ~/ 60).toString().padLeft(2, '0')}:${(minutos % 60).toString().padLeft(2, '0')}';

int _minutos(String hhmm) {
  final partes = hhmm.split(':');
  return int.parse(partes[0]) * 60 + int.parse(partes[1]);
}

@visibleForTesting
Map<String, Object> jornadaParaFirestore(Jornada j) => {
  'intervalMinutes': j.intervaloMinutos,
  'durationMinutes': j.duracaoMinutos,
  'reminderType': _tipos[j.tipo]!,
  'workdayStart': _hhmm(j.inicioMinutos),
  'workdayEnd': _hhmm(j.fimMinutos),
  'activeDays': j.diasAtivos.toList()..sort(),
};

@visibleForTesting
Jornada jornadaDoFirestore(Map<String, dynamic> d) => Jornada.fromJson({
  'intervaloMinutos': d['intervalMinutes'],
  'duracaoMinutos': d['durationMinutes'],
  'tipo': _tipos.entries
      .firstWhere(
        (e) => e.value == d['reminderType'],
        orElse: () => _tipos.entries.first,
      )
      .key
      .name,
  'inicioMinutos': _minutos(d['workdayStart'] as String? ?? '08:00'),
  'fimMinutos': _minutos(d['workdayEnd'] as String? ?? '18:00'),
  'diasAtivos': (d['activeDays'] as List?)?.cast<int>(),
});

/// O `main` troca pela `NuvemFirestore` depois de inicializar o Firebase.
final nuvemProvider = Provider<Nuvem>((ref) => NuvemDesligada());

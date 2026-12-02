import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../../../core/storage/prefs.dart';
import '../../historico/data/historico_store.dart';
import '../../lembretes/data/jornada_store.dart';
import 'conta_repository.dart';

/// Sobe para a conta o que foi feito sem rede, quando a rede volta (#54).
///
/// O Firestore já guarda no aparelho as gravações feitas offline e as envia
/// sozinho. Esta classe reforça: ao reconectar, reenvia a jornada e todas as
/// pausas. Como cada pausa tem ID estável, reenviar não duplica. O timer
/// nunca espera por isso.
class Sincronizacao {
  Sincronizacao(this._ref);

  final Ref _ref;
  StreamSubscription<bool>? _escuta;

  void iniciar() {
    _escuta ??= _ref.read(conexaoProvider).listen((online) {
      if (online) enviarTudo();
    }, onError: (Object e) => debugPrint('Sem aviso de conexão: $e'));
  }

  Future<void> enviarTudo() async {
    final uid = _ref.read(uidProvider);
    if (uid == null) return;
    final nuvem = _ref.read(nuvemProvider);
    try {
      // Só sobe a jornada que a pessoa configurou, não o padrão do app.
      if (_ref.read(prefsProvider).getBool('jornadaConfigurada') ?? false) {
        await nuvem.salvarJornada(uid, _ref.read(jornadaProvider));
      }
      for (final pausa in _ref.read(historicoProvider)) {
        await nuvem.salvarPausa(uid, pausa);
      }
    } catch (e) {
      debugPrint('Sincronização fica para a próxima conexão: $e');
    }
  }

  void parar() {
    _escuta?.cancel();
    _escuta = null;
  }
}

/// `true` quando o aparelho volta a ter rede. Os testes trocam por um stream
/// vazio, porque não há plugin de conexão fora do aparelho.
final conexaoProvider = Provider<Stream<bool>>(
  (ref) => Connectivity().onConnectivityChanged.map(
    (estado) => !estado.contains(ConnectivityResult.none),
  ),
);

final sincronizacaoProvider = Provider<Sincronizacao>((ref) {
  final s = Sincronizacao(ref);
  ref.onDispose(s.parar);
  return s;
});

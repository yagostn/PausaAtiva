import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../../../core/storage/prefs.dart';
import '../../historico/data/historico_store.dart';
import '../../lembretes/data/jornada_store.dart';
import '../../lembretes/data/notificacoes.dart';
import '../../relatorio/data/meta_store.dart';
import '../../timer/data/contagem_store.dart';

/// Dados de uma conta guardados no aparelho.
///
/// O aparelho guarda os dados de uma conta por vez. Ao entrar com outra
/// conta, sair ou excluir, a cópia local é apagada, para não mostrar o
/// histórico de uma pessoa a outra (decisão de escopo, seção 3.5).
class DadosLocais {
  DadosLocais(this._ref);

  final Ref _ref;

  static const _chaveDono = 'uidLocal';
  static const _chaves = [
    'jornada',
    'jornadaConfigurada',
    'contagem',
    'historico',
    'metaSemanal',
    'lembreteTeste',
    _chaveDono,
  ];

  /// Garante que a cópia local é da conta [uid]. Se for de outra conta, ou de
  /// ninguém, apaga e baixa da nuvem. Devolve `true` quando a conta ainda
  /// não tem jornada salva, para o app abrir a configuração inicial.
  Future<bool> assumir(String uid) async {
    final prefs = _ref.read(prefsProvider);
    if (prefs.getString(_chaveDono) != uid) {
      await limpar();
      await prefs.setString(_chaveDono, uid);
      try {
        final remoto = await _ref.read(nuvemProvider).baixar(uid);
        if (remoto.jornada != null) {
          _ref.read(jornadaProvider.notifier).restaurar(remoto.jornada!);
        }
        _ref.read(historicoProvider.notifier).restaurar(remoto.pausas);
      } catch (e) {
        debugPrint('Sem nuvem agora, segue com o aparelho: $e');
      }
    }
    return !(prefs.getBool('jornadaConfigurada') ?? false);
  }

  Future<void> limpar() async {
    final prefs = _ref.read(prefsProvider);
    for (final chave in _chaves) {
      await prefs.remove(chave);
    }
    await _ref.read(notificacoesProvider).cancelarTudo();
    _ref
      ..invalidate(jornadaProvider)
      ..invalidate(contagemProvider)
      ..invalidate(historicoProvider)
      ..invalidate(metaProvider);
  }
}

final dadosLocaisProvider = Provider<DadosLocais>(DadosLocais.new);

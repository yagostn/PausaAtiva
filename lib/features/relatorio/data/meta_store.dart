import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';

/// Meta semanal que a própria pessoa define. Nula enquanto ela não definir.
class MetaStore extends Notifier<int?> {
  static const _chave = 'metaSemanal';

  @override
  int? build() => ref.read(prefsProvider).getInt(_chave);

  void definir(int? meta) {
    state = meta;
    final prefs = ref.read(prefsProvider);
    meta == null ? prefs.remove(_chave) : prefs.setInt(_chave, meta);
  }
}

final metaProvider = NotifierProvider<MetaStore, int?>(MetaStore.new);

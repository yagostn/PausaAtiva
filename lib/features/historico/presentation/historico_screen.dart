import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/historico_store.dart';
import '../domain/pausa_concluida.dart';

/// Histórico das pausas concluídas, aberto pelo Relatório (issue #45).
///
/// Agrupa em Hoje, Ontem e os dias anteriores. Só leitura: sem editar e sem
/// excluir uma linha.
class HistoricoScreen extends ConsumerWidget {
  const HistoricoScreen({super.key});

  static DateTime _dia(DateTime t) => DateTime(t.year, t.month, t.day);

  static String _grupo(DateTime dia, DateTime hoje) {
    final dias = hoje.difference(dia).inDays;
    if (dias == 0) return 'Hoje';
    if (dias == 1) return 'Ontem';
    return '${dia.day.toString().padLeft(2, '0')}/'
        '${dia.month.toString().padLeft(2, '0')}/${dia.year}';
  }

  static String _duracao(Duration d) {
    if (d.inMinutes == 0) return '${d.inSeconds} s';
    final s = d.inSeconds % 60;
    return s == 0 ? '${d.inMinutes} min' : '${d.inMinutes} min $s s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pausas = ref.watch(historicoProvider);
    final tema = Theme.of(context).textTheme;
    final hoje = _dia(DateTime.now());

    final grupos = <String, List<PausaConcluida>>{};
    for (final p in pausas) {
      grupos.putIfAbsent(_grupo(_dia(p.instante), hoje), () => []).add(p);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de pausas')),
      body: pausas.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Ainda não há pausa concluída. Quando você terminar um '
                'alongamento, ele aparece aqui.',
                style: tema.bodyLarge,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                for (final MapEntry(key: titulo, value: lista)
                    in grupos.entries) ...[
                  Text(titulo, style: tema.titleMedium),
                  const SizedBox(height: 8),
                  for (final p in lista)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(p.rotulo),
                      subtitle: Text(
                        '${p.instante.hour.toString().padLeft(2, '0')}:'
                        '${p.instante.minute.toString().padLeft(2, '0')} · '
                        '${_duracao(p.duracao)}',
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
    );
  }
}

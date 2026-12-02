import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../historico/data/historico_store.dart';
import '../../historico/presentation/historico_screen.dart';
import '../data/meta_store.dart';
import '../data/relatorio_pdf.dart';
import '../domain/resumo_semana.dart';

/// Relatório da semana corrente (issue #51), sem frase de cobrança.
///
/// Dia sem pausa aparece vazio. Porcentagem só existe se a pessoa definir
/// uma meta. Caminho A: não há cartão de relatório para o RH.
class RelatorioScreen extends ConsumerWidget {
  const RelatorioScreen({super.key});

  static const _dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  static String _data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ResumoSemana.de(
      ref.watch(historicoProvider),
      DateTime.now(),
    );
    final meta = ref.watch(metaProvider);
    final tema = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;
    final maior = resumo.porDia.fold(1, (m, n) => n > m ? n : m);
    final minutos = resumo.tempoTotal.inMinutes;
    final segundos = resumo.tempoTotal.inSeconds % 60;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Relatório', style: tema.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Semana de ${_data(resumo.segunda)} a ${_data(resumo.domingo)}',
            style: tema.bodyMedium,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _Numero(
                  valor: '${resumo.quantidade}',
                  rotulo: resumo.quantidade == 1
                      ? 'pausa concluída'
                      : 'pausas concluídas',
                ),
              ),
              Expanded(
                child: _Numero(
                  valor: segundos == 0
                      ? '$minutos min'
                      : '$minutos min $segundos s',
                  rotulo: 'tempo total',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Semantics(
            label: [
              for (var i = 0; i < 7; i++) '${_dias[i]}: ${resumo.porDia[i]}',
            ].join(', '),
            child: ExcludeSemantics(
              child: SizedBox(
                height: 140,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (resumo.porDia[i] > 0)
                              Text(
                                '${resumo.porDia[i]}',
                                style: tema.bodySmall,
                              ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              height: 90 * resumo.porDia[i] / maior,
                              decoration: BoxDecoration(
                                color: cores.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(_dias[i], style: tema.bodySmall),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            meta == null
                ? 'Sem meta definida. Os números acima são só o registro da semana.'
                : '${resumo.quantidade} de $meta pausas da sua meta semanal.',
            style: tema.bodyLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final m in [null, 5, 10, 15, 20])
                ChoiceChip(
                  label: Text(m == null ? 'Sem meta' : 'Meta $m'),
                  selected: meta == m,
                  onSelected: (_) => ref.read(metaProvider.notifier).definir(m),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Exportar PDF'),
            onPressed: () async {
              final bytes = await gerarRelatorioPdf(resumo, meta: meta);
              await Printing.sharePdf(
                bytes: bytes,
                filename: nomeArquivoRelatorio(resumo),
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Ver histórico de pausas'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HistoricoScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.valor, required this.rotulo});

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: tema.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(rotulo, style: tema.bodyMedium),
      ],
    );
  }
}

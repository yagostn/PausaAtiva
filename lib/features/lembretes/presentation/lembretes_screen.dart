import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/jornada_store.dart';
import '../domain/jornada.dart';

/// Aba Lembretes: "Intervalos e lembretes" do protótipo (issue #36).
///
/// Tocar num chip já grava. Não há botão Salvar nem botão de apagar.
class LembretesScreen extends ConsumerWidget {
  const LembretesScreen({super.key});

  static const _dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  static String _hora(int minutos) =>
      '${(minutos ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutos % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jornada = ref.watch(jornadaProvider);
    final store = ref.read(jornadaProvider.notifier);
    final tema = Theme.of(context).textTheme;

    Future<void> escolherHora({required bool inicio}) async {
      final atual = inicio ? jornada.inicioMinutos : jornada.fimMinutos;
      final escolhida = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: atual ~/ 60, minute: atual % 60),
      );
      if (escolhida == null) return;
      final minutos = escolhida.hour * 60 + escolhida.minute;
      store.atualizar(
        inicio
            ? jornada.copyWith(inicioMinutos: minutos)
            : jornada.copyWith(fimMinutos: minutos),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Intervalos e lembretes', style: tema.titleLarge),
          const SizedBox(height: 4),
          Text('Tudo é salvo automaticamente.', style: tema.bodyMedium),
          const SizedBox(height: 24),
          _Secao(
            titulo: 'Intervalo entre pausas',
            children: [
              for (final m in Jornada.intervalos)
                ChoiceChip(
                  label: Text('$m min'),
                  selected: jornada.intervaloMinutos == m,
                  onSelected: (_) =>
                      store.atualizar(jornada.copyWith(intervaloMinutos: m)),
                ),
            ],
          ),
          _Secao(
            titulo: 'Duração da pausa',
            children: [
              for (final m in Jornada.duracoes)
                ChoiceChip(
                  label: Text('$m min'),
                  selected: jornada.duracaoMinutos == m,
                  onSelected: (_) =>
                      store.atualizar(jornada.copyWith(duracaoMinutos: m)),
                ),
            ],
          ),
          _Secao(
            titulo: 'Tipo de lembrete',
            children: [
              for (final t in TipoLembrete.values)
                ChoiceChip(
                  label: Text(t.rotulo),
                  selected: jornada.tipo == t,
                  onSelected: (_) => store.atualizar(jornada.copyWith(tipo: t)),
                ),
            ],
          ),
          _Secao(
            titulo: 'Expediente',
            children: [
              ActionChip(
                label: Text('Início ${_hora(jornada.inicioMinutos)}'),
                onPressed: () => escolherHora(inicio: true),
              ),
              ActionChip(
                label: Text('Fim ${_hora(jornada.fimMinutos)}'),
                onPressed: () => escolherHora(inicio: false),
              ),
            ],
          ),
          _Secao(
            titulo: 'Dias ativos',
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(_dias[d - 1]),
                  selected: jornada.diasAtivos.contains(d),
                  onSelected: (marcado) {
                    final dias = {...jornada.diasAtivos};
                    marcado ? dias.add(d) : dias.remove(d);
                    store.atualizar(jornada.copyWith(diasAtivos: dias));
                  },
                ),
            ],
          ),
          Text(
            'Fora do expediente e nos dias desmarcados, nenhum lembrete sai.',
            style: tema.bodyMedium,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: store.voltarAoPadrao,
              child: const Text('Voltar ao padrão'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.children});

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../historico/data/historico_store.dart';
import '../../historico/domain/pausa_concluida.dart';
import '../../lembretes/data/jornada_store.dart';
import '../../timer/data/contagem_store.dart';
import '../data/alongamentos_estaticos.dart';

/// Percorre os quatro passos com "1 de 4" e um countdown por passo (#31).
///
/// O tempo de cada passo é proporcional ao `segundos` do conteúdo, escalado
/// para que a soma caiba na duração configurada (1, 2 ou 3 minutos).
/// Próximo e Pular etapa só avançam. Concluir pausa (#32) é o único gesto que
/// emite o fato "pausa concluída".
class SequenciaScreen extends ConsumerStatefulWidget {
  const SequenciaScreen({super.key});

  @override
  ConsumerState<SequenciaScreen> createState() => _SequenciaScreenState();
}

class _SequenciaScreenState extends ConsumerState<SequenciaScreen> {
  int _indice = 0;
  late final List<int> _segundosPorPasso;
  late int _restante;
  final _inicio = DateTime.now();
  Timer? _relogio;

  bool get _ehUltimo => _indice == alongamentosEstaticos.length - 1;

  @override
  void initState() {
    super.initState();
    final total = ref.read(jornadaProvider).duracaoMinutos * 60;
    final soma = alongamentosEstaticos.fold(0, (s, a) => s + a.segundos);
    _segundosPorPasso = [
      for (final a in alongamentosEstaticos) a.segundos * total ~/ soma,
    ];
    _restante = _segundosPorPasso[0];
    _relogio = Timer.periodic(const Duration(seconds: 1), (_) => _tique());
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  void _tique() {
    if (_restante > 0) {
      setState(() => _restante--);
    }
  }

  void _avancar() {
    if (_ehUltimo) {
      // Pular o último passo encerra sem gravar.
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _indice++;
      _restante = _segundosPorPasso[_indice];
    });
  }

  void _concluir() {
    _relogio?.cancel();
    ref
        .read(historicoProvider.notifier)
        .registrar(
          PausaConcluida(
            instante: DateTime.now(),
            duracao: DateTime.now().difference(_inicio),
          ),
        );
    ref.read(contagemProvider.notifier).recomecarSeEmAndamento();
    final mensageiro = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    mensageiro.showSnackBar(const SnackBar(content: Text('Pausa registrada.')));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final alongamento = alongamentosEstaticos[_indice];
    final mm = (_restante ~/ 60).toString();
    final ss = (_restante % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: const Text('Sequência')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_indice + 1} de ${alongamentosEstaticos.length}',
                style: tema.bodyLarge,
              ),
              const SizedBox(height: 16),
              Text(alongamento.titulo, style: tema.titleLarge),
              const SizedBox(height: 8),
              Text(alongamento.descricao, style: tema.bodyLarge),
              const SizedBox(height: 32),
              Center(
                child: Semantics(
                  label: 'Tempo restante do passo: $mm minutos e $ss segundos',
                  child: ExcludeSemantics(
                    child: Text(
                      '$mm:$ss',
                      style: tema.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              if (_restante == 0)
                Center(
                  child: Text(
                    _ehUltimo ? 'Último passo feito.' : 'Pode seguir.',
                    style: tema.bodyLarge,
                  ),
                ),
              const Spacer(),
              if (!_ehUltimo) ...[
                FilledButton(onPressed: _avancar, child: const Text('Próximo')),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _avancar,
                  child: const Text('Pular etapa'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _concluir,
                  child: const Text('Concluir pausa'),
                ),
              ] else ...[
                FilledButton(
                  onPressed: _concluir,
                  child: const Text('Concluir pausa'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _avancar,
                  child: const Text('Sair sem registrar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

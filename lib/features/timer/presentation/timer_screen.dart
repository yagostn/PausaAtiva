import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../conta/presentation/perfil_screen.dart';
import '../../lembretes/data/jornada_store.dart';
import '../data/contagem_store.dart';
import '../domain/dicas_postura.dart';
import '../domain/timer_status.dart';

/// A casa do produto: contagem, próxima pausa e uma dica (issues #38 a #41).
///
/// Sem meta semanal, sem "3 de 6" e sem percentual de postura.
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  // O relógio só redesenha a tela. A contagem vem do horário salvo.
  Timer? _redesenho;
  DateTime? _teste;

  @override
  void initState() {
    super.initState();
    _redesenho = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _redesenho?.cancel();
    super.dispose();
  }

  static String _relogio(Duration d) {
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  static String _hora(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final contagem = ref.watch(contagemProvider);
    final jornada = ref.watch(jornadaProvider);
    final store = ref.read(contagemProvider.notifier);
    final tema = Theme.of(context).textTheme;
    final agora = DateTime.now();
    final intervalo = Duration(minutes: jornada.intervaloMinutos);
    final restante = contagem.restante(agora, intervalo);
    final proxima =
        contagem.proximaPausa(agora, intervalo) ?? agora.add(restante);
    final testeAtivo = _teste != null && _teste!.isAfter(agora);
    final testeChegou = _teste != null && !testeAtivo;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(child: Text('Timer', style: tema.titleLarge)),
              IconButton(
                tooltip: 'Perfil',
                icon: const Icon(Icons.account_circle_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PerfilScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sessão focada ${jornada.intervaloMinutos} min',
            style: tema.bodyMedium,
          ),
          const SizedBox(height: 24),
          Center(
            child: Semantics(
              label: 'Tempo até a próxima pausa: ${_relogio(restante)}',
              child: ExcludeSemantics(
                child: Text(
                  _relogio(restante),
                  style: tema.displayLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          Center(child: Text(contagem.status.rotulo, style: tema.titleMedium)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              contagem.status == TimerStatus.pronto
                  ? 'Próxima pausa ${jornada.intervaloMinutos} min após iniciar'
                  : contagem.status == TimerStatus.pausado
                  ? 'Contagem pausada'
                  : 'Próxima pausa às ${_hora(proxima)}',
              style: tema.bodyLarge,
            ),
          ),
          Center(
            child: Text(
              'Pausa recomendada: ${jornada.duracaoMinutos} min',
              style: tema.bodyMedium,
            ),
          ),
          const SizedBox(height: 24),
          ..._botoes(contagem.status, store),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.chair_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(dicaDoMomento(agora), style: tema.bodyLarge),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Testar lembrete em 10 s'),
            onPressed: () => setState(() => _teste = store.marcarTeste()),
          ),
          if (testeAtivo)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Lembrete de teste em ${_teste!.difference(agora).inSeconds + 1} s',
                style: tema.bodyMedium,
              ),
            ),
          if (testeChegou)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Lembrete de teste enviado.', style: tema.bodyMedium),
            ),
        ],
      ),
    );
  }

  List<Widget> _botoes(TimerStatus status, ContagemStore store) =>
      switch (status) {
        TimerStatus.pronto => [
          Semantics(
            label: 'Iniciar timer de pausa',
            excludeSemantics: true,
            child: FilledButton(
              onPressed: store.iniciar,
              child: const Text('Iniciar timer'),
            ),
          ),
        ],
        TimerStatus.emAndamento => [
          Semantics(
            label: 'Pausar timer de pausa',
            excludeSemantics: true,
            child: FilledButton(
              onPressed: store.pausar,
              child: const Text('Pausar'),
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'Encerrar timer sem registrar pausa',
            excludeSemantics: true,
            child: OutlinedButton(
              onPressed: store.encerrar,
              child: const Text('Encerrar'),
            ),
          ),
        ],
        TimerStatus.pausado => [
          Semantics(
            label: 'Retomar timer de pausa',
            excludeSemantics: true,
            child: FilledButton(
              onPressed: store.retomar,
              child: const Text('Retomar'),
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'Encerrar timer sem registrar pausa',
            excludeSemantics: true,
            child: OutlinedButton(
              onPressed: store.encerrar,
              child: const Text('Encerrar'),
            ),
          ),
        ],
      };
}

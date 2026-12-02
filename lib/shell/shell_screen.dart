import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/alongar/presentation/alongar_screen.dart';
import '../features/alongar/presentation/sequencia_screen.dart';
import '../features/lembretes/presentation/lembretes_screen.dart';
import '../features/relatorio/presentation/relatorio_screen.dart';
import '../features/timer/presentation/timer_screen.dart';
import 'navegacao.dart';

class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key});

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  static const _larguraLateral = 600.0;

  @override
  void initState() {
    super.initState();
    alongarPedido.addListener(_abrirAlongar);
    WidgetsBinding.instance.addPostFrameCallback((_) => _abrirAlongar());
  }

  @override
  void dispose() {
    alongarPedido.removeListener(_abrirAlongar);
    super.dispose();
  }

  /// "Alongar" na notificação abre o guia na hora (#10).
  void _abrirAlongar() {
    if (!alongarPedido.value || !mounted) return;
    alongarPedido.value = false;
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SequenciaScreen()));
  }

  static const _telas = [
    TimerScreen(),
    AlongarScreen(),
    LembretesScreen(),
    RelatorioScreen(),
  ];

  static const _destinos = [
    (icone: Icons.timer_outlined, rotulo: 'Timer'),
    (icone: Icons.accessibility_new, rotulo: 'Alongar'),
    (icone: Icons.notifications_none, rotulo: 'Lembretes'),
    (icone: Icons.insights_outlined, rotulo: 'Relatório'),
  ];

  void _selecionar(int i) => ref.read(abaProvider.notifier).ir(i);

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= _larguraLateral;
    final indice = ref.watch(abaProvider);
    return Scaffold(
      body: Row(
        children: [
          if (largo)
            NavigationRail(
              selectedIndex: indice,
              onDestinationSelected: _selecionar,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in _destinos)
                  NavigationRailDestination(
                    icon: Icon(d.icone),
                    label: Text(d.rotulo),
                  ),
              ],
            ),
          Expanded(child: _telas[indice]),
        ],
      ),
      bottomNavigationBar: largo
          ? null
          : NavigationBar(
              height: 72,
              selectedIndex: indice,
              onDestinationSelected: _selecionar,
              destinations: [
                for (final d in _destinos)
                  NavigationDestination(
                    icon: Icon(d.icone, size: 28),
                    label: d.rotulo,
                  ),
              ],
            ),
    );
  }
}

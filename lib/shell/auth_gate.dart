import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/conta/data/conta_repository.dart';
import '../features/conta/data/dados_locais.dart';
import '../features/conta/data/sincronizacao.dart';
import '../features/conta/presentation/login_screen.dart';
import '../features/lembretes/data/jornada_store.dart';
import '../features/lembretes/presentation/lembretes_screen.dart';
import 'shell_screen.dart';

/// Decide a primeira tela: login, configuração da jornada ou as abas (#6).
///
/// Login da primeira vez precisa de rede. Depois, a sessão fica guardada no
/// aparelho e o app abre sem ela.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessao = ref.watch(sessaoProvider);
    return sessao.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const LoginScreen(),
      data: (conta) => conta == null
          ? const LoginScreen()
          : _ContaAberta(key: ValueKey(conta.uid), uid: conta.uid),
    );
  }
}

class _ContaAberta extends ConsumerStatefulWidget {
  const _ContaAberta({required this.uid, super.key});

  final String uid;

  @override
  ConsumerState<_ContaAberta> createState() => _ContaAbertaState();
}

class _ContaAbertaState extends ConsumerState<_ContaAberta> {
  // A sincronização só começa depois que a cópia local é desta conta. Antes,
  // ela podia subir a jornada padrão e a conta nova pulava a configuração.
  late final Future<bool> _precisaConfigurar = ref
      .read(dadosLocaisProvider)
      .assumir(widget.uid)
      .then((precisa) {
        ref.read(sincronizacaoProvider)
          ..iniciar()
          ..enviarTudo();
        return precisa;
      });
  bool _configurou = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _precisaConfigurar,
      builder: (context, snap) {
        if (snap.hasError) {
          debugPrint(
            'Falha ao preparar a conta: ${snap.error}\n${snap.stackTrace}',
          );
        }
        if (!snap.hasData && !snap.hasError) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if ((snap.data ?? true) && !_configurou) {
          return _JornadaInicial(
            aoContinuar: () => setState(() => _configurou = true),
          );
        }
        return const ShellScreen();
      },
    );
  }
}

/// Primeira conta: configura a jornada antes do timer (#6 e #8).
class _JornadaInicial extends ConsumerWidget {
  const _JornadaInicial({required this.aoContinuar});

  final VoidCallback aoContinuar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: const LembretesScreen(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: FilledButton(
            onPressed: () {
              final store = ref.read(jornadaProvider.notifier);
              store.atualizar(ref.read(jornadaProvider));
              aoContinuar();
            },
            child: const Text('Continuar'),
          ),
        ),
      ),
    );
  }
}

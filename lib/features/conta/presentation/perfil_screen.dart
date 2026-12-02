import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../../../shell/navegacao.dart';
import '../data/conta_repository.dart';
import '../data/dados_locais.dart';
import 'termos.dart';

/// Perfil: quem está logado, sair e excluir a conta (issues #49 e #50).
///
/// Sem editar e-mail ou senha, sem sequência de dias e sem troféu.
class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  Future<void> _sair(BuildContext context, WidgetRef ref) async {
    final enviado = await ref.read(nuvemProvider).aguardarEnvio();
    if (!enviado && context.mounted) {
      final mesmoAssim = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sem conexão agora'),
          content: const Text(
            'Algumas pausas feitas sem rede ainda não subiram para a sua conta. '
            'Se sair agora, elas ficam só neste aparelho e serão apagadas. '
            'Você pode esperar a conexão voltar e sair depois.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Esperar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sair mesmo assim'),
            ),
          ],
        ),
      );
      if (mesmoAssim != true) return;
    }
    await ref.read(dadosLocaisProvider).limpar();
    await ref.read(contaRepositoryProvider).sair();
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _excluir(BuildContext context, WidgetRef ref) async {
    final apagou = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ConfirmarExclusao(),
    );
    if (apagou == true && context.mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conta = ref.watch(sessaoProvider).value;
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              conta?.nome.isNotEmpty == true ? conta!.nome : 'Sem nome',
              style: tema.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(conta?.email ?? '', style: tema.bodyLarge),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_none),
              title: const Text('Intervalos e lembretes'),
              subtitle: const Text('Configuração das pausas e notificações'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ref.read(abaProvider.notifier).ir(AbaAtual.lembretes);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: const Text('Privacidade'),
              subtitle: const Text('Não monitoramos seu computador'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => mostrarPrivacidade(context),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sair'),
              onPressed: () => _sair(context, ref),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir conta'),
              onPressed: () => _excluir(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Confirma com a senha e apaga a conta, a configuração e o histórico, na
/// nuvem e no aparelho. Termina sem sessão aberta.
class _ConfirmarExclusao extends ConsumerStatefulWidget {
  const _ConfirmarExclusao();

  @override
  ConsumerState<_ConfirmarExclusao> createState() => _ConfirmarExclusaoState();
}

class _ConfirmarExclusaoState extends ConsumerState<_ConfirmarExclusao> {
  final _senha = TextEditingController();
  String? _falha;
  bool _apagando = false;

  @override
  void dispose() {
    _senha.dispose();
    super.dispose();
  }

  Future<void> _apagar() async {
    final contas = ref.read(contaRepositoryProvider);
    final uid = ref.read(uidProvider);
    if (uid == null) return;
    setState(() {
      _apagando = true;
      _falha = null;
    });
    try {
      await contas.confirmarSenha(_senha.text);
      await ref.read(nuvemProvider).apagarTudo(uid);
      await ref.read(dadosLocaisProvider).limpar();
      await contas.excluirUsuario();
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _apagando = false;
          _falha = mensagemDeFalha(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Excluir a conta?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Isso apaga a conta, a configuração e o histórico de pausas, '
            'neste aparelho e na nuvem. Não dá para desfazer.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _senha,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirme sua senha'),
          ),
          if (_falha != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _falha!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _apagando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _apagando ? null : _apagar,
          child: Text(_apagando ? 'Excluindo...' : 'Excluir'),
        ),
      ],
    );
  }
}

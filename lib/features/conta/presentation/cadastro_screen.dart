import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nuvem/nuvem.dart';
import '../data/conta_repository.dart';
import 'termos.dart';

/// Criar a conta (issue #34). Sem o aceite dos termos, o botão não segue.
class CadastroScreen extends ConsumerStatefulWidget {
  const CadastroScreen({super.key});

  @override
  ConsumerState<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends ConsumerState<CadastroScreen> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _aceite = false;
  bool _enviando = false;
  String? _falha;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _criar() async {
    if (_nome.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _senha.text.isEmpty) {
      setState(
        () => _falha = 'Preencha nome, e-mail e senha para criar a conta.',
      );
      return;
    }
    setState(() {
      _enviando = true;
      _falha = null;
    });
    try {
      final conta = await ref
          .read(contaRepositoryProvider)
          .criar(nome: _nome.text, email: _email.text, senha: _senha.text);
      await ref
          .read(nuvemProvider)
          .salvarConta(conta.uid, nome: conta.nome, email: conta.email)
          .catchError((Object _) {});
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) setState(() => _falha = mensagemDeFalha(e));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Leva menos de um minuto. Seus dados ficam com você.',
              style: tema.bodyLarge,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Como podemos te chamar?',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _senha,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                helperText: 'Pelo menos 6 caracteres',
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _aceite,
              onChanged: (v) => setState(() => _aceite = v ?? false),
              title: const Text('Li e aceito os termos e a privacidade'),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => mostrarPrivacidade(context),
                child: const Text('Ler os termos e a privacidade'),
              ),
            ),
            if (_falha != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _falha!,
                  style: tema.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            FilledButton(
              onPressed: _aceite && !_enviando ? _criar : null,
              child: Text(_enviando ? 'Criando...' : 'Criar conta'),
            ),
          ],
        ),
      ),
    );
  }
}

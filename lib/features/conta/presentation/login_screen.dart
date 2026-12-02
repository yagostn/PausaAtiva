import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/conta_repository.dart';
import 'cadastro_screen.dart';
import 'recuperar_senha_screen.dart';

/// Entrar com e-mail e senha (issue #33).
///
/// A sessão aberta leva ao app pelo `AuthGate`. Falhas mostram uma mensagem
/// sem culpar a pessoa e deixam tentar de novo.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String? _falha;
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_email.text.trim().isEmpty || _senha.text.isEmpty) {
      setState(() => _falha = 'Preencha o e-mail e a senha para entrar.');
      return;
    }
    setState(() {
      _enviando = true;
      _falha = null;
    });
    try {
      await ref.read(contaRepositoryProvider).entrar(_email.text, _senha.text);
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            Text('PausaAtiva', style: tema.titleLarge?.copyWith(fontSize: 32)),
            const SizedBox(height: 8),
            Text('Pausas da sua jornada', style: tema.bodyLarge),
            const SizedBox(height: 32),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _senha,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              decoration: const InputDecoration(labelText: 'Senha'),
              onSubmitted: (_) => _entrar(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RecuperarSenhaScreen(emailInicial: _email.text),
                  ),
                ),
                child: const Text('Esqueceu?'),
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
              onPressed: _enviando ? null : _entrar,
              child: Text(_enviando ? 'Entrando...' : 'Entrar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CadastroScreen()),
              ),
              child: const Text('Criar conta'),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                const Icon(Icons.lock_outline, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Não monitoramos seu computador.',
                    style: tema.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

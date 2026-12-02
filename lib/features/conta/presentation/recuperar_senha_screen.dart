import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/conta_repository.dart';

/// "Esqueceu?": pede o e-mail de redefinição do Firebase (issue #35).
/// Não existe formulário de nova senha dentro do app.
class RecuperarSenhaScreen extends ConsumerStatefulWidget {
  const RecuperarSenhaScreen({this.emailInicial = '', super.key});

  final String emailInicial;

  @override
  ConsumerState<RecuperarSenhaScreen> createState() =>
      _RecuperarSenhaScreenState();
}

class _RecuperarSenhaScreenState extends ConsumerState<RecuperarSenhaScreen> {
  late final _email = TextEditingController(text: widget.emailInicial);
  String? _mensagem;
  bool _erro = false;
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_email.text.trim().isEmpty) {
      setState(() {
        _erro = true;
        _mensagem = 'Informe o e-mail da conta.';
      });
      return;
    }
    setState(() => _enviando = true);
    try {
      await ref.read(contaRepositoryProvider).recuperarSenha(_email.text);
      setState(() {
        _erro = false;
        _mensagem =
            'Pedimos o envio do e-mail de redefinição. Se ele não aparecer em '
            'alguns minutos, confira o spam.';
      });
    } catch (e) {
      setState(() {
        _erro = true;
        _mensagem = mensagemDeFalha(e);
      });
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar senha')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Enviamos um link para você criar uma senha nova.',
              style: tema.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 16),
            if (_mensagem != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _mensagem!,
                  style: tema.bodyMedium?.copyWith(
                    color: _erro ? Theme.of(context).colorScheme.error : null,
                  ),
                ),
              ),
            FilledButton(
              onPressed: _enviando ? null : _enviar,
              child: Text(_enviando ? 'Enviando...' : 'Enviar link'),
            ),
          ],
        ),
      ),
    );
  }
}

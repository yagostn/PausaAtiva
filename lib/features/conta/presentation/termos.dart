import 'package:flutter/material.dart';

/// Termos de uso e privacidade, como texto estático no app (#34 e #49).
const textoPrivacidade = '''
Não monitoramos seu computador. O PausaAtiva não lê seus aplicativos, sua tela nem o tempo de uso do aparelho.

O que guardamos: seu nome, seu e-mail, a configuração da jornada e as pausas que você concluiu (horário, duração e rótulo). Esses dados ficam no seu aparelho e na sua conta, e só você tem acesso a eles.

O que não guardamos: pausas adiadas, dispensadas ou ignoradas, nem relatórios em PDF. O PDF é gerado no aparelho e só sai dele se você compartilhar.

Você pode excluir a conta a qualquer momento, no Perfil. Isso apaga a conta, a configuração e o histórico, no aparelho e na nuvem.

O aplicativo é um apoio para pausas e alongamentos leves, feitos sentado. Ele não substitui orientação médica ou de fisioterapia. Pare o movimento se sentir dor.
''';

Future<void> mostrarPrivacidade(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Termos e privacidade'),
    content: const SingleChildScrollView(child: Text(textoPrivacidade)),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Fechar'),
      ),
    ],
  ),
);

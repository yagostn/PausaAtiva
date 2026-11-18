import 'package:flutter/material.dart';

import '../data/alongamentos_estaticos.dart';

class SequenciaScreen extends StatefulWidget {
  const SequenciaScreen({super.key});

  @override
  State<SequenciaScreen> createState() => _SequenciaScreenState();
}

class _SequenciaScreenState extends State<SequenciaScreen> {
  // A memória da tela: qual passo está aparecendo (0 = o primeiro).
  int _indice = 0;

  // "get" é um valor calculado na hora. Aqui: estou no último passo?
  bool get _ehUltimo => _indice == alongamentosEstaticos.length - 1;

  void _avancar() {
    if (_ehUltimo) {
      Navigator.of(context).pop(); // fecha a tela e volta para a lista
      return;
    }
    setState(() => _indice++); // muda a memória E manda redesenhar
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final alongamento = alongamentosEstaticos[_indice];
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
              const Spacer(), // empurra os botões para o fim da tela
              FilledButton(
                onPressed: _avancar,
                child: Text(_ehUltimo ? 'Concluir' : 'Próximo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _avancar,
                child: const Text('Pular etapa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

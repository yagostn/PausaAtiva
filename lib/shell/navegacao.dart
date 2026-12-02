import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aba aberta no shell. O perfil usa para levar à aba Lembretes.
class AbaAtual extends Notifier<int> {
  static const timer = 0;
  static const alongar = 1;
  static const lembretes = 2;
  static const relatorio = 3;

  @override
  int build() => timer;

  void ir(int aba) => state = aba;
}

final abaProvider = NotifierProvider<AbaAtual, int>(AbaAtual.new);

/// O toque em "Alongar" na notificação liga este sinal. O shell abre o guia
/// assim que estiver na tela, mesmo que o app tenha aberto pela notificação.
final alongarPedido = ValueNotifier<bool>(false);

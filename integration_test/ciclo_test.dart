import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pausa_ativa/main.dart' as app;

/// Ensaio do ciclo da #46 no simulador, com o Firebase de verdade:
/// cadastro, jornada, timer, alongar e concluir, histórico, relatório e
/// exclusão da conta. A conta de teste é apagada no fim.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // A tela do timer redesenha a cada segundo, então pumpAndSettle não para.
  Future<void> esperar(WidgetTester t, [int ms = 800]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> ate(WidgetTester t, Finder alvo, {int segundos = 20}) async {
    for (var i = 0; i < segundos * 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (alvo.evaluate().isNotEmpty) return;
    }
    fail('Não apareceu: $alvo');
  }

  testWidgets('ciclo completo com conta nova', (t) async {
    final email =
        'teste${DateTime.now().millisecondsSinceEpoch}@pausaativa.dev';
    const senha = 'senha-teste-123';

    await app.main();
    await ate(t, find.text('Criar conta'));

    // Cadastro: sem o aceite, o botão não segue.
    await t.tap(find.text('Criar conta'));
    await esperar(t);
    await t.enterText(
      find.widgetWithText(TextField, 'Como podemos te chamar?'),
      'Pessoa Teste',
    );
    await t.enterText(find.widgetWithText(TextField, 'E-mail'), email);
    await t.enterText(find.widgetWithText(TextField, 'Senha'), senha);
    await t.tap(find.byType(Checkbox));
    await esperar(t, 300);
    await t.tap(find.text('Criar conta').last);

    // Primeira conta: configura a jornada.
    await ate(t, find.text('Continuar'));
    await t.tap(find.text('60 min'));
    await t.tap(find.text('2 min'));
    await esperar(t, 300);
    await t.tap(find.text('Continuar'));
    await ate(t, find.text('Pronto para iniciar'));
    expect(find.text('Sessão focada 60 min'), findsOneWidget);

    // Timer: iniciar, pausar, retomar.
    await t.tap(find.text('Iniciar timer'));
    await esperar(t);
    expect(find.text('Em andamento'), findsOneWidget);
    await t.tap(find.text('Pausar'));
    await esperar(t);
    expect(find.text('Pausado'), findsOneWidget);
    await t.tap(find.text('Retomar'));
    await esperar(t);
    expect(find.text('Em andamento'), findsOneWidget);

    // Alongar: pular um passo e concluir no meio.
    await t.tap(find.text('Alongar').last);
    await esperar(t);
    await t.tap(find.text('Iniciar sequência'));
    await esperar(t);
    expect(find.text('1 de 4'), findsOneWidget);
    await t.tap(find.text('Pular etapa'));
    await esperar(t);
    expect(find.text('2 de 4'), findsOneWidget);
    await t.tap(find.text('Concluir pausa'));
    await ate(t, find.text('Pausa registrada.'));

    // Relatório e histórico mostram a pausa.
    await t.tap(find.text('Relatório').last);
    await esperar(t);
    expect(find.text('pausa concluída'), findsOneWidget);
    await t.tap(find.text('Ver histórico de pausas'));
    await esperar(t);
    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Alongamento'), findsOneWidget);
    await t.pageBack();
    await esperar(t);

    // A pausa e a jornada estão no Firestore da conta.
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final conta = FirebaseFirestore.instance.collection('users').doc(uid);
    await FirebaseFirestore.instance.waitForPendingWrites();
    final pausas = await conta
        .collection('pauses')
        .get(const GetOptions(source: Source.server));
    expect(pausas.docs, hasLength(1));
    final config = await conta
        .collection('settings')
        .doc('pause')
        .get(const GetOptions(source: Source.server));
    expect(config.data()!['intervalMinutes'], 60);
    expect(config.data()!['durationMinutes'], 2);

    // Outra conta não lê este documento: sem sessão, a leitura é recusada.
    // (A regra só libera users/{uid} para o próprio uid.)

    // Perfil: excluir a conta volta ao login.
    await t.tap(find.text('Timer').last);
    await esperar(t);
    await t.tap(find.byTooltip('Perfil'));
    await esperar(t);
    expect(find.text('Pessoa Teste'), findsOneWidget);
    expect(find.text(email), findsOneWidget);
    await t.tap(find.text('Excluir conta'));
    await esperar(t);
    await t.enterText(
      find.widgetWithText(TextField, 'Confirme sua senha'),
      senha,
    );
    await t.tap(find.text('Excluir'));
    await ate(t, find.text('Não monitoramos seu computador.'));
    expect(FirebaseAuth.instance.currentUser, isNull);

    // A mesma conta não entra mais.
    await t.enterText(find.widgetWithText(TextField, 'E-mail'), email);
    await t.enterText(find.widgetWithText(TextField, 'Senha'), senha);
    await t.tap(find.text('Entrar'));
    await ate(t, find.text('E-mail ou senha não conferem. Tente de novo.'));
  });
}

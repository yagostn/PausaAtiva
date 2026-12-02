import 'package:flutter_test/flutter_test.dart';
import 'package:pausa_ativa/app.dart';
import 'package:pausa_ativa/features/conta/data/conta_repository.dart';
import 'package:pausa_ativa/features/conta/data/sincronizacao.dart';
import 'package:pausa_ativa/features/conta/domain/conta.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('abertura segue para as quatro abas com Timer pronto', (
    WidgetTester tester,
  ) async {
    final semantica = tester.ensureSemantics();
    // Conta já logada e com a jornada configurada neste aparelho.
    SharedPreferences.setMockInitialValues({
      'uidLocal': 'teste',
      'jornadaConfigurada': true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      PausaAtivaRoot(
        prefs: prefs,
        overrides: [
          sessaoProvider.overrideWith(
            (ref) => Stream.value(
              const Conta(uid: 'teste', nome: 'Teste', email: 't@exemplo.com'),
            ),
          ),
          conexaoProvider.overrideWithValue(const Stream.empty()),
        ],
      ),
    );

    expect(find.text('PausaAtiva'), findsOneWidget);
    expect(find.text('Pausas da sua jornada'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    for (final rotulo in ['Timer', 'Alongar', 'Lembretes', 'Relatório']) {
      expect(find.bySemanticsLabel(RegExp(rotulo)), findsWidgets);
    }
    expect(find.text('Pronto para iniciar'), findsOneWidget);

    await tester.tap(find.text('Alongar').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Pronto para iniciar'), findsNothing);
    semantica.dispose();
  });
}

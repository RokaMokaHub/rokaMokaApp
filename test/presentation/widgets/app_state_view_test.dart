import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  testWidgets('loading mostra spinner anunciado como "Carregando"', (
    tester,
  ) async {
    await pump(tester, const AppStateView.loading());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });

  testWidgets('erro mostra ícone, título, mensagem e chama onRetry', (
    tester,
  ) async {
    var retries = 0;
    await pump(
      tester,
      AppStateView.error(
        title: 'Erro ao carregar',
        message: 'Verifique sua conexão.',
        onRetry: () => retries++,
      ),
    );

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Erro ao carregar'), findsOneWidget);
    expect(find.text('Verifique sua conexão.'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    expect(retries, 1);
  });

  testWidgets('vazio sem onRetry não mostra botão', (tester) async {
    await pump(
      tester,
      const AppStateView(
        icon: Icons.inbox_outlined,
        title: 'Nada aqui',
        message: 'Volte depois.',
      ),
    );

    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    expect(find.text('Tentar novamente'), findsNothing);
  });

  testWidgets('cabe numa tela de 320dp com fonte 1.3x', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: AppStateView(
              icon: Icons.workspace_premium_outlined,
              title: 'Nenhum emblema conquistado ainda',
              message:
                  'Colete todas as obras de uma exposição para ganhar seu emblema!',
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}

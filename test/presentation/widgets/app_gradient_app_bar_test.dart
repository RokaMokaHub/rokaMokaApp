import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_app_bar.dart';

void main() {
  testWidgets('altura 72 e título visível', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: AppGradientAppBar(title: 'Locais')),
      ),
    );

    expect(find.text('Locais'), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).height, 72);
  });

  testWidgets('voltar chama onBack', (tester) async {
    var backs = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppGradientAppBar(title: 'Locais', onBack: () => backs++),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Voltar'));
    expect(backs, 1);
  });

  testWidgets('sem onBack faz pop da rota', (tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        home: const Scaffold(body: Text('Início')),
      ),
    );
    navKey.currentState!.push(
      MaterialPageRoute<void>(
        builder:
            (_) => const Scaffold(appBar: AppGradientAppBar(title: 'Detalhe')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Detalhe'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Início'), findsOneWidget);
  });

  testWidgets('backEnabled false desabilita o botão', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppGradientAppBar(
            title: 'Salvando',
            onBack: () {},
            backEnabled: false,
          ),
        ),
      ),
    );

    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('showBack false esconde o botão', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: AppGradientAppBar(title: 'Sem voltar', showBack: false),
        ),
      ),
    );

    expect(find.byTooltip('Voltar'), findsNothing);
  });
}

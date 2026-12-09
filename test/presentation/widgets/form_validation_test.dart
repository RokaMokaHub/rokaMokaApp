import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roka_moka_app/presentation/widgets/form_validation.dart';

void main() {
  testWidgets('formulário válido retorna true', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: TextFormField(
              initialValue: 'ok',
              validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
            ),
          ),
        ),
      ),
    );

    expect(validateAndScrollToFirstError(formKey), isTrue);
  });

  testWidgets('rola até o primeiro campo inválido no topo', (tester) async {
    final formKey = GlobalKey<FormState>();
    final scroll = ScrollController();
    addTearDown(scroll.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    key: const Key('primeiro'),
                    validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  const SizedBox(height: 2000),
                  TextFormField(
                    initialValue: 'ok',
                    validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  ElevatedButton(onPressed: () {}, child: const Text('Salvar')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Simula o usuário no fim do formulário.
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    expect(find.byKey(const Key('primeiro')).hitTestable(), findsNothing);

    final valid = validateAndScrollToFirstError(formKey);
    await tester.pumpAndSettle();

    expect(valid, isFalse);
    expect(find.text('Campo obrigatório'), findsOneWidget);
    expect(find.byKey(const Key('primeiro')).hitTestable(), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/core/theme/app_theme.dart';
import 'package:roka_moka_app/presentation/pages/login_screen.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';

/// Garante que telas sem dependência de rede não estouram (overflow) em
/// aparelhos pequenos com fonte de acessibilidade ampliada.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pumpSmall(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: child,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('LoginScreen não estoura em 320x640 com fonte 1.3x', (
    tester,
  ) async {
    await pumpSmall(tester, const LoginScreen());
    expect(tester.takeException(), isNull);
    expect(find.text('Acessar'), findsOneWidget);
  });

  testWidgets('AppGradientButton tem 48dp, semântica de botão e loading', (
    tester,
  ) async {
    var taps = 0;
    await pumpSmall(
      tester,
      Scaffold(
        body: Column(
          children: [
            AppGradientButton(label: 'Salvar', onPressed: () => taps++),
            AppGradientButton(
              label: 'Enviar',
              isLoading: true,
              onPressed: () => taps++,
            ),
          ],
        ),
      ),
    );

    final size = tester.getSize(find.byType(AppGradientButton).first);
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, 320);

    await tester.tap(find.text('Salvar'));
    expect(taps, 1);

    // Em loading o toque é ignorado.
    await tester.tap(find.byType(AppGradientButton).last);
    expect(taps, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/presentation/widgets/bottom_navbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<List<int>> pumpBar(WidgetTester tester, UserRole role) async {
    SharedPreferences.setMockInitialValues({});
    final provider = UserProvider();
    await provider.setRole(role);
    final taps = <int>[];

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: BottomNavBar(
              currentIndex: 0,
              onTap: taps.add,
              onShowPermissions: () {},
              onShowCreateExposure: () {},
              onShowEditExposure: () {},
              onShowLocations: () {},
            ),
          ),
        ),
      ),
    );
    return taps;
  }

  for (final role in [UserRole.anon, UserRole.comum]) {
    testWidgets('${role.name}: 5ª aba é "Cargo"', (tester) async {
      await pumpBar(tester, role);
      expect(find.text('Cargo'), findsOneWidget);
      expect(find.text('Mais'), findsNothing);
    });
  }

  for (final role in [
    UserRole.administrador,
    UserRole.curador,
    UserRole.pesquisador,
  ]) {
    testWidgets('${role.name}: 5ª aba é "Mais"', (tester) async {
      await pumpBar(tester, role);
      expect(find.text('Mais'), findsOneWidget);
      expect(find.text('Cargo'), findsNothing);
    });
  }

  final menuMais = {
    UserRole.administrador: ['Permissões', 'Exposição', 'Locais'],
    UserRole.curador: ['Permissões'],
    UserRole.pesquisador: ['Exposição', 'Locais'],
  };
  const todasOpcoes = ['Permissões', 'Exposição', 'Locais'];

  menuMais.forEach((role, opcoes) {
    testWidgets('${role.name}: menu "Mais" mostra $opcoes', (tester) async {
      await pumpBar(tester, role);
      await tester.tap(find.text('Mais'));
      await tester.pumpAndSettle();
      for (final opcao in todasOpcoes) {
        expect(
          find.text(opcao),
          opcoes.contains(opcao) ? findsOneWidget : findsNothing,
          reason: opcao,
        );
      }
    });
  });

  testWidgets('abas principais repassam o índice para onTap', (tester) async {
    final taps = await pumpBar(tester, UserRole.comum);
    await tester.tap(find.text('Coleções'));
    await tester.tap(find.text('Emblemas'));
    expect(taps, [2, 3]);
  });

  testWidgets('anônimo tocando "Cargo" vê aviso e não navega', (tester) async {
    final taps = await pumpBar(tester, UserRole.anon);
    await tester.tap(find.text('Cargo'));
    await tester.pump();
    expect(taps, isEmpty);
    expect(
      find.text('Usuário anônimo não pode solicitar cargo!'),
      findsOneWidget,
    );
  });
}

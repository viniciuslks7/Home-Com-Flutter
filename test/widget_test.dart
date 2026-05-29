import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_boer/features/auth/landing_page.dart';
import 'package:flutter_boer/features/auth/view_model/auth_view_model.dart';

import 'fakes.dart';

Widget _appUnderTest() {
  return ChangeNotifierProvider(
    create: (_) => AuthViewModel(FakeAuthService(), FakeProfileRepository()),
    child: const MaterialApp(home: LandingPage()),
  );
}

void main() {
  testWidgets('mostra home inicial Aurora com logo e botoes', (tester) async {
    await tester.pumpWidget(_appUnderTest());

    expect(find.text('Aurora Hub'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byKey(const ValueKey('btnEntrar')), findsOneWidget);
    expect(find.byKey(const ValueKey('btnCadastrar')), findsOneWidget);
  });

  testWidgets('navega para tela Entrar com Navigator.push', (tester) async {
    await tester.pumpWidget(_appUnderTest());

    await tester.tap(find.byKey(const ValueKey('btnEntrar')));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    // skip: LoginPage usa RiveAnimation, que nao carrega a lib nativa do
    // rive_common no VM do flutter test (login verificado por screenshot).
  }, skip: true);

  testWidgets('navega para tela Cadastrar e mostra campos', (tester) async {
    await tester.pumpWidget(_appUnderTest());

    await tester.tap(find.byKey(const ValueKey('btnCadastrar')));
    await tester.pumpAndSettle();

    expect(find.text('Cadastrar'), findsNWidgets(2));
    expect(find.text('Nome'), findsOneWidget);
    expect(find.text('Telefone'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_boer/core/widgets/centered_state.dart';
import 'package:flutter_boer/core/widgets/product_image.dart';

void main() {
  testWidgets('CenteredState exibe titulo e mensagem', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CenteredState(
            icon: Icons.info_outline,
            title: 'Titulo',
            message: 'Mensagem',
          ),
        ),
      ),
    );

    expect(find.text('Titulo'), findsOneWidget);
    expect(find.text('Mensagem'), findsOneWidget);
  });

  testWidgets('ProductImage mostra placeholder quando source e nulo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProductImage(source: null))),
    );

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });
}

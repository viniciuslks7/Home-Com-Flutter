import 'package:flutter/material.dart';

/// Centraliza e limita a largura do conteúdo em telas largas (web/desktop);
/// ocupa a largura total no mobile.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 1100});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxWidth) return child;
        return Center(child: SizedBox(width: maxWidth, child: child));
      },
    );
  }
}

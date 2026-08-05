import 'package:flutter/material.dart';

/// Constrains content to a comfortable max width on tablets / desktop while
/// keeping full-bleed on phones. Enterprise apps (JAKI, Gojek) center content
/// on large screens instead of stretching edge-to-edge.
class ResponsiveLayout extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveLayout({super.key, required this.child, this.maxWidth = 720});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

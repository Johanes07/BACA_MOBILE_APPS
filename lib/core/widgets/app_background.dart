import 'package:flutter/material.dart';

/// Full-screen background using the shared gradient image asset.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/background_apps/bg.jpeg',
            fit: BoxFit.cover,
          ),
        ),
        child,
      ],
    );
  }
}

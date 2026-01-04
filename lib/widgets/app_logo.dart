import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double? width;
  final double? height;

  const AppLogo({super.key, this.width = 40, this.height = 40});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to icon if image is not found
        return Icon(
          Icons.home,
          size: width,
          color: Theme.of(context).colorScheme.primary,
        );
      },
    );
  }
}


import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_shipping, size: 48, color: scheme.onPrimary),
            const SizedBox(height: 16),
            Text(
              'Seleste Express',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: scheme.onPrimary),
            ),
            const SizedBox(height: 20),
            CircularProgressIndicator(color: scheme.onPrimary),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/glass.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => GlassPage(
    body: Center(
      child: GlassPanel(
        blur: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlassMark(size: 54),
            const SizedBox(height: 16),
            Text('OG Workforce', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              semanticsLabel: 'Loading workspace',
            ),
          ],
        ),
      ),
    ),
  );
}

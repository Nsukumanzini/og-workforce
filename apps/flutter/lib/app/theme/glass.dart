import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? const Color(0xff100e17) : const Color(0xfff0e9fa),
        gradient: RadialGradient(
          center: const Alignment(.65, -.8),
          radius: 1.35,
          colors: dark
              ? const [Color(0xff2b1c42), Color(0xff100e17)]
              : const [Color(0xffe8dbff), Color(0xfff8f4fc)],
        ),
      ),
      child: child,
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.accent = false,
    this.blur = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool accent;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final tint = theme.colorScheme.primary;
    final radius = BorderRadius.circular(24);
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: tint.withValues(alpha: accent ? .36 : .19)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              tint.withValues(alpha: accent ? .21 : .08),
              theme.colorScheme.surface.withValues(alpha: .68),
            ),
            theme.colorScheme.surface.withValues(alpha: dark ? .62 : .83),
          ],
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (!blur) return panel;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: panel,
      ),
    );
  }
}

class GlassMark extends StatelessWidget {
  const GlassMark({
    super.key,
    this.size = 40,
    this.icon = Icons.auto_awesome_rounded,
  });
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .33),
        border: Border.all(color: primary.withValues(alpha: .42)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withValues(alpha: .35),
            primary.withValues(alpha: .07),
          ],
        ),
      ),
      child: Icon(icon, size: size * .52, color: primary),
    );
  }
}

class GlassPage extends StatelessWidget {
  const GlassPage({
    super.key,
    this.appBar,
    this.floatingActionButton,
    required this.body,
  });
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    body: SafeArea(
      top: appBar == null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: SizedBox.expand(child: body),
        ),
      ),
    ),
  );
}

/// Decorative rings and gradients used behind the workspace and welcome panels.
class GlassOrb extends StatelessWidget {
  const GlassOrb({super.key, this.size = 220});
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x709d82e7)),
          gradient: const RadialGradient(
            center: Alignment(-.40, -.58),
            radius: .93,
            colors: [
              Color(0xffe7d8ff),
              Color(0xff9b78e1),
              Color(0xff40285f),
              Color(0xff181322),
            ],
            stops: [0, .22, .60, 1],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x558654e3),
              blurRadius: 65,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Center(
          child: Transform.rotate(
            angle: -.55,
            child: Container(
              width: size * .86,
              height: size * .43,
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.all(
                  Radius.elliptical(size * .43, size * .215),
                ),
                border: Border.all(color: const Color(0xaff5e7ff), width: 1.5),
                gradient: const LinearGradient(
                  colors: [
                    Color(0x66f1ddff),
                    Color(0x15b989ff),
                    Color(0x559a8bff),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class GlassMessage extends StatelessWidget {
  const GlassMessage({
    super.key,
    required this.author,
    required this.content,
    required this.outgoing,
    this.details = const [],
  });

  final String author;
  final String content;
  final bool outgoing;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * .88),
          child: GlassPanel(
            accent: outgoing,
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  author,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(content, style: theme.textTheme.bodyMedium),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final detail in details) Chip(label: Text(detail)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassEmptyState extends StatelessWidget {
  const GlassEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: GlassPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassMark(icon: icon, size: 48),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                Text(description!, textAlign: TextAlign.center),
              ],
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    ),
  );
}

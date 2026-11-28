import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/shell/workspace_shell.dart';
import '../../../app/theme/glass.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(workspaceControllerProvider).value;
    final theme = Theme.of(context);
    return GlassPage(
      appBar: AppBar(title: Text(workspace?.name ?? 'OG Workforce AI')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 700;
          return ListView(
            padding: EdgeInsets.all(wide ? 32 : 16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned(
                      right: wide ? 36 : -95,
                      top: wide ? 22 : -56,
                      child: Opacity(
                        opacity: wide ? 1 : .32,
                        child: GlassOrb(size: wide ? 220 : 185),
                      ),
                    ),
                    GlassPanel(
                      accent: true,
                      padding: EdgeInsets.all(wide ? 36 : 22),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? constraints.maxWidth - 340 : 500,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const GlassMark(size: 46),
                              const SizedBox(height: 20),
                              Text(
                                'Your AI workspace',
                                style: theme.textTheme.headlineLarge,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ask about your business, check customer messages, or open an agent.',
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: () =>
                                    context.go('/agents/business-assistant'),
                                icon: const Icon(Icons.auto_awesome_outlined),
                                label: const Text('Ask Business Assistant'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text('Workspace tools', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, grid) {
                  final columns = grid.maxWidth >= 810
                      ? 3
                      : grid.maxWidth >= 500
                      ? 2
                      : 1;
                  final width = (grid.maxWidth - 12 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final destination in workspaceDestinations)
                        if (destination.path != '/dashboard')
                          SizedBox(width: width, child: _ToolCard(destination)),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard(this.destination);
  final WorkspaceDestination destination;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ListTile(
      leading: GlassMark(icon: destination.icon),
      title: Text(destination.label),
      trailing: const Icon(Icons.arrow_outward_rounded, size: 18),
      onTap: () => context.go(destination.path),
    ),
  );
}

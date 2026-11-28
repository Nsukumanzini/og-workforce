import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/glass.dart';

class WorkspaceDestination {
  const WorkspaceDestination(this.label, this.path, this.icon);
  final String label;
  final String path;
  final IconData icon;

  bool matches(String location) =>
      location == path || location.startsWith('$path/');
}

const workspaceDestinations = [
  WorkspaceDestination(
    'Accounts & Collections',
    '/accounts',
    Icons.receipt_long_outlined,
  ),
  WorkspaceDestination('AI Workforce', '/workforce', Icons.groups_outlined),
  WorkspaceDestination('Approvals', '/approvals', Icons.fact_check_outlined),
  WorkspaceDestination('Agent Setup', '/setup/agents', Icons.tune_outlined),
  WorkspaceDestination('Integrations', '/integrations', Icons.link_outlined),
  WorkspaceDestination('Performance', '/reports', Icons.insights_outlined),
  WorkspaceDestination(
    'Business Assistant',
    '/agents/business-assistant',
    Icons.auto_awesome_outlined,
  ),
  WorkspaceDestination('Business Brain', '/business-brain', Icons.hub_outlined),
  WorkspaceDestination('CRM', '/crm', Icons.contacts_outlined),
  WorkspaceDestination(
    'Email Agent',
    '/agents/email',
    Icons.mail_outline_rounded,
  ),
  WorkspaceDestination('Overview', '/dashboard', Icons.grid_view_rounded),
  WorkspaceDestination(
    'Plan & Billing',
    '/billing',
    Icons.credit_card_outlined,
  ),
  WorkspaceDestination('Settings', '/settings', Icons.settings_outlined),
  WorkspaceDestination('Tender Agent', '/tenders', Icons.description_outlined),
  WorkspaceDestination('Unified Inbox', '/inbox', Icons.inbox_outlined),
  WorkspaceDestination(
    'Voice Receptionist',
    '/agents/voice',
    Icons.headset_mic_outlined,
  ),
  WorkspaceDestination(
    'WhatsApp Agent',
    '/agents/whatsapp',
    Icons.chat_bubble_outline_rounded,
  ),
];

class WorkspaceShell extends StatelessWidget {
  const WorkspaceShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 960;
      return Scaffold(
        drawer: desktop
            ? null
            : Drawer(child: _navigation(context, drawer: true)),
        body: Row(
          children: [
            if (desktop)
              SafeArea(
                right: false,
                child: SizedBox(
                  width: 244,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                    child: GlassPanel(
                      blur: true,
                      padding: const EdgeInsets.all(10),
                      child: _navigation(context),
                    ),
                  ),
                ),
              ),
            Expanded(child: child),
          ],
        ),
        bottomNavigationBar: desktop
            ? null
            : Builder(
                builder: (context) => SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                    child: GlassPanel(
                      blur: true,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          for (final path in [
                            '/dashboard',
                            '/agents/business-assistant',
                            '/inbox',
                          ])
                            Expanded(
                              child: _mobileButton(
                                context,
                                workspaceDestinations.firstWhere(
                                  (destination) => destination.path == path,
                                ),
                              ),
                            ),
                          Expanded(
                            child: TextButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.menu_rounded, size: 20),
                                  Text(
                                    'Menu',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      );
    },
  );

  Widget _mobileButton(BuildContext context, WorkspaceDestination destination) {
    final label = switch (destination.path) {
      '/agents/business-assistant' => 'Assistant',
      '/inbox' => 'Inbox',
      _ => destination.label,
    };
    final selected = destination.matches(location);
    return Semantics(
      selected: selected,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
          backgroundColor: selected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: .17)
              : null,
        ),
        onPressed: () => context.go(destination.path),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(destination.icon, size: 20),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _navigation(BuildContext context, {bool drawer = false}) {
    final theme = Theme.of(context);
    return SafeArea(
      top: drawer,
      bottom: drawer,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 4, 24),
            child: Row(
              children: [
                const GlassMark(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'OG Workforce',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          for (final destination in workspaceDestinations)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: ListTile(
                dense: true,
                minLeadingWidth: 20,
                minTileHeight: 44,
                horizontalTitleGap: 10,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                selected: destination.matches(location),
                selectedTileColor: theme.colorScheme.primary.withValues(
                  alpha: .16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                leading: Icon(destination.icon, size: 20),
                title: Text(destination.label),
                onTap: () {
                  if (drawer) Navigator.of(context).pop();
                  context.go(destination.path);
                },
              ),
            ),
        ],
      ),
    );
  }
}

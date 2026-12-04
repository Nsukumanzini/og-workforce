import 'package:flutter/material.dart';
import '../../../app/theme/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/workforce_theme.dart';
import '../workforce_providers.dart';

class WorkforceScreen extends ConsumerWidget {
  const WorkforceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlassPage(
    appBar: AppBar(title: const Text('AI Workforce'), actions: [IconButton(tooltip: 'Set up an AI agent', onPressed: () => context.go('/setup/agents'), icon: const Icon(Icons.add_circle_outline)), const SizedBox(width: 8)]),
    body: ref.watch(workforceSummaryProvider).when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 36),
        const SizedBox(height: 12),
        const Text('Your team could not be loaded. Check your connection and try again.', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(onPressed: () => ref.invalidate(workforceSummaryProvider), icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')),
      ]))),
      data: (summary) {
        final employees = summary['employees'] as List? ?? const [];
        final pending = summary['pendingApprovals'] ?? 0;
        final failures = summary['recentFailures'] as List? ?? const [];
        return Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 22, 20, 40), children: [
            Text('Meet your team', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 7),
            Text('Your AI workforce is here to take routine work off your hands.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 22),
            LayoutBuilder(builder: (context, constraints) => Wrap(spacing: 12, runSpacing: 12, children: [
              _StatCard(label: 'AI teammates', value: '${employees.length}', icon: Icons.groups_2_outlined, width: (constraints.maxWidth - 12) / 2),
              _StatCard(label: 'Approvals waiting', value: '$pending', icon: Icons.pending_actions_outlined, width: (constraints.maxWidth - 12) / 2),
            ])),
            const SizedBox(height: 30),
            _RecentFailures(failures: failures, employees: employees),
            const SizedBox(height: 26),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Your AI teammates', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Open a teammate to see what they can do.', style: Theme.of(context).textTheme.bodyMedium),
              ])),
              IconButton(tooltip: 'Refresh team', onPressed: () => ref.invalidate(workforceSummaryProvider), icon: const Icon(Icons.refresh_rounded)),
            ]),
            const SizedBox(height: 14),
            if (employees.isEmpty)
              Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30), child: Column(children: [
                Container(width: 58, height: 58, decoration: const BoxDecoration(color: WorkforceTheme.mint, shape: BoxShape.circle), child: const Icon(Icons.hub_outlined, color: WorkforceTheme.forest, size: 28)),
                const SizedBox(height: 14),
                Text('Your team is getting ready', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text('As your AI teammates become available, they will appear here.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
              ])))
            else
              ...employees.map((employee) {
                final name = '${employee['name'] ?? 'AI teammate'}';
                final status = '${employee['status'] ?? 'Unknown'}';
                final route = employee['route'];
                final latestRun = employee['latestRun'] is Map ? Map<String, dynamic>.from(employee['latestRun'] as Map) : null;
                final integrationDisconnected = employee['integration'] == 'disconnected';
                final displayStatus = integrationDisconnected ? 'Setup needed' : _friendlyStatus(status);
                final runStatus = latestRun == null ? null : _friendlyStatus('${latestRun['status'] ?? 'unknown'}');
                final runTime = latestRun?['time'] == null ? null : _relativeTime('${latestRun!['time']}');
                return Padding(padding: const EdgeInsets.only(bottom: 11), child: Card(child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  leading: CircleAvatar(backgroundColor: WorkforceTheme.mint, foregroundColor: WorkforceTheme.forest, child: Text(name.isEmpty ? 'A' : name[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700))),
                  title: Text(name, style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 7, height: 7, decoration: BoxDecoration(color: integrationDisconnected ? Theme.of(context).colorScheme.tertiary : _statusColor(context, status), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(displayStatus, style: Theme.of(context).textTheme.bodyMedium),
                    ]),
                    if (latestRun != null) ...[
                      const SizedBox(height: 4),
                      Text('Latest run: $runStatus${runTime == null ? '' : ' · $runTime'}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                    if (integrationDisconnected) ...[
                      const SizedBox(height: 4),
                      Text('Connect an integration to activate this worker.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.tertiary)),
                    ],
                  ])),
                  trailing: const Icon(Icons.arrow_forward_rounded, size: 18),
                  onTap: route is String && route.isNotEmpty
                      ? () => context.go(route)
                      : () => _showTeammate(context, name, status),
                )));
              }),
          ]),
        ));
      },
    ),
  );
}

class _RecentFailures extends StatelessWidget {
  const _RecentFailures({required this.failures, required this.employees});

  final List failures;
  final List employees;

  @override
  Widget build(BuildContext context) {
    final peopleById = {for (final item in employees) '${item['id']}': item};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Run health', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      if (failures.isEmpty)
        Card(child: ListTile(
          leading: Icon(Icons.check_circle_outline_rounded, color: Theme.of(context).colorScheme.primary),
          title: const Text('No recent failures'),
          subtitle: const Text('Your team has no failed runs to review.'),
        ))
      else
        Card(child: Column(children: [
          for (final failure in failures.take(5))
            Builder(builder: (context) {
              final data = Map<String, dynamic>.from(failure as Map);
              final employee = peopleById['${data['agentId']}'];
              final name = '${employee?['name'] ?? 'AI worker'}';
              final route = employee?['route'];
              final error = _friendlyFailure('${data['error'] ?? 'Run failed'}');
              final time = data['time'] == null ? 'recently' : _relativeTime('${data['time']}');
              return ListTile(
                leading: Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.error),
                title: Text(name),
                subtitle: Text('$error · $time', maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: route is String ? const Icon(Icons.open_in_new_rounded, size: 18) : null,
                onTap: route is String ? () => context.go(route) : null,
              );
            }),
        ])),
    ]);
  }
}

Future<void> _showTeammate(BuildContext context, String name, String status) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: Text('$name is currently $status. There is no dedicated control screen for this teammate yet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          if (name.toLowerCase().contains('account'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/agents/accounts'); }, child: const Text('Open agent')),
          if (name.toLowerCase().contains('tender'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/tenders'); }, child: const Text('Open agent')),
          if (name.toLowerCase().contains('whatsapp'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/agents/whatsapp'); }, child: const Text('Open agent')),
          if (name.toLowerCase().contains('email'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/agents/email'); }, child: const Text('Open agent')),
          if (name.toLowerCase().contains('voice'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/agents/voice'); }, child: const Text('Open agent')),
          if (name.toLowerCase().contains('business assistant'))
            TextButton(onPressed: () { Navigator.pop(context); context.go('/agents/business-assistant'); }, child: const Text('Open agent')),
        ],
      ),
    );

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.width});
  final String label;
  final String value;
  final IconData icon;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(width: width, child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: WorkforceTheme.mint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: WorkforceTheme.forest, size: 21)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: Theme.of(context).textTheme.titleLarge),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
    ])),
  ]))));
}

Color _statusColor(BuildContext context, String status) {
  switch (status.toLowerCase()) {
    case 'active':
    case 'succeeded':
      return Theme.of(context).colorScheme.primary;
    case 'failed':
    case 'error':
      return Theme.of(context).colorScheme.error;
    case 'paused':
    case 'pending':
      return Theme.of(context).colorScheme.tertiary;
    default:
      return Theme.of(context).colorScheme.outline;
  }
}

String _friendlyStatus(String status) {
  switch (status.toLowerCase()) {
    case 'active': return 'Ready';
    case 'succeeded': return 'Completed';
    case 'failed': return 'Failed';
    case 'paused': return 'Paused';
    case 'pending': return 'Waiting';
    case 'started': return 'Running';
    default: return status.replaceAll('_', ' ');
  }
}

String _friendlyFailure(String error) {
  switch (error.toUpperCase()) {
    case 'AI_PROVIDER_UNAVAILABLE': return 'AI service is temporarily unavailable';
    case 'AI_PROVIDER_NOT_CONFIGURED': return 'AI service needs to be connected';
    case 'INTERNAL_ERROR': return 'The run stopped unexpectedly';
    default: return error.replaceAll('_', ' ');
  }
}

String _relativeTime(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  if (date == null) return 'time unavailable';
  final difference = DateTime.now().difference(date);
  if (difference.isNegative || difference.inMinutes < 1) return 'just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
  if (difference.inHours < 24) return '${difference.inHours}h ago';
  if (difference.inDays < 7) return '${difference.inDays}d ago';
  return '${date.day}/${date.month}/${date.year}';
}

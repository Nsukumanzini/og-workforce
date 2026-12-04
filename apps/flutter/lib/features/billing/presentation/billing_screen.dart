import '../../../app/theme/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../billing_providers.dart';
import '../data/billing_models.dart';

class BillingScreen extends ConsumerWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(billingStatusProvider);
    final plans = ref.watch(billingPlansProvider);
    return GlassPage(
      appBar: AppBar(title: const Text('Plan & Billing')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(billingStatusProvider);
          ref.invalidate(billingPlansProvider);
          await ref.read(billingStatusProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            status.when(
              loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              error: (error, _) => _ErrorState(message: '$error', onRetry: () => ref.invalidate(billingStatusProvider)),
              data: (value) => _StatusContent(status: value),
            ),
            const SizedBox(height: 24),
            Text('Available plans', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            plans.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => _ErrorState(message: '$error', onRetry: () => ref.invalidate(billingPlansProvider)),
            data: (items) => Column(children: items.where((plan) => plan.active).map((plan) => _PlanCard(plan, onSelected: () => _showPlanDetails(context, plan))).toList()),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusContent extends StatelessWidget {
  const _StatusContent({required this.status});

  final BillingStatus status;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current plan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(status.plan.name.isEmpty ? 'No active plan' : status.plan.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Subscription: ${_label(status.subscriptionState)}'),
            const SizedBox(height: 4),
            Text(status.trialActive ? 'Trial active${status.trialEnd == null ? '' : ' until ${_date(status.trialEnd!)}'}' : status.trialEnd != null && status.trialEnd!.isBefore(DateTime.now()) ? 'Trial expired' : 'No active trial'),
          ]))),
          const SizedBox(height: 20),
          Text('Usage', style: Theme.of(context).textTheme.titleLarge),
          Card(child: Column(children: status.metrics.map((metric) => _UsageRow(metric: metric)).toList())),
          const SizedBox(height: 20),
          Text('AI usage by worker', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Activity recorded for this month', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          if (status.aiUsageByAgent.isEmpty)
            const Card(child: ListTile(leading: Icon(Icons.insights_outlined), title: Text('No AI activity yet'), subtitle: Text('Requests will appear here as your workers run.')))
          else
            Card(child: Column(children: status.aiUsageByAgent.map((usage) => _AgentUsageRow(usage: usage)).toList())),
          const SizedBox(height: 20),
          Text('Included features', style: Theme.of(context).textTheme.titleLarge),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Wrap(spacing: 10, runSpacing: 10, children: status.plan.features.map((feature) => Chip(label: Text(_label(feature)))).toList()))),
          const SizedBox(height: 20),
          Card(color: Theme.of(context).colorScheme.surfaceContainerHighest, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(status.providerMessage, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('Plan and usage tracking are available. Online subscription payments will be connected during final integration.'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(context: context, builder: (context) => AlertDialog(
                title: const Text('Payments are not connected yet'),
                content: const Text('You can review your plan and usage here. Online checkout will be available after a payment provider is connected.'),
                actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))],
              )),
              icon: const Icon(Icons.info_outline_rounded),
              label: const Text('Payment setup details'),
            ),
          ]))),
        ],
      );
}

class _AgentUsageRow extends StatelessWidget {
  const _AgentUsageRow({required this.usage});

  final AiAgentUsage usage;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.smart_toy_outlined),
      title: Text(_label(usage.agent)),
      subtitle: Text('${usage.inputTokens} in · ${usage.outputTokens} out tokens'),
      trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${usage.requests}', style: Theme.of(context).textTheme.titleSmall),
        Text('requests', style: Theme.of(context).textTheme.labelSmall),
      ]),
      dense: true,
    );
  }
}

class _UsageRow extends StatelessWidget {
  const _UsageRow({required this.metric});

  final UsageMetric metric;

  @override
  Widget build(BuildContext context) {
    final progress = metric.limit == null || metric.limit == 0 ? null : (metric.value / metric.limit!).clamp(0, 1).toDouble();
    final amount = metric.limit == null ? '${metric.value}' : '${metric.value} / ${metric.limit}';
    return ListTile(
      title: Text(_label(metric.key)),
      subtitle: progress == null ? null : Padding(padding: const EdgeInsets.only(top: 8), child: LinearProgressIndicator(value: progress)),
      trailing: Text(amount),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan, {required this.onSelected});

  final BillingPlan plan;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final price = plan.monthlyPrice == null ? null : '${plan.currency} ${plan.monthlyPrice} / month';
    return Card(clipBehavior: Clip.antiAlias, child: InkWell(onTap: onSelected, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(plan.name, style: Theme.of(context).textTheme.titleMedium)),
        const Icon(Icons.open_in_new_rounded, size: 18),
      ]),
      if (plan.description != null) ...[const SizedBox(height: 4), Text(plan.description!)],
      if (price != null) ...[const SizedBox(height: 4), Text(price)],
      const SizedBox(height: 8),
      ...plan.features.take(4).map((feature) => Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('• ${_label(feature)}'))),
    ]))));
  }
}

Future<void> _showPlanDetails(BuildContext context, BillingPlan plan) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(plan.name),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (plan.description != null) Text(plan.description!),
      if (plan.monthlyPrice != null) ...[
        const SizedBox(height: 12),
        Text('${plan.currency} ${plan.monthlyPrice} per month', style: Theme.of(context).textTheme.titleMedium),
      ],
      const SizedBox(height: 14),
      const Text('Included'),
      const SizedBox(height: 6),
      ...plan.features.map((feature) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• ${_label(feature)}'))),
      if (plan.limits.isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text('Usage limits'),
        const SizedBox(height: 6),
        ...plan.limits.entries.map((entry) => Text('${_label(entry.key)}: ${entry.value}')),
      ],
      const SizedBox(height: 14),
      Text('Online plan changes are not available while the payment provider is disconnected.', style: Theme.of(context).textTheme.bodySmall),
    ])),
    actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
  ),
);

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(message), const SizedBox(height: 8), TextButton(onPressed: onRetry, child: const Text('Retry'))])));
}

String _label(String value) => value.split('_').map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}').join(' ');
String _date(DateTime value) => '${value.day.toString().padLeft(2, '0')} ${_month(value.month)} ${value.year}';
String _month(int value) => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][value - 1];

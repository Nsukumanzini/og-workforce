import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme/glass.dart';
import '../../agents/data/business_assistant_repository.dart';
import '../../agents/presentation/business_assistant_screen.dart';

class GuestScreen extends StatefulWidget {
  const GuestScreen({super.key});

  @override
  State<GuestScreen> createState() => _GuestScreenState();
}

class _GuestScreenState extends State<GuestScreen> {
  final _assistant = _DemoAssistant();
  int _selected = 0;

  @override
  Widget build(BuildContext context) => GlassPage(
    appBar: AppBar(
      title: const Text('Guest workspace'),
      actions: [
        TextButton(
          onPressed: () => context.go('/sign-in'),
          child: const Text('Exit guest'),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (index, label) in [
                'Overview',
                'Assistant',
                'Inbox',
              ].indexed)
                ChoiceChip(
                  label: Text(label),
                  selected: _selected == index,
                  onSelected: (_) => setState(() => _selected = index),
                ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selected,
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GlassPanel(
                    accent: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const GlassMark(size: 48),
                        const SizedBox(height: 14),
                        Text(
                          'Explore OG Workforce',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'You’re using sample data. Try a conversation or open a customer message.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _tile(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Business Assistant',
                    subtitle: 'Try asking about business hours',
                    onTap: () => setState(() => _selected = 1),
                  ),
                  _tile(
                    icon: Icons.inbox_outlined,
                    title: 'Unified Inbox',
                    subtitle: 'View a sample customer conversation',
                    onTap: () => setState(() => _selected = 2),
                  ),
                ],
              ),
              ProviderScope(
                overrides: [
                  businessAssistantRepositoryProvider.overrideWithValue(
                    _assistant,
                  ),
                ],
                child: const BusinessAssistantScreen(),
              ),
              const _GuestInbox(),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GuestInbox extends StatelessWidget {
  const _GuestInbox();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text('Unified Inbox', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12),
      Card(
        child: ExpansionTile(
          leading: const GlassMark(icon: Icons.chat_bubble_outline),
          title: const Text('Casey Morgan'),
          subtitle: const Text('Order enquiry'),
          childrenPadding: const EdgeInsets.all(12),
          children: const [
            GlassMessage(
              author: 'Casey Morgan',
              content: 'Hi, when will my order be ready for collection?',
              outgoing: false,
            ),
            SizedBox(height: 10),
            GlassMessage(
              author: 'Sample workspace',
              content: 'Your order will be ready tomorrow at 10 am.',
              outgoing: true,
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _tile({
  required IconData icon,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) => Card(
  child: ListTile(
    leading: GlassMark(icon: icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  ),
);

class _DemoAssistant implements BusinessAssistantRepository {
  final _sessions = <AssistantSession>[];
  final _messages = <String, List<AssistantMessage>>{};

  @override
  Future<List<AssistantSession>> listSessions() async => List.of(_sessions);

  @override
  Future<AssistantSession> createSession() async {
    final number = _sessions.length + 1;
    final session = AssistantSession(
      'guest-$number',
      'Sample conversation $number',
    );
    _sessions.insert(0, session);
    _messages[session.id] = [];
    return session;
  }

  @override
  Future<List<AssistantMessage>> messages(String id) async =>
      List.of(_messages[id]!);

  @override
  Future<AssistantMessage> send(String id, String text) async {
    final question = text.toLowerCase();
    final reply = AssistantMessage(
      role: 'assistant',
      content: question.contains('hours') || question.contains('open')
          ? 'The sample business is open Monday to Friday, 9 am to 5 pm.'
          : 'This is a sample reply. Try asking “What are your business hours?”',
      sources: const [AssistantSource('sample', 'Guest workspace sample')],
    );
    _messages[id]!.addAll([
      AssistantMessage(role: 'user', content: text),
      reply,
    ]);
    return reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

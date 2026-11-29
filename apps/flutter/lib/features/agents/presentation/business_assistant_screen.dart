import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme/glass.dart';
import '../../../core/errors/app_failure.dart';
import '../data/business_assistant_repository.dart';

class BusinessAssistantScreen extends ConsumerStatefulWidget {
  const BusinessAssistantScreen({super.key});

  @override
  ConsumerState<BusinessAssistantScreen> createState() =>
      _BusinessAssistantScreenState();
}

class _BusinessAssistantScreenState
    extends ConsumerState<BusinessAssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  AssistantSession? _session;
  List<AssistantSession> _sessions = [];
  List<AssistantMessage> _messages = [];
  bool _loading = true;
  bool _sending = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final repository = ref.read(businessAssistantRepositoryProvider);
      final sessions = await repository.listSessions();
      final session = sessions.firstOrNull;
      final messages = session == null
          ? <AssistantMessage>[]
          : await repository.messages(session.id);
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _session = session;
        _messages = messages;
        _loading = false;
        _loadFailed = false;
      });
      _scrollToLatest();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _select(AssistantSession session) async {
    setState(() => _loading = true);
    try {
      final messages = await ref
          .read(businessAssistantRepositoryProvider)
          .messages(session.id);
      if (!mounted) return;
      setState(() {
        _session = session;
        _messages = messages;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the conversation.')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _scrollToLatest();
      }
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _loading || _sending || _loadFailed) return;
    setState(() => _sending = true);
    final previousMessages = _messages;
    try {
      final repository = ref.read(businessAssistantRepositoryProvider);
      final session = _session ?? await repository.createSession();
      if (!mounted) return;
      setState(() {
        if (_session == null) _sessions = [session, ..._sessions];
        _session = session;
        _input.clear();
        _messages = [
          ..._messages,
          AssistantMessage(role: 'user', content: text),
        ];
      });
      _scrollToLatest();
      final answer = await repository.send(session.id, text);
      if (!mounted) return;
      setState(() => _messages = [..._messages, answer]);
    } catch (error) {
      if (!mounted) return;
      _messages = previousMessages;
      if (_input.text.isEmpty) _input.text = text;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is AppFailure
                ? error.message
                : 'Could not send the message. Try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToLatest();
      }
    }
  }

  @override
  Widget build(BuildContext context) => GlassPage(
    appBar: AppBar(
      title: const Text('Business Assistant'),
      actions: [
        if (_sessions.isNotEmpty)
          PopupMenuButton<AssistantSession>(
            icon: const Icon(Icons.history),
            tooltip: 'Conversation history',
            enabled: !_loading && !_sending,
            onSelected: _select,
            itemBuilder: (context) => [
              for (final session in _sessions)
                PopupMenuItem(value: session, child: Text(session.title)),
            ],
          ),
        IconButton(
          tooltip: 'New conversation',
          icon: const Icon(Icons.add),
          onPressed: _loading || _sending || _loadFailed
              ? null
              : () {
                  setState(() {
                    _session = null;
                    _messages = [];
                    _input.clear();
                  });
                },
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Column(
          children: [
            Expanded(child: _conversation()),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: GlassPanel(
                blur: true,
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        enabled: !_loading && !_loadFailed && !_sending,
                        maxLines: 4,
                        minLines: 1,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Ask about your business…',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: IconButton.filled(
                        onPressed: _loading || _sending || _loadFailed
                            ? null
                            : _send,
                        tooltip: 'Send message',
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _conversation() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Loading conversation',
        ),
      );
    }
    if (_loadFailed) {
      return GlassEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load the conversation',
        action: OutlinedButton(
          onPressed: () {
            setState(() => _loading = true);
            _load();
          },
          child: const Text('Try again'),
        ),
      );
    }
    if (_messages.isEmpty && !_sending) {
      return const GlassEmptyState(
        icon: Icons.auto_awesome_outlined,
        title: 'What can I help with?',
        description:
            'Ask about your products, policies, or workspace documents.',
      );
    }
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        for (final message in _messages)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassMessage(
              author: message.role == 'user' ? 'You' : 'Business Assistant',
              content: message.content,
              outgoing: message.role == 'user',
              details: message.sources.map((source) => source.label).toList(),
            ),
          ),
        if (_sending)
          const LinearProgressIndicator(
            semanticsLabel: 'Waiting for the assistant',
          ),
      ],
    );
  }
}

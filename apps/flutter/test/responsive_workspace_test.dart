import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:og_workforce_ai/app/app.dart';
import 'package:og_workforce_ai/app/app_providers.dart';
import 'package:og_workforce_ai/features/auth/domain/app_user.dart';
import 'package:og_workforce_ai/features/agents/data/business_assistant_repository.dart';
import 'package:og_workforce_ai/features/workspace/domain/workspace.dart';

class _SignedIn extends AuthController {
  @override
  Future<AuthState> build() async => const AuthState.signedIn(
    AppUser(id: 'user', email: 'demo@example.test', displayName: 'Demo User'),
  );
}

class _Workspace extends WorkspaceController {
  @override
  Future<Workspace?> build() async => const Workspace(
    id: 'workspace',
    name: 'Demo Workspace',
    role: 'owner',
    onboardingComplete: true,
  );
}

class _Assistant implements BusinessAssistantRepository {
  @override
  Future<List<AssistantSession>> listSessions() async => [];

  @override
  Future<AssistantSession> createSession() async =>
      const AssistantSession('new-session', 'New conversation');

  @override
  Future<AssistantMessage> send(String sessionId, String text) async =>
      const AssistantMessage(
        role: 'assistant',
        content: 'Here is your policy.',
        sources: [AssistantSource('document', 'Returns policy')],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final size in [const Size(320, 660), const Size(1440, 900)]) {
    testWidgets('workspace navigation at ${size.width}px', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_SignedIn.new),
            workspaceControllerProvider.overrideWith(_Workspace.new),
            businessAssistantRepositoryProvider.overrideWithValue(_Assistant()),
          ],
          child: const WorkforceApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your AI workspace'), findsOneWidget);

      if (size.width < 960) {
        await tester.tap(find.text('Menu'));
        await tester.pumpAndSettle();
      }
      final settingsTiles = find.widgetWithText(ListTile, 'Settings');
      final settings = size.width < 960
          ? find.descendant(of: find.byType(Drawer), matching: settingsTiles)
          : settingsTiles.hitTestable().first;
      if (size.width < 960) {
        final drawerScroll = find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          settings,
          140,
          scrollable: drawerScroll,
        );
      } else {
        await tester.ensureVisible(settings);
      }
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(find.text('Demo User'), findsOneWidget);
      if (size.width < 960) {
        await tester.tap(find.text('Assistant'));
      } else {
        await tester.tap(find.widgetWithText(ListTile, 'Business Assistant'));
      }
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'What is our return policy?',
      );
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
      expect(find.text('What is our return policy?'), findsOneWidget);
      expect(find.text('Here is your policy.'), findsOneWidget);
      expect(find.text('Returns policy'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('guest can explore with sample data and exit to sign-in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: WorkforceApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Guest workspace'), findsOneWidget);

    await tester.tap(find.text('Assistant'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'What are your business hours?',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(
      find.text('The sample business is open Monday to Friday, 9 am to 5 pm.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Casey Morgan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hi, when will my order be ready for collection?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Exit guest'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome and sign-in fit a small screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: WorkforceApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/features/auth/login_input.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'support/app.dart';

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) =>
    tester.enterText(_key(key), text);

String? _error(WidgetTester tester) {
  final error = find.byKey(const Key('login.error'));
  return error.evaluate().isEmpty ? null : tester.widget<Text>(error).data;
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).controller!.text;

void main() {
  group('input', () {
    test('a server address loses spaces, https://, its path and capitals', () {
      expect(
        normaliseServer(' https://Chat.Oxisoft.net/ '),
        'chat.oxisoft.net',
      );
      expect(
        normaliseServer('HTTPS://app.element.io/#/login'),
        'app.element.io',
      );
      expect(normaliseServer('matrix. org'), 'matrix.org');
      expect(
        normaliseServer('http://localhost:8008/'),
        'http://localhost:8008',
      );
      expect(serverLabel('http://localhost:8008'), 'localhost:8008');
      expect(
        hostOf('https://matrix-client.matrix.org'),
        'matrix-client.matrix.org',
      );
      expect(hostOf('http://localhost:8008'), 'localhost:8008');
    });

    test('a full user ID is split into username and server', () {
      expect(splitUserId('@alex:Chat.Oxisoft.net'), (
        username: 'alex',
        server: 'chat.oxisoft.net',
      ));
      expect(splitUserId('alex:matrix.org'), isNull);
      expect(splitUserId('alex:matrix.org', needsAt: false), (
        username: 'alex',
        server: 'matrix.org',
      ));
      expect(splitUserId('@alex'), isNull);
      expect(splitUserId('@alex:'), isNull);
      expect(splitUserId('matrix.org'), isNull);
    });

    test('a username is checked before the password is asked', () {
      expect(usernameProblem('alex.k_9=+/-'), isNull);
      expect(usernameProblem('Alex'), isNull);
      expect(usernameProblem(''), 'Enter your username.');
      expect(usernameProblem('al ex'), 'A username has no spaces.');
      expect(usernameProblem('alex@example.com'), contains('email'));
      expect(usernameProblem('aléx'), contains('only letters'));
    });
  });

  group('server step', () {
    testWidgets('a server that does not answer is told and the step stays', (
      tester,
    ) async {
      final factory = FakeMatrixClientFactory()
        ..servers['nowhere.example'] = const ServerCheck(
          reach: ServerReach.unreachable,
        );
      await pumpApp(tester, factory);
      expect(find.text('Step 1 of 3'), findsOneWidget);

      await _enter(tester, 'login.server', 'nowhere.example');
      await _tap(tester, 'login.next');

      expect(
        _error(tester),
        'Can’t reach nowhere.example. Check the address and your connection.',
      );
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(_key('login.username'), findsNothing);
    });

    testWidgets('a server that is not a Matrix server is told', (tester) async {
      final factory = FakeMatrixClientFactory()
        ..servers['example.com'] = const ServerCheck(
          reach: ServerReach.notMatrix,
        );
      await pumpApp(tester, factory);

      await _enter(tester, 'login.server', 'example.com');
      await _tap(tester, 'login.next');

      expect(
        _error(tester),
        'example.com answers, but it isn’t a Matrix server. Check the address.',
      );
      expect(_key('login.username'), findsNothing);
    });

    testWidgets('an address that is not one is told', (tester) async {
      final factory = FakeMatrixClientFactory()
        ..servers['not:a:server'] = const ServerCheck(
          reach: ServerReach.invalidAddress,
        );
      await pumpApp(tester, factory);

      await _enter(tester, 'login.server', 'not:a:server');
      await _tap(tester, 'login.next');
      expect(
        _error(tester),
        startsWith('“not:a:server” isn’t a server address.'),
      );

      await _enter(tester, 'login.server', '   ');
      await _tap(tester, 'login.next');
      expect(_error(tester), 'Enter your server’s address, e.g. matrix.org.');
      expect(factory.checkedServers, ['not:a:server']);
    });

    testWidgets('a server without password sign-in says so', (tester) async {
      final factory = FakeMatrixClientFactory()
        ..servers['sso.example'] = const ServerCheck(
          reach: ServerReach.matrix,
          homeserverUrl: 'https://matrix.sso.example',
          ssoLogin: true,
          oauthLogin: true,
        )
        ..servers['locked.example'] = const ServerCheck(
          reach: ServerReach.matrix,
          homeserverUrl: 'https://locked.example',
        );
      await pumpApp(tester, factory);

      await _enter(tester, 'login.server', 'sso.example');
      await _tap(tester, 'login.next');
      expect(
        _error(tester),
        'sso.example signs in only through its own web page (single sign-on). '
        'OxiTalk can’t sign in that way yet.',
      );
      expect(_key('login.username'), findsNothing);

      await _enter(tester, 'login.server', 'locked.example');
      await _tap(tester, 'login.next');
      expect(
        _error(tester),
        'locked.example doesn’t offer signing in with a password.',
      );
    });

    testWidgets('the check shows it is busy, then the server it found', (
      tester,
    ) async {
      final gate = Completer<void>();
      final factory = FakeMatrixClientFactory()
        ..serverCheckGate = gate
        ..servers['matrix.org'] = const ServerCheck.password(
          'https://matrix-client.matrix.org',
        );
      await pumpApp(tester, factory);

      await _enter(tester, 'login.server', ' HTTPS://Matrix.org/ ');
      await tester.tap(_key('login.next'));
      await tester.pump();
      expect(_key('login.checking'), findsOneWidget);
      expect(find.text('Checking matrix.org…'), findsOneWidget);
      expect(tester.widget<FilledButton>(_key('login.next')).onPressed, isNull);

      gate.complete();
      await tester.pumpAndSettle();
      expect(factory.checkedServers, ['matrix.org']);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(_key('login.checking'), findsNothing);
      expect(
        find.descendant(
          of: _key('login.resolved'),
          matching: find.text('matrix.org'),
        ),
        findsOneWidget,
      );
      expect(find.text('via matrix-client.matrix.org'), findsOneWidget);
    });

    testWidgets('a full user ID as the server fills in the username', (
      tester,
    ) async {
      final factory = FakeMatrixClientFactory(
        rooms: const [Room(id: '!t:x', name: 'Team')],
      );
      await pumpApp(tester, factory);

      await _enter(tester, 'login.server', '@alex:Chat.Oxisoft.net');
      await _tap(tester, 'login.next');

      expect(factory.checkedServers, ['chat.oxisoft.net']);
      expect(find.text('chat.oxisoft.net'), findsOneWidget);
      expect(_text(tester, 'login.username'), 'alex');

      await _tap(tester, 'login.next');
      await _enter(tester, 'login.password', 'secret');
      await _tap(tester, 'login.submit');
      expect(factory.lastLoginServer, 'chat.oxisoft.net');
      expect(factory.lastLogin?.userId, '@alex:chat.oxisoft.net');
    });
  });

  group('username step', () {
    testWidgets('a username is checked here', (tester) async {
      await pumpApp(tester, FakeMatrixClientFactory());
      await _tap(tester, 'login.next');

      await _tap(tester, 'login.next');
      expect(_error(tester), 'Enter your username.');
      await _enter(tester, 'login.username', 'alex@example.com');
      await _tap(tester, 'login.next');
      expect(
        _error(tester),
        'Enter your Matrix username, not an email address.',
      );
      expect(_key('login.password'), findsNothing);

      // A leading @ is dropped, and so is the server when it is this one.
      await _enter(tester, 'login.username', '@alex:matrix.org');
      await _tap(tester, 'login.next');
      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(_text(tester, 'login.username'), 'alex');
    });

    testWidgets('a user ID on another server offers to switch to it', (
      tester,
    ) async {
      final factory = FakeMatrixClientFactory();
      await pumpApp(tester, factory);
      await _tap(tester, 'login.next');

      await _enter(tester, 'login.username', '@bob:Chat.Oxisoft.net');
      await _tap(tester, 'login.next');
      expect(_key('login.otherServer'), findsOneWidget);
      expect(
        find.text(
          '@bob:chat.oxisoft.net is on chat.oxisoft.net, not on matrix.org. '
          'Sign in on chat.oxisoft.net instead?',
        ),
        findsOneWidget,
      );
      expect(_key('login.password'), findsNothing);

      await _tap(tester, 'login.switchServer');
      expect(factory.checkedServers, ['matrix.org', 'chat.oxisoft.net']);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(_text(tester, 'login.username'), 'bob');
      expect(
        find.descendant(
          of: _key('login.resolved'),
          matching: find.text('chat.oxisoft.net'),
        ),
        findsOneWidget,
      );
    });
  });

  group('password step', () {
    testWidgets('back goes one step at a time and keeps what was typed', (
      tester,
    ) async {
      final factory = FakeMatrixClientFactory();
      await pumpApp(tester, factory);
      await _enter(tester, 'login.server', 'chat.oxisoft.net');
      await _tap(tester, 'login.next');
      await _enter(tester, 'login.username', 'alex');
      await _tap(tester, 'login.next');
      await _enter(tester, 'login.password', 'typed');

      await _tap(tester, 'login.back');
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(_text(tester, 'login.username'), 'alex');
      await _tap(tester, 'login.back');
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(_text(tester, 'login.server'), 'chat.oxisoft.net');
      expect(_key('login.back'), findsNothing);

      // The same server isn't checked again.
      await _tap(tester, 'login.next');
      await _tap(tester, 'login.next');
      expect(_text(tester, 'login.password'), 'typed');
      expect(factory.checkedServers, ['chat.oxisoft.net']);
    });

    testWidgets('a wrong password is told on the password step', (
      tester,
    ) async {
      final factory = FakeMatrixClientFactory();
      await pumpApp(tester, factory);
      await signIn(tester, username: 'alice', password: 'wrong');

      expect(_error(tester), 'Wrong username or password.');
      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(_text(tester, 'login.username'), 'alice');
      expect(factory.lastLogin, isNull);

      await _enter(tester, 'login.password', 'secret');
      await _tap(tester, 'login.submit');
      expect(factory.lastLogin?.userId, '@alice:matrix.org');
      expect(find.text('No chats yet'), findsOneWidget);
    });

    testWidgets('Enter goes to the next step and signs in', (tester) async {
      final factory = FakeMatrixClientFactory();
      await pumpApp(tester, factory);

      await tester.showKeyboard(_key('login.server'));
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 3'), findsOneWidget);

      await _enter(tester, 'login.username', 'alice');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 3'), findsOneWidget);

      await _enter(tester, 'login.password', 'secret');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(factory.lastLogin?.userId, '@alice:matrix.org');
    });

    testWidgets('an empty password is not sent', (tester) async {
      final factory = FakeMatrixClientFactory();
      await pumpApp(tester, factory);
      await signIn(tester, username: 'alice', password: '');
      expect(_error(tester), 'Enter your password.');
      expect(factory.lastLoginServer, isNull);
    });
  });

  testWidgets('every field is a labelled text field for screen readers and '
      'autofill', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, FakeMatrixClientFactory());

    void expectField(String id, String label) {
      expect(find.bySemanticsIdentifier(id), findsOneWidget, reason: id);
      // One node: Android's EditText with its resource ID and label (then the hint).
      final node = tester.getSemantics(_key(id));
      expect(node, isSemantics(identifier: id, isTextField: true), reason: id);
      expect(node.label, startsWith(label), reason: id);
    }

    expectField('login.server', 'Server address');
    await _tap(tester, 'login.next');
    expectField('login.username', 'Username');
    expect(tester.widget<TextField>(_key('login.username')).autofillHints, [
      AutofillHints.username,
    ]);
    await _enter(tester, 'login.username', 'alice');
    await _tap(tester, 'login.next');
    // The username stays, read-only, next to the password: autofill sees the pair.
    expectField('login.username', 'Username');
    expectField('login.password', 'Password');
    expect(tester.widget<TextField>(_key('login.username')).readOnly, isTrue);
    expect(tester.widget<TextField>(_key('login.password')).autofillHints, [
      AutofillHints.password,
    ]);
    semantics.dispose();
  });
}

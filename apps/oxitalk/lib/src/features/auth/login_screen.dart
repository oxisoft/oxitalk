// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../matrix/api/matrix.dart';
import 'login_input.dart';

/// The steps of signing in, in order.
enum LoginStep { server, username, password }

/// Signing in, one step at a time: the server (checked before going on), the username, then
/// the password. Each step keeps what was typed when going back.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.adding = false, super.key});

  /// Adding one more account: the form can be cancelled.
  final bool adding;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final _server = TextEditingController(
    text: ref.read(defaultServerProvider),
  );
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _serverFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  var _step = LoginStep.server;
  var _busy = false;
  String? _error;

  /// The server as checked, and what the check found: a Matrix server with password
  /// sign-in, once the first step is done.
  String? _checkedServer;
  ServerCheck? _check;

  /// A full user ID typed as the username, on another server than [_checkedServer].
  UserIdParts? _otherServer;

  @override
  void dispose() {
    _server.dispose();
    _username.dispose();
    _password.dispose();
    _serverFocus.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _goTo(LoginStep step) {
    setState(() {
      _step = step;
      _error = null;
      _otherServer = null;
    });
    final focus = switch (step) {
      LoginStep.server => _serverFocus,
      LoginStep.username => _usernameFocus,
      LoginStep.password => _passwordFocus,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  void _back() {
    if (_busy) return;
    switch (_step) {
      case LoginStep.server:
        break;
      case LoginStep.username:
        _goTo(LoginStep.server);
      case LoginStep.password:
        _goTo(LoginStep.username);
    }
  }

  /// Step 1: the server, looked up and checked.
  Future<void> _checkServer() async {
    if (_busy) return;
    var input = _server.text;
    // A full user ID gives the username too.
    if (splitUserId(input) case final id?) {
      _username.text = id.username;
      input = id.server;
    }
    final server = normaliseServer(input);
    _server.text = server;
    if (server.isEmpty) {
      setState(() => _error = 'Enter your server’s address, e.g. matrix.org.');
      return;
    }
    if (server == _checkedServer && _check != null) {
      _goTo(LoginStep.username);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final ServerCheck check;
    try {
      check = await ref.read(clientFactoryProvider).checkServer(server);
    } on MatrixFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = loginError(failure);
        });
      }
      return;
    }
    if (!mounted) return;
    final problem = serverProblem(server, check);
    setState(() {
      _busy = false;
      _error = problem;
      if (problem == null) {
        _checkedServer = server;
        _check = check;
      }
    });
    if (problem == null) _goTo(LoginStep.username);
  }

  /// Step 2: the username, checked here only.
  void _checkUsername() {
    if (_busy) return;
    var username = _username.text.trim();
    if (splitUserId(username, needsAt: false) case final id?) {
      if (id.server != _checkedServer) {
        setState(() {
          _error = null;
          _otherServer = id;
        });
        return;
      }
      username = id.username;
    } else if (username.startsWith('@')) {
      username = username.substring(1);
    }
    _username.text = username;
    if (usernameProblem(username) case final problem?) {
      setState(() {
        _error = problem;
        _otherServer = null;
      });
      return;
    }
    _goTo(LoginStep.password);
  }

  /// The user ID typed in step 2 is on another server: check that one, keeping the username.
  Future<void> _switchServer(UserIdParts id) async {
    _server.text = id.server;
    _username.text = id.username;
    setState(() {
      _step = LoginStep.server;
      _otherServer = null;
    });
    await _checkServer();
  }

  /// Step 3: the password, and signing in.
  Future<void> _login() async {
    if (_busy) return;
    final server = _checkedServer;
    if (server == null) return _goTo(LoginStep.server);
    if (_password.text.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountsProvider.notifier)
          .login(
            server: server,
            username: _username.text.trim(),
            password: _password.text,
          );
    } on MatrixFailure catch (failure) {
      if (mounted) setState(() => _error = loginError(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _next() => switch (_step) {
    LoginStep.server => _checkServer(),
    LoginStep.username => _checkUsername(),
    LoginStep.password => _login(),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final checked = _checkedServer;
    return PopScope(
      canPop: _step == LoginStep.server,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: widget.adding
            ? AppBar(
                leading: CloseButton(
                  key: const Key('login.cancel'),
                  onPressed: () => context.go(
                    homeLocation(
                      ref.read(uiPrefsProvider),
                      ref.read(activeAccountProvider),
                    ),
                  ),
                ),
              )
            : null,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.forum_rounded, size: 72, color: scheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      'OxiTalk',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.adding
                          ? 'Add another Matrix account'
                          : 'Sign in with your Matrix account',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    if (!widget.adding && _step == LoginStep.server)
                      for (final userId
                          in ref.watch(accountsProvider).value?.unopened ??
                              const <String>[])
                        _UnopenedNotice(
                          userId: userId,
                          onRetry: () => ref.invalidate(accountsProvider),
                        ),
                    _StepTitle(step: _step),
                    const SizedBox(height: 12),
                    if (_step != LoginStep.server && checked != null) ...[
                      _ResolvedServer(server: checked, check: _check),
                      const SizedBox(height: 12),
                    ],
                    ..._fields(),
                    if (_busy && _step == LoginStep.server) ...[
                      const SizedBox(height: 12),
                      Row(
                        key: const Key('login.checking'),
                        children: [
                          const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Checking ${serverLabel(_server.text)}…',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_error case final error?) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          key: const Key('login.error'),
                          style: TextStyle(color: scheme.error),
                        ),
                      ),
                    ],
                    if (_otherServer case final other?) ...[
                      const SizedBox(height: 12),
                      _OtherServerNotice(
                        id: other,
                        current: serverLabel(checked ?? ''),
                        onSwitch: () => _switchServer(other),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buttons(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => switch (_step) {
    LoginStep.server => [
      _LabelledField(
        id: 'login.server',
        child: TextField(
          key: const Key('login.server'),
          controller: _server,
          focusNode: _serverFocus,
          enabled: !_busy,
          decoration: const InputDecoration(
            labelText: 'Server address',
            hintText: 'e.g. chat.example.com',
            helperText: 'Or your full Matrix ID, like @you:matrix.org',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _checkServer(),
        ),
      ),
    ],
    LoginStep.username || LoginStep.password => [
      _LabelledField(
        id: 'login.username',
        child: TextField(
          key: const Key('login.username'),
          controller: _username,
          focusNode: _usernameFocus,
          // Kept on the password step, read-only, so autofill sees the pair.
          readOnly: _step == LoginStep.password,
          decoration: const InputDecoration(
            labelText: 'Username',
            hintText: 'e.g. alex',
            border: OutlineInputBorder(),
          ),
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_otherServer != null) setState(() => _otherServer = null);
          },
          onSubmitted: (_) => _step == LoginStep.username
              ? _checkUsername()
              : _passwordFocus.requestFocus(),
        ),
      ),
      if (_step == LoginStep.password) ...[
        const SizedBox(height: 12),
        _LabelledField(
          id: 'login.password',
          child: TextField(
            key: const Key('login.password'),
            controller: _password,
            focusNode: _passwordFocus,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _login(),
          ),
        ),
      ],
    ],
  };

  Widget _buttons() {
    final last = _step == LoginStep.password;
    final next = FilledButton(
      key: Key(last ? 'login.submit' : 'login.next'),
      onPressed: _busy ? null : _next,
      child: _busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(last ? 'Sign in' : 'Next'),
    );
    if (_step == LoginStep.server) return next;
    return Row(
      children: [
        OutlinedButton(
          key: const Key('login.back'),
          onPressed: _busy ? null : _back,
          child: const Text('Back'),
        ),
        const SizedBox(width: 12),
        Expanded(child: next),
      ],
    );
  }
}

/// A text field as screen readers and autofill services see it: a node of its own with the
/// field's [id] (Android's resource ID), so its label isn't merged into another node.
class _LabelledField extends StatelessWidget {
  const _LabelledField({required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, identifier: id, child: child);
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.step});

  final LoginStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = switch (step) {
      LoginStep.server => 'Your server',
      LoginStep.username => 'Your username',
      LoginStep.password => 'Your password',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${step.index + 1} of ${LoginStep.values.length}',
          key: const Key('login.step'),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
      ],
    );
  }
}

/// The server the first step found, and the homeserver it points to when that is another
/// host (`matrix.org` via `matrix-client.matrix.org`).
class _ResolvedServer extends StatelessWidget {
  const _ResolvedServer({required this.server, required this.check});

  final String server;
  final ServerCheck? check;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = serverLabel(server);
    final url = check?.homeserverUrl;
    final host = url == null ? null : hostOf(url);
    return Row(
      key: const Key('login.resolved'),
      children: [
        Icon(Icons.dns_outlined, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              if (host != null && host != label)
                Text(
                  'via $host',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A user ID typed in the username step that is on another server.
class _OtherServerNotice extends StatelessWidget {
  const _OtherServerNotice({
    required this.id,
    required this.current,
    required this.onSwitch,
  });

  final UserIdParts id;
  final String current;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final other = serverLabel(id.server);
    return Column(
      key: const Key('login.otherServer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            '@${id.username}:$other is on $other, not on $current. Sign in '
            'on $other instead?',
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton(
            key: const Key('login.switchServer'),
            onPressed: onSwitch,
            child: Text('Use $other'),
          ),
        ),
      ],
    );
  }
}

/// A saved account that couldn't be opened at the start. It is still on this device, with its
/// encryption keys: the next start or [onRetry] tries again; signing in again replaces it.
class _UnopenedNotice extends StatelessWidget {
  const _UnopenedNotice({required this.userId, required this.onRetry});

  final String userId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: DecoratedBox(
        key: Key('login.unopened.$userId'),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.error),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Couldn’t open $userId on this device. Try again, or sign in '
                'again below.',
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  key: const Key('login.unopened.retry'),
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Why [check] of [server] can't be signed in to with a password, or `null` if it can.
String? serverProblem(String server, ServerCheck check) {
  final name = serverLabel(server);
  return switch (check.reach) {
    ServerReach.invalidAddress =>
      '“$name” isn’t a server address. It looks like matrix.org or '
          'chat.example.com.',
    ServerReach.unreachable =>
      'Can’t reach $name. Check the address and your connection.',
    ServerReach.notMatrix =>
      '$name answers, but it isn’t a Matrix server. Check the address.',
    ServerReach.matrix when check.passwordLogin => null,
    ServerReach.matrix when check.oauthLogin || check.ssoLogin =>
      '$name signs in only through its own web page (single sign-on). '
          'OxiTalk can’t sign in that way yet.',
    ServerReach.matrix => '$name doesn’t offer signing in with a password.',
  };
}

String loginError(MatrixFailure failure) => switch (failure.kind) {
  FailureKind.forbidden => 'Wrong username or password.',
  FailureKind.invalidServer => 'This server can’t be used. Check the address.',
  FailureKind.network => 'Can’t reach the server. Check your connection.',
  FailureKind.alreadyLoggedIn => '${failure.message} is already signed in.',
  _ =>
    'Sign-in failed: ${failure.message.isEmpty ? failure.kind.name : failure.message}',
};

/// What the sign-in wizard makes of what the user types, before anything is asked of a server.
library;

/// The server address as the core takes it: no spaces, no `https://` (a server name is
/// looked up through its `.well-known`, and a homeserver URL without its scheme is tried as
/// `https://` too), no path, the host in lower case. An `http://` URL keeps its scheme: that
/// is a server without TLS, e.g. one on this computer.
String normaliseServer(String input) {
  var server = input.replaceAll(RegExp(r'\s'), '');
  final lower = server.toLowerCase();
  var scheme = '';
  if (lower.startsWith('https://')) {
    server = server.substring('https://'.length);
  } else if (lower.startsWith('http://')) {
    scheme = 'http://';
    server = server.substring('http://'.length);
  }
  final end = server.indexOf(RegExp('[/?#]'));
  if (end >= 0) server = server.substring(0, end);
  return '$scheme${server.toLowerCase()}';
}

/// The server name a check of [server] is shown as: without its `http://`.
String serverLabel(String server) =>
    server.startsWith('http://') ? server.substring('http://'.length) : server;

/// The host of [url] (a homeserver base URL), with its port if it has one; [url] itself if
/// it doesn't parse.
String hostOf(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return url;
  return uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
}

/// A full Matrix user ID typed as server or username: `@alex:example.org`.
typedef UserIdParts = ({String username, String server});

/// [input] split into its username and server, if it is a full user ID (`@user:server`, or
/// `user:server` in the username field).
UserIdParts? splitUserId(String input, {bool needsAt = true}) {
  final text = input.trim();
  final at = text.startsWith('@');
  if (needsAt && !at) return null;
  final id = at ? text.substring(1) : text;
  final colon = id.indexOf(':');
  if (colon <= 0 || colon == id.length - 1) return null;
  return (
    username: id.substring(0, colon),
    server: normaliseServer(id.substring(colon + 1)),
  );
}

/// Why [username] (the part before `:` of a user ID) can't be one, or `null` if it can.
/// Letters, digits and `. _ = - / +`, as user IDs have them; capitals too, as servers take
/// them in any case at sign-in.
String? usernameProblem(String username) {
  if (username.isEmpty) return 'Enter your username.';
  if (username.contains(RegExp(r'\s'))) return 'A username has no spaces.';
  if (username.contains('@')) {
    return 'Enter your Matrix username, not an email address.';
  }
  if (!RegExp(r'^[A-Za-z0-9._=\-/+]+$').hasMatch(username)) {
    return 'A username has only letters, digits and . _ = - / +';
  }
  return null;
}

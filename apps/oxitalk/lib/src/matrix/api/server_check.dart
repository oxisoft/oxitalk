/// Whether a server can be signed in to at all.
enum ServerReach {
  /// It answers as a Matrix homeserver.
  matrix,

  /// No answer: the name doesn't resolve, or nothing answers there.
  unreachable,

  /// Something answers there, but not as a Matrix homeserver.
  notMatrix,

  /// The address is neither a server name nor an `http(s)` URL.
  invalidAddress,
}

/// What the sign-in found out about a server before it asks for the user name.
final class ServerCheck {
  const ServerCheck({
    required this.reach,
    this.homeserverUrl,
    this.passwordLogin = false,
    this.ssoLogin = false,
    this.oauthLogin = false,
  });

  /// A Matrix server with password sign-in at [homeserverUrl].
  const ServerCheck.password(String this.homeserverUrl)
    : reach = ServerReach.matrix,
      passwordLogin = true,
      ssoLogin = false,
      oauthLogin = false;

  final ServerReach reach;

  /// The homeserver's base URL, when it is a Matrix server: what the server name's
  /// `.well-known` names, else the address itself.
  final String? homeserverUrl;

  /// The server lists `m.login.password`.
  final bool passwordLogin;

  /// The server lists `m.login.sso`.
  final bool ssoLogin;

  /// The server signs in through OAuth 2.0 / OIDC (e.g. Matrix Authentication Service).
  final bool oauthLogin;

  @override
  String toString() =>
      'ServerCheck(${reach.name}, $homeserverUrl, password: $passwordLogin, '
      'sso: $ssoLogin, oauth: $oauthLogin)';
}

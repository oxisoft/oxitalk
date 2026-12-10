import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../matrix/api/matrix.dart';
import '../matrix/api/secret_store.dart';
import '../matrix/rust/rust_matrix.dart';
import '../util/log.dart';
import 'account_pictures.dart';
import 'collapsed_sections.dart';
import 'saved_files.dart';
import 'diagnostics.dart';
import 'file_actions.dart';
import 'media_prefs.dart';
import 'pick_image.dart';
import 'ui_prefs.dart';
import 'window_controls.dart';
import 'secure_secret_store.dart';

part 'providers.g.dart';

/// Tests override this (no keyring in CI).
@Riverpod(keepAlive: true)
SecretStore secretStore(Ref ref) => const SecureSecretStore();

/// Tests override this with fakes.
@Riverpod(keepAlive: true)
MatrixClientFactory clientFactory(Ref ref) => RustMatrixClientFactory(
  secrets: ref.watch(secretStoreProvider),
  dataDir: getApplicationSupportDirectory,
);

/// Set by `main` (and by tests): it is started before the app.
@Riverpod(keepAlive: true)
Diagnostics diagnostics(Ref ref) =>
    throw UnimplementedError('diagnosticsProvider is overridden in main');

/// Set by `main` (and by tests), next to the app's other data.
@Riverpod(keepAlive: true)
AccountPictures accountPictures(Ref ref) =>
    throw UnimplementedError('accountPicturesProvider is overridden in main');

/// Set by `main` (and by tests), next to the app's other data.
@Riverpod(keepAlive: true)
CollapsedSections collapsedSectionsStore(Ref ref) => throw UnimplementedError(
  'collapsedSectionsStoreProvider is overridden in main',
);

/// Set by `main` (and by tests), next to the app's other data.
@Riverpod(keepAlive: true)
SavedFiles savedFilesStore(Ref ref) =>
    throw UnimplementedError('savedFilesStoreProvider is overridden in main');

/// Where [account]'s chat file [source] was saved on this device, if it still is there;
/// one that is gone is forgotten.
@riverpod
Future<SavedFile?> savedFile(Ref ref, String account, String source) async {
  final store = ref.watch(savedFilesStoreProvider);
  final file = await store.read(account, source);
  if (file == null) return null;
  if (await ref.read(fileActionsProvider).savedFileExists(file)) return file;
  await store.forget(account, source);
  return null;
}

/// Tests override this; there is no file dialog in a test.
@Riverpod(keepAlive: true)
PickImage pickImage(Ref ref) => pickImageFile;

/// Set by `main` (and by tests), next to the app's other data.
@Riverpod(keepAlive: true)
UiPrefs uiPrefs(Ref ref) =>
    throw UnimplementedError('uiPrefsProvider is overridden in main');

/// Whether the chat list is narrowed to pictures and short names.
@Riverpod(keepAlive: true)
class NarrowList extends _$NarrowList {
  @override
  bool build() => ref.watch(uiPrefsProvider).narrowList;

  void toggle() {
    state = !state;
    unawaited(ref.read(uiPrefsProvider).setNarrowList(narrow: state));
  }
}

/// Whether the account rail is hidden.
@Riverpod(keepAlive: true)
class RailHidden extends _$RailHidden {
  @override
  bool build() => ref.watch(uiPrefsProvider).railHidden;

  void toggle() {
    state = !state;
    unawaited(ref.read(uiPrefsProvider).setRailHidden(hidden: state));
  }
}

/// The width the chat list was dragged to on a wide window; null for the default.
@Riverpod(keepAlive: true)
class ListWidth extends _$ListWidth {
  @override
  double? build() => ref.watch(uiPrefsProvider).listWidth;

  /// While a divider is dragged: shown, not saved yet.
  void drag(double width) => state = width;

  /// Saves where the divider was let go.
  void save() => unawaited(ref.read(uiPrefsProvider).setListWidth(state));

  void reset() {
    state = null;
    save();
  }
}

/// The width the thread pane was dragged to on a wide window; null for the default.
@Riverpod(keepAlive: true)
class ThreadWidth extends _$ThreadWidth {
  @override
  double? build() => ref.watch(uiPrefsProvider).threadWidth;

  /// While a divider is dragged: shown, not saved yet.
  void drag(double width) => state = width;

  /// Saves where the divider was let go.
  void save() => unawaited(ref.read(uiPrefsProvider).setThreadWidth(state));

  void reset() {
    state = null;
    save();
  }
}

/// Whether messages are sent formatted from their markdown, as Element sends them.
@Riverpod(keepAlive: true)
class UseMarkdown extends _$UseMarkdown {
  @override
  bool build() => ref.watch(uiPrefsProvider).useMarkdown;

  void set({required bool on}) {
    state = on;
    unawaited(ref.read(uiPrefsProvider).setUseMarkdown(on: on));
  }
}

/// Whether the user's typing is shown to the others in the chat.
@Riverpod(keepAlive: true)
class SendTyping extends _$SendTyping {
  @override
  bool build() => ref.watch(uiPrefsProvider).sendTyping;

  void set({required bool on}) {
    state = on;
    unawaited(ref.read(uiPrefsProvider).setSendTyping(on: on));
  }
}

/// Light, dark, or as the system has it (the default).
@Riverpod(keepAlive: true)
class AppTheme extends _$AppTheme {
  @override
  ThemeMode build() => switch (ref.watch(uiPrefsProvider).theme) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  void set(ThemeMode mode) {
    state = mode;
    unawaited(ref.read(uiPrefsProvider).setTheme(mode.name));
  }
}

/// Whether typed emoticons like `:)` become emoji.
@Riverpod(keepAlive: true)
class ReplaceEmoticons extends _$ReplaceEmoticons {
  @override
  bool build() => ref.watch(uiPrefsProvider).replaceEmoticons;

  void set({required bool on}) {
    state = on;
    unawaited(ref.read(uiPrefsProvider).setReplaceEmoticons(on: on));
  }
}

/// Whether the timeline shows who joined, left or changed their profile.
@Riverpod(keepAlive: true)
class ShowMembershipEvents extends _$ShowMembershipEvents {
  @override
  bool build() => ref.watch(uiPrefsProvider).showMembershipEvents;

  void set({required bool on}) {
    state = on;
    unawaited(ref.read(uiPrefsProvider).setShowMembershipEvents(on: on));
  }
}

/// Who is typing in [account]'s rooms: room ID → names.
@riverpod
Stream<Map<String, List<String>>> typing(Ref ref, String account) =>
    _session(ref, account)?.typing ?? Stream.value(const {});

/// `main` sets the real window; tests and phones have none of the app's own.
@Riverpod(keepAlive: true)
WindowControls windowControls(Ref ref) => const PlatformWindowControls();

/// Set by `main` (and by tests), next to the app's other data.
@Riverpod(keepAlive: true)
MediaPrefs mediaPrefs(Ref ref) =>
    throw UnimplementedError('mediaPrefsProvider is overridden in main');

/// Tests override this: no file dialogs or other apps in a test.
@Riverpod(keepAlive: true)
FileActions fileActions(Ref ref) => const SystemFileActions();

/// How long cached media is kept, in days (`null`: forever); applied to every account.
@Riverpod(keepAlive: true)
class MediaRetention extends _$MediaRetention {
  @override
  int? build() => ref.watch(mediaPrefsProvider).retentionDays;

  Future<void> set(int? days) async {
    state = days;
    await ref.read(mediaPrefsProvider).setRetentionDays(days);
    for (final session
        in ref.read(accountsProvider).value?.sessions ??
            const <MatrixSession>[]) {
      _applyRetention(session, days);
    }
  }
}

/// A failure only leaves the cache's previous setting; the next start tries again.
void _applyRetention(MatrixSession session, int? days) => unawaited(
  session.setMediaRetention(days).catchError((Object error) {
    appLog(LogLevel.warn, 'media', 'retention not set: $error');
  }),
);

/// What the login form suggests.
@Riverpod(keepAlive: true)
String defaultServer(Ref ref) => 'matrix.org';

/// The logged-in accounts, in the order they were added, and which one is in front.
final class AccountsState {
  const AccountsState(this.sessions, this.activeId, [this.unopened = const []]);

  final List<MatrixSession> sessions;

  /// Saved accounts that couldn't be opened at the start (see
  /// [MatrixClientFactory.unopened]).
  final List<String> unopened;

  /// The user ID of the account in front; `null` only when there are no accounts.
  final String? activeId;

  MatrixSession? get active =>
      sessions.where((session) => session.userId == activeId).firstOrNull;

  MatrixSession? byId(String userId) =>
      sessions.where((session) => session.userId == userId).firstOrNull;
}

/// The accounts. Starts by restoring the saved ones; all of them sync all the time.
@Riverpod(keepAlive: true)
class Accounts extends _$Accounts {
  @override
  Future<AccountsState> build() async {
    final factory = ref.watch(clientFactoryProvider);
    final sessions = await factory.restoreAll();
    sessions.forEach(_watchExpiry);
    final days = ref.read(mediaPrefsProvider).retentionDays;
    for (final session in sessions) {
      _applyRetention(session, days);
    }
    final saved = await factory.readActive();
    final active = sessions.any((session) => session.userId == saved)
        ? saved
        : sessions.firstOrNull?.userId;
    return AccountsState(sessions, active, factory.unopened);
  }

  AccountsState get _current => state.value ?? const AccountsState([], null);

  /// Logs in to one more account and brings it to the front. Throws [MatrixFailure]; the
  /// login form shows it.
  Future<void> login({
    required String server,
    required String username,
    required String password,
  }) async {
    final session = await ref
        .read(clientFactoryProvider)
        .login(server: server, username: username, password: password);
    _watchExpiry(session);
    _applyRetention(session, ref.read(mediaRetentionProvider));
    // Right after login the status is unknown until the keys are fetched; waiting a moment
    // avoids showing the chats just before the verification screen.
    await session.verificationStatus
        .firstWhere((status) => status != VerificationStatus.unknown)
        .timeout(
          const Duration(seconds: 15),
          onTimeout: () => VerificationStatus.unknown,
        );
    appLog(LogLevel.info, 'accounts', 'logged in ${session.userId}');
    state = AsyncData(
      AccountsState(
        [..._current.sessions, session],
        session.userId,
        [
          for (final id in _current.unopened)
            if (id != session.userId) id,
        ],
      ),
    );
    _saveActive(session.userId);
  }

  /// Brings the account with [userId] to the front.
  void activate(String userId) {
    final current = _current;
    if (current.activeId == userId || current.byId(userId) == null) return;
    state = AsyncData(
      AccountsState(current.sessions, userId, current.unopened),
    );
    _saveActive(userId);
  }

  /// Logs out of the account with [userId]; the next one comes to the front.
  Future<void> logout(String userId) async {
    final session = _current.byId(userId);
    if (session == null) return;
    appLog(LogLevel.info, 'accounts', 'logging out $userId');
    // Read before the await: the provider can be rebuilt or disposed while logging out.
    final pictures = ref.read(accountPicturesProvider);
    _remove(session);
    await session.logout();
    await pictures.clearLocal(userId);
  }

  void _remove(MatrixSession session) {
    final current = _current;
    final index = current.sessions.indexOf(session);
    if (index < 0) return;
    final sessions = [...current.sessions]..removeAt(index);
    final active = current.activeId != session.userId
        ? current.activeId
        : sessions.isEmpty
        ? null
        : sessions[index.clamp(0, sessions.length - 1)].userId;
    state = AsyncData(AccountsState(sessions, active, current.unopened));
    if (active != null) _saveActive(active);
  }

  void _saveActive(String userId) =>
      unawaited(ref.read(clientFactoryProvider).writeActive(userId));

  void _watchExpiry(MatrixSession session) => unawaited(
    session.expired.then((_) {
      appLog(LogLevel.warn, 'accounts', 'session rejected: ${session.userId}');
      _remove(session);
    }),
  );
}

/// The user ID of the account in front, or `null` when there are none.
@Riverpod(keepAlive: true)
String? activeAccount(Ref ref) =>
    ref.watch(accountsProvider.select((accounts) => accounts.value?.activeId));

MatrixSession? _session(Ref ref, String account) => ref.watch(
  accountsProvider.select((accounts) => accounts.value?.byId(account)),
);

@riverpod
Stream<SyncStatus> syncStatus(Ref ref, String account) =>
    _session(ref, account)?.syncStatus ?? Stream.value(SyncStatus.connecting);

/// The account's verification status; [VerificationStatus.unknown] once it is gone.
@riverpod
Stream<VerificationStatus> verificationStatus(Ref ref, String account) =>
    _session(ref, account)?.verificationStatus ??
    Stream.value(VerificationStatus.unknown);

@riverpod
Stream<VerificationRequest> verificationRequests(Ref ref, String account) =>
    _session(ref, account)?.verificationRequests ?? const Stream.empty();

@riverpod
Stream<Profile> profile(Ref ref, String account) =>
    _session(ref, account)?.profile ?? Stream.value(const Profile());

/// The account's recovery and key backup; unknown once it is gone.
@riverpod
Stream<EncryptionStatus> encryptionStatus(Ref ref, String account) =>
    _session(ref, account)?.encryptionStatus ??
    Stream.value(const EncryptionStatus());

/// What the account's homeserver tells about itself, asked when first watched and again
/// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
/// dozen requests to the server, so the user decides.
@Riverpod(retry: _noRetry)
Future<ServerInfo> serverInfo(Ref ref, String account) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.serverInfo();
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Whether [account] administers its homeserver; asks only the homeserver.
@Riverpod(retry: _noRetry)
Future<bool> serverAdmin(Ref ref, String account) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.isServerAdmin();
}

/// Whether [account], when it administers its server, compares the server's versions
/// with the latest releases; on unless turned off, kept per account on this device.
@riverpod
class ServerUpdateCheck extends _$ServerUpdateCheck {
  @override
  bool build(String account) =>
      ref.watch(uiPrefsProvider).serverUpdateCheck(account);

  void set({required bool on}) {
    state = on;
    unawaited(ref.read(uiPrefsProvider).setServerUpdateCheck(account, on: on));
  }
}

/// The latest release of [project] for [account]'s server, with [installed] compared;
/// `null` unless the account administers the server and has the check on, so other users
/// never contact the release pages. Kept for an hour.
@Riverpod(retry: _noRetry)
Future<ReleaseCheck?> releaseCheck(
  Ref ref,
  String account,
  String project,
  String? installed,
) async {
  if (!ref.watch(serverUpdateCheckProvider(account))) return null;
  if (!await ref.watch(serverAdminProvider(account).future)) return null;
  final session = _session(ref, account);
  if (session == null) return null;
  final check = await session.latestRelease(project, installed);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(hours: 1), link.close);
  ref.onDispose(timer.cancel);
  return check;
}

/// The call services [account]'s homeserver offers (empty: calls can't start there), asked
/// when watched and when invalidated; a failure isn't retried by itself.
@Riverpod(retry: _noRetry)
Future<List<String>> callServices(Ref ref, String account) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.callServices();
}

/// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
/// watched and when invalidated; the core asks the server once per session.
@Riverpod(retry: _noRetry)
Future<String?> jitsiDomain(Ref ref, String account) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.jitsiDomain();
}

/// The account's devices, this one first; follows every change while it is watched.
@riverpod
class AccountDevices extends _$AccountDevices {
  @override
  Future<List<Device>> build(String account) async {
    final session = _session(ref, account);
    if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
    final changes = session.deviceChanges.listen(
      (devices) => state = AsyncData(devices),
    );
    // Not awaited: a bridge stream's cancel waits for the next item.
    ref.onDispose(() => unawaited(changes.cancel()));
    return session.devices();
  }

  /// Fetches the list again now, e.g. after an action on a device; a failure keeps the
  /// list shown.
  Future<void> refresh() async {
    final session = ref.read(accountsProvider).value?.byId(account);
    if (session == null) return;
    try {
      state = AsyncData(await session.devices());
    } on MatrixFailure catch (failure) {
      if (!state.hasValue) state = AsyncError(failure, StackTrace.current);
    }
  }
}

/// How long a picture nothing shows any more stays loaded: long enough that scrolling back
/// or switching screens doesn't load it again, short enough that pictures don't pile up over
/// days. The core keeps them on disk, so loading again doesn't download them.
const pictureKeptFor = Duration(minutes: 5);
const mediaThumbnailKeptFor = Duration(seconds: 30);

/// Keeps [ref]'s value while something watches it and for [delay] after the last one stops,
/// then lets it go. A failed load isn't kept, so it is tried again the next time it is shown.
Future<T> _keptWhileShown<T>(
  Ref ref,
  Duration delay,
  Future<T> Function() load,
) async {
  final link = ref.keepAlive();
  Timer? release;
  ref
    ..onCancel(() => release = Timer(delay, link.close))
    ..onResume(() => release?.cancel())
    ..onDispose(() => release?.cancel());
  try {
    return await load();
  } catch (_) {
    release?.cancel();
    link.close();
    rethrow;
  }
}

/// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
/// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
/// shown.
@riverpod
Future<Uint8List> picture(Ref ref, String account, String mxcUrl, int size) =>
    _keptWhileShown(ref, pictureKeptFor, () {
      final session = _session(ref, account);
      if (session == null) {
        throw const MatrixFailure(FailureKind.sessionExpired);
      }
      return session.thumbnail(mxcUrl, size);
    });

/// The picture the user picked for [account] on this device, if any.
@riverpod
Future<Uint8List?> localPicture(Ref ref, String account) =>
    ref.watch(accountPicturesProvider).local(account);

/// The website icon of [server], if it has one.
@Riverpod(keepAlive: true)
Future<Uint8List?> serverIcon(Ref ref, String server) =>
    ref.watch(accountPicturesProvider).serverIcon(server);

@riverpod
Stream<Sections> sections(Ref ref, String account) =>
    _session(ref, account)?.sections ?? Stream.value(const Sections());

/// The sections of [account]'s room list that the user folded.
@Riverpod(keepAlive: true)
class CollapsedSectionTags extends _$CollapsedSectionTags {
  @override
  Future<Set<String>> build(String account) =>
      ref.watch(collapsedSectionsStoreProvider).read(account);

  void toggle(String tag) {
    final tags = {...?state.value};
    if (!tags.remove(tag)) tags.add(tag);
    state = AsyncData(tags);
    unawaited(ref.read(collapsedSectionsStoreProvider).write(account, tags));
  }
}

/// A picture of a message's file for showing it in the chat. Kept while shown and for
/// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.
@riverpod
Future<Uint8List> mediaThumbnail(
  Ref ref,
  String account,
  String source,
  String? thumbnail,
) => _keptWhileShown(ref, mediaThumbnailKeptFor, () {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.mediaThumbnail(source, thumbnail, 640);
});

/// A message's whole file, while something shows it.
@riverpod
Future<Uint8List> mediaContent(Ref ref, String account, String source) {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.mediaContent(source);
}

@riverpod
Future<RoomDetails> roomDetails(Ref ref, String account, String roomId) {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.roomDetails(roomId);
}

@riverpod
Future<List<RoomMember>> roomMembers(Ref ref, String account, String roomId) {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.roomMembers(roomId);
}

/// The room's settings, as they change here or elsewhere.
@riverpod
Stream<RoomSettings> roomSettings(Ref ref, String account, String roomId) {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.roomSettings(roomId);
}

/// Whether the room is in the server's room directory; asked only when shown.
@riverpod
Future<bool> roomPublished(Ref ref, String account, String roomId) {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  return session.roomPublished(roomId);
}

/// The room's files and links, for its info screen; closed when no longer shown.
@riverpod
Future<RoomTimeline> mediaTimeline(
  Ref ref,
  String account,
  String roomId,
) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  RoomTimeline? timeline;
  var disposed = false;
  ref.onDispose(() {
    disposed = true;
    timeline?.close();
  });
  timeline = await session.openMediaTimeline(roomId);
  if (disposed) timeline.close();
  return timeline;
}

/// As [timelineEntries], for [mediaTimeline].
@riverpod
Stream<List<TimelineEntry>> mediaTimelineEntries(
  Ref ref,
  String account,
  String roomId,
) => switch (ref.watch(mediaTimelineProvider(account, roomId))) {
  AsyncData(:final value) => value.entries,
  AsyncError(:final error, :final stackTrace) => Stream.error(
    error,
    stackTrace,
  ),
  _ => const Stream.empty(),
};

/// The emojis the user used lately, the last first.
@riverpod
Future<List<String>> recentEmojis(Ref ref, String account) async =>
    await _session(ref, account)?.recentEmojis() ?? const [];

/// Whether the user may delete other people's messages in the room.
@riverpod
Future<bool> canRedactOthers(Ref ref, String account, String roomId) async =>
    switch (ref.watch(roomTimelineProvider(account, roomId))) {
      AsyncData(:final value) => value.canRedactOthers(),
      _ => false,
    };

/// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
/// out (see `spacesProvider`); an invitation to one stays, among the invites.
@riverpod
Stream<List<Room>?> rooms(Ref ref, String account) =>
    (_session(ref, account)?.rooms ?? Stream.value(null)).map(withoutSpaces);

/// [rooms] without the spaces the user is in or knocked on.
List<Room>? withoutSpaces(List<Room>? rooms) => rooms == null
    ? null
    : [
        for (final room in rooms)
          if (!room.isSpace || room.membership == Membership.invited) room,
      ];

/// What the account switcher shows: notifying unread messages plus invites, as Element X
/// counts; muted rooms count nothing.
@riverpod
int unreadCount(Ref ref, String account) => [
  for (final room in ref.watch(roomsProvider(account)).value ?? const <Room>[])
    room.notifyingCount,
].fold(0, (sum, count) => sum + count);

/// The account's notification settings; `null` until they are read.
@riverpod
Stream<NotificationSettings?> notificationSettings(Ref ref, String account) =>
    _session(ref, account)?.notificationSettings ?? Stream.value(null);

/// A room's timeline, or with [thread] the thread that starts at that event.
@riverpod
Future<RoomTimeline> roomTimeline(
  Ref ref,
  String account,
  String roomId, {
  String? thread,
}) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  RoomTimeline? timeline;
  var disposed = false;
  ref.onDispose(() {
    disposed = true;
    timeline?.close();
  });
  timeline = thread == null
      ? await session.openTimeline(roomId)
      : await session.openThread(roomId, thread);
  if (disposed) timeline.close();
  return timeline;
}

/// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
/// while the timeline may still be opening, and an awaited `future` then fails unhandled.
@riverpod
Stream<List<TimelineEntry>> timelineEntries(
  Ref ref,
  String account,
  String roomId, {
  String? thread,
}) =>
    switch (ref.watch(roomTimelineProvider(account, roomId, thread: thread))) {
      AsyncData(:final value) => value.entries,
      AsyncError(:final error, :final stackTrace) => Stream.error(
        error,
        stackTrace,
      ),
      _ => const Stream.empty(),
    };

/// The room's threads, for its thread list; closed when no longer shown.
@riverpod
Future<ThreadList> threadList(Ref ref, String account, String roomId) async {
  final session = _session(ref, account);
  if (session == null) throw const MatrixFailure(FailureKind.sessionExpired);
  ThreadList? list;
  var disposed = false;
  ref.onDispose(() {
    disposed = true;
    list?.close();
  });
  list = await session.openThreadList(roomId);
  if (disposed) list.close();
  return list;
}

/// As [timelineEntries], for [threadList].
@riverpod
Stream<List<RoomThread>> roomThreads(Ref ref, String account, String roomId) =>
    switch (ref.watch(threadListProvider(account, roomId))) {
      AsyncData(:final value) => value.threads,
      AsyncError(:final error, :final stackTrace) => Stream.error(
        error,
        stackTrace,
      ),
      _ => const Stream.empty(),
    };

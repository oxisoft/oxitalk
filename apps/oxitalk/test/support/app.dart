import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/account_pictures.dart';
import 'package:oxitalk/src/app/app.dart';
import 'package:oxitalk/src/app/collapsed_sections.dart';
import 'package:oxitalk/src/app/saved_files.dart';
import 'package:oxitalk/src/app/diagnostics.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/app/link_inbox.dart';
import 'package:oxitalk/src/app/media_prefs.dart';
import 'package:oxitalk/src/app/notification_service.dart';
import 'package:oxitalk/src/app/os_notifications.dart';
import 'package:oxitalk/src/app/pick_image.dart';
import 'package:oxitalk/src/app/ui_prefs.dart';
import 'package:oxitalk/src/app/window_controls.dart';
import 'package:oxitalk/src/app/providers.dart';
import 'package:oxitalk/src/features/calls/call_controller.dart';
import 'package:oxitalk/src/features/calls/call_media.dart';
import 'package:oxitalk/src/features/calls/call_ui.dart';
import 'package:oxitalk/src/features/chat/video/video_message.dart';
import 'package:oxitalk/src/features/chat/video/video_viewer.dart';
import 'package:oxitalk/src/features/chat/voice/audio_io.dart';
import 'package:oxitalk/src/features/share/share_inbox.dart';
import 'package:oxitalk/src/features/chat/document_viewer.dart';
import 'package:oxitalk/src/features/chat/pdf_viewer.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'call_fakes.dart';
import 'voice_fakes.dart';

/// For tests of what the mouse does on desktop (the hover toolbar and its menu): they run
/// as Linux, as `flutter test` otherwise runs as Android, a touch screen, where a tap on a
/// message opens its action sheet instead.
final desktop = TargetPlatformVariant.only(TargetPlatform.linux);

/// Phone-sized by default; pass a wider [size] for the desktop layout.
Future<void> pumpApp(
  WidgetTester tester,
  FakeMatrixClientFactory factory, {
  Size size = const Size(400, 800),
  MemoryDiagnostics? diagnostics,
  MemoryAccountPictures? pictures,
  PickImage? pickImage,
  MemoryCollapsedSections? collapsed,
  MemorySavedFiles? saved,
  WindowControls? window,
  MemoryMediaPrefs? mediaPrefs,
  FakeFileActions? files,
  MemoryUiPrefs? ui,
  FakeNotificationPresenter? notifications,
  VoiceRecorder Function()? recorder,
  FakeAudioOutput? audio,
  VideoRecorder Function()? camera,
  bool video = false,
  Widget Function(String path)? inlineVideo,
  FakeRinger? ringer,
  FakeShareSource? share,
  FakeLinkSource? links,
  FakeLinkSettings? linkSettings,
  DocumentReader? documents,
  PdfPagesBuilder? pdfPages,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clientFactoryProvider.overrideWithValue(factory),
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        diagnosticsProvider.overrideWithValue(
          diagnostics ?? MemoryDiagnostics(),
        ),
        accountPicturesProvider.overrideWithValue(
          pictures ?? MemoryAccountPictures(),
        ),
        pickImageProvider.overrideWithValue(pickImage ?? () async => null),
        if (window != null) windowControlsProvider.overrideWithValue(window),
        mediaPrefsProvider.overrideWithValue(mediaPrefs ?? MemoryMediaPrefs()),
        fileActionsProvider.overrideWithValue(files ?? FakeFileActions()),
        uiPrefsProvider.overrideWithValue(ui ?? MemoryUiPrefs()),
        notificationPresenterProvider.overrideWithValue(
          notifications ?? FakeNotificationPresenter(),
        ),
        savedFilesStoreProvider.overrideWithValue(saved ?? MemorySavedFiles()),
        collapsedSectionsStoreProvider.overrideWithValue(
          collapsed ?? MemoryCollapsedSections(),
        ),
        audioCodecProvider.overrideWithValue(const FakeAudioCodec()),
        voiceRecorderFactoryProvider.overrideWithValue(
          recorder ?? FakeVoiceRecorder.new,
        ),
        audioOutputProvider.overrideWithValue(audio ?? FakeAudioOutput()),
        videoMessagesSupportedProvider.overrideWithValue(video),
        inlineVideoPlayerProvider.overrideWithValue(inlineVideo),
        videoRecorderFactoryProvider.overrideWithValue(
          camera ?? FakeVideoRecorder.new,
        ),
        callMediaFactoryProvider.overrideWithValue(FakeCallMedia.create),
        ringerProvider.overrideWithValue(ringer ?? FakeRinger()),
        shareSourceProvider.overrideWithValue(share ?? FakeShareSource()),
        linkSourceProvider.overrideWithValue(links ?? FakeLinkSource()),
        linkSettingsProvider.overrideWithValue(
          linkSettings ?? FakeLinkSettings(),
        ),
        if (documents != null)
          documentReaderProvider.overrideWithValue(documents),
        // PDFium is a native library the widget tests don't load.
        pdfPagesViewProvider.overrideWithValue(pdfPages ?? fakePdfPages),
        // No ticking clock: it would keep pumpAndSettle busy.
        callTickerProvider.overrideWith((ref) => const Stream.empty()),
      ],
      child: const OxiTalkApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens the section of Settings with [slug] from the settings menu: beside the menu on a
/// wide window, a page of its own on a narrow one.
Future<void> openSettingsSection(WidgetTester tester, String slug) async {
  await tester.tap(find.byKey(Key('settings.$slug')));
  await tester.pumpAndSettle();
}

/// Opens the account dropdown in the chat list's header and picks the entry with [key].
Future<void> pickFromAccountMenu(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(const Key('account.dropdown')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Signs in through the sign-in steps: [server] if given (else the default one), then
/// [username], then [password].
Future<void> signIn(
  WidgetTester tester, {
  String? server,
  required String username,
  required String password,
}) async {
  if (server != null) {
    await tester.enterText(find.byKey(const Key('login.server')), server);
  }
  await tester.tap(find.byKey(const Key('login.next')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.username')), username);
  await tester.tap(find.byKey(const Key('login.next')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.password')), password);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

/// Draws a PDF's bytes as text, for tests (no PDFium there).
Widget fakePdfPages(Uint8List data, String name, PdfViewHooks hooks) => Center(
  child: Text('PDF $name (${data.length} bytes)', key: const Key('pdf.pages')),
);

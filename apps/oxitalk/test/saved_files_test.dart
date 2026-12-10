import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/app/saved_files.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'support/app.dart';
import 'support/png.dart';

const _me = '@me:acme.com';
const _room = '!team:acme.com';

const _doc = MediaInfo(
  kind: MediaKind.file,
  source: 'mxc://acme.com/contract',
  filename: 'contract.pdf',
  mimeType: 'application/pdf',
  size: 2048,
);
const _photo = MediaInfo(
  kind: MediaKind.image,
  source: 'mxc://acme.com/photo',
  filename: 'office.png',
  width: 64,
  height: 64,
);

const _saved = SavedFile(
  location: '/home/me/contract.pdf',
  name: 'contract.pdf',
  place: '/home/me/contract.pdf',
);

Future<FakeFileActions> _open(
  WidgetTester tester, {
  MemorySavedFiles? saved,
  FakeFileActions? files,
}) async {
  MediaEntry entry(String id, MediaInfo media, int minute) => MediaEntry(
    id: id,
    sender: '@bob:acme.com',
    senderName: 'Bob',
    time: DateTime(2026, 12, 10, 12, minute),
    media: media,
  );
  final session = FakeSession(
    userId: _me,
    rooms: const [Room(id: _room, name: 'Team')],
  );
  session.timelines[_room] = FakeTimeline(
    ownUserId: _me,
    entries: [entry('doc', _doc, 1), entry('photo', _photo, 2)],
  );
  session.pictures.addAll({_doc.source: png, _photo.source: png});
  final actions = files ?? FakeFileActions();
  await pumpApp(
    tester,
    FakeMatrixClientFactory(saved: [session]),
    size: const Size(1200, 800),
    files: actions,
    saved: saved,
  );
  await tester.tap(find.text('Team'));
  await tester.pumpAndSettle();
  return actions;
}

Finder _key(String key) => find.byKey(Key(key));

void main() {
  group('the list of saved files', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('saved_files'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('is kept across restarts, per account, and forgets', () async {
      await FileSavedFiles(dir).remember(_me, 'a', _saved);
      const mac = SavedFile(
        location: '/Users/me/b.zip',
        name: 'b.zip',
        place: '/Users/me/b.zip',
        bookmark: 'Ym9va21hcms=',
      );
      await FileSavedFiles(dir).remember(_me, 'b', mac);
      final again = FileSavedFiles(dir);
      expect(await again.read(_me, 'a'), _saved);
      expect(await again.read(_me, 'b'), mac);
      expect(await again.read('@other:acme.com', 'a'), isNull);
      await again.forget(_me, 'a');
      expect(await FileSavedFiles(dir).read(_me, 'a'), isNull);
    });

    test('keeps only the newest $savedFilesKept per account', () async {
      final files = FileSavedFiles(dir);
      for (var i = 0; i <= savedFilesKept; i++) {
        await files.remember(_me, 'f$i', _saved);
      }
      expect(await files.read(_me, 'f0'), isNull);
      expect(await files.read(_me, 'f1'), _saved);
      expect(await files.read(_me, 'f$savedFilesKept'), _saved);
    });

    test('a broken file is an empty list', () async {
      File('${dir.path}/saved_files.json').writeAsStringSync('{nope');
      expect(await FileSavedFiles(dir).read(_me, 'a'), isNull);
    });
  });

  test('each system calls its file manager by its name', () {
    expect(showInFolderLabelFor('macos'), 'Show in Finder');
    expect(showInFolderLabelFor('windows'), 'Show in Explorer');
    expect(showInFolderLabelFor('ios'), 'Show in Files');
    expect(showInFolderLabelFor('android'), 'Show in Downloads');
    expect(showInFolderLabelFor('linux'), 'Show in folder');
  });

  testWidgets('a saved file gets Show in folder and Open, which use the copy', (
    tester,
  ) async {
    final saved = MemorySavedFiles();
    final files = await _open(tester, saved: saved);
    expect(_key('file.showInFolder'), findsNothing);

    files.savePath = '/home/me/contract.pdf';
    await tester.tap(_key('file.save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved to /home/me/contract.pdf'), findsOneWidget);
    expect(saved.values[(_me, _doc.source)]?.location, '/home/me/contract.pdf');
    expect(_key('file.save'), findsNothing);

    // The snack bar's own button shows it too.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Show in folder'));
    await tester.pumpAndSettle();
    expect(files.shownInFolder, hasLength(1));

    await tester.tap(_key('file.showInFolder'));
    await tester.pumpAndSettle();
    expect(files.shownInFolder, hasLength(2));
    expect(files.shownInFolder.last.location, '/home/me/contract.pdf');

    await tester.tap(_key('file.open'));
    await tester.pumpAndSettle();
    expect(files.openedSaved.single.location, '/home/me/contract.pdf');
    expect(files.launched, isEmpty); // not downloaded again into the cache
  });

  testWidgets('a saved copy that was deleted is forgotten: Save as again', (
    tester,
  ) async {
    final saved = MemorySavedFiles()..values[(_me, _doc.source)] = _saved;
    final files = FakeFileActions()..gone.add(_saved.location);
    await _open(tester, saved: saved, files: files);
    expect(_key('file.save'), findsOneWidget);
    expect(_key('file.showInFolder'), findsNothing);
    expect(saved.values, isEmpty);
  });

  testWidgets('a cancelled save remembers nothing', (tester) async {
    final saved = MemorySavedFiles();
    final files = await _open(tester, saved: saved);
    files.savePath = null;
    await tester.tap(_key('file.save'));
    await tester.pumpAndSettle();
    expect(saved.values, isEmpty);
    expect(find.textContaining('Saved to'), findsNothing);
  });

  testWidgets('the image viewer shows a saved picture in the folder', (
    tester,
  ) async {
    const copy = SavedFile(
      location: '/home/me/office.png',
      name: 'office.png',
      place: '/home/me/office.png',
    );
    final saved = MemorySavedFiles()..values[(_me, _photo.source)] = copy;
    final files = await _open(tester, saved: saved);
    await tester.tap(find.byKey(Key('media.${_photo.source.hashCode}')));
    await tester.pumpAndSettle();
    final viewer = find.byKey(const Key('viewer'));
    await tester.tap(
      find.descendant(of: viewer, matching: _key('file.showInFolder')),
    );
    await tester.pumpAndSettle();
    expect(files.shownInFolder.single, copy);
    await tester.tap(
      find.descendant(
        of: viewer,
        matching: find.byTooltip('Open in default app'),
      ),
    );
    await tester.pumpAndSettle();
    expect(files.openedSaved.single, copy);
  });
}

import 'dart:convert';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/features/chat/media_views.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';
import 'package:oxitalk/src/ui/svg_view.dart';

import 'support/app.dart';

const _me = '@me:acme.com';
const _room = '!team:acme.com';

final _drawing = Uint8List.fromList(
  utf8.encode(
    '\u{FEFF}<?xml version="1.0"?>\n'
    '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="20">'
    '<rect width="40" height="20" fill="#FF1744"/>'
    '<image href="https://tracker.example/pixel.png" width="1" height="1"/>'
    '</svg>',
  ),
);

const _logo = MediaInfo(
  kind: MediaKind.image,
  source: 'logo',
  filename: 'logo.svg',
  mimeType: 'image/svg+xml',
  width: 40,
  height: 20,
);
const _icon = MediaInfo(
  kind: MediaKind.file,
  source: 'icon',
  filename: 'Icon.SVG',
  size: 300,
);
const _broken = MediaInfo(
  kind: MediaKind.file,
  source: 'broken',
  filename: 'broken.svg',
  size: 20,
);
const _huge = MediaInfo(
  kind: MediaKind.file,
  source: 'huge',
  filename: 'map.svg',
  size: svgViewLimit + 1,
);

Future<FakeFileActions> _open(WidgetTester tester) async {
  MediaEntry entry(String id, MediaInfo media, int minute) => MediaEntry(
    id: id,
    sender: '@bob:acme.com',
    senderName: 'Bob',
    time: DateTime(2026, 12, 9, 12, minute),
    media: media,
  );
  final session = FakeSession(
    userId: _me,
    rooms: const [Room(id: _room, name: 'Team')],
  );
  session.timelines[_room] = FakeTimeline(
    ownUserId: _me,
    entries: [
      entry('logo', _logo, 1),
      entry('icon', _icon, 2),
      entry('huge', _huge, 3),
      entry('broken', _broken, 4),
    ],
  );
  session.pictures.addAll({
    'logo': _drawing,
    'icon': _drawing,
    'huge': _drawing,
    'broken': Uint8List.fromList(utf8.encode('<svg><path d="M 0 0 L')),
  });
  final files = FakeFileActions();
  await pumpApp(
    tester,
    FakeMatrixClientFactory(saved: [session]),
    size: const Size(1200, 800),
    files: files,
  );
  await tester.tap(find.text('Team'));
  await tester.pumpAndSettle();
  return files;
}

final _viewer = find.byKey(const Key('viewer'));

void main() {
  test('an SVG is known by its type, its name or its bytes', () {
    expect(isSvgMedia(_logo), isTrue);
    expect(isSvgMedia(_icon), isTrue);
    expect(
      isSvgMedia(
        const MediaInfo(
          kind: MediaKind.image,
          source: 's',
          filename: 'x',
          mimeType: 'image/svg+xml; charset=utf-8',
        ),
      ),
      isTrue,
    );
    expect(
      isSvgMedia(
        const MediaInfo(kind: MediaKind.file, source: 's', filename: 'a.svgz'),
      ),
      isFalse,
    );
    expect(looksLikeSvg(_drawing), isTrue);
    expect(
      looksLikeSvg(Uint8List.fromList(utf8.encode('<html></html>'))),
      isFalse,
    );
    expect(looksLikeSvg(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])), isFalse);
  });

  testWidgets('an SVG image shows in the chat and opens drawn in the viewer', (
    tester,
  ) async {
    await _open(tester);
    expect(
      find.byKey(const Key('svg')),
      findsOneWidget,
    ); // its picture in the chat
    await tester.tap(find.byKey(Key('media.${_logo.source.hashCode}')));
    await tester.pumpAndSettle();
    expect(_viewer, findsOneWidget);
    expect(
      find.descendant(of: _viewer, matching: find.byKey(const Key('svg'))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _viewer, matching: find.byType(Image)),
      findsNothing,
    );
    // A 40×20 drawing is fitted to the 1200-wide window, not left at 40 pixels.
    final drawn = tester.getRect(
      find.descendant(of: _viewer, matching: find.byKey(const Key('svg'))),
    );
    expect(drawn.width, greaterThan(1000));
  });

  testWidgets('an SVG sent as a file opens in the viewer too; a huge one in '
      'another app', (tester) async {
    final files = await _open(tester);
    await tester.tap(find.text('Icon.SVG'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _viewer, matching: find.byKey(const Key('svg'))),
      findsOneWidget,
    );
    expect(files.launched, isEmpty);
    await tester.tap(
      find.descendant(of: _viewer, matching: find.byType(CloseButton)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('map.svg'));
    await tester.pumpAndSettle();
    expect(_viewer, findsNothing);
    expect(files.launched.single.path, endsWith('map.svg'));
  });

  testWidgets('Copy turns a drawing into a PNG on white', (tester) async {
    final png = await tester.runAsync(() => asPng(_drawing));
    expect(png!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
  });

  testWidgets('a broken drawing says so instead of a black screen', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('broken.svg'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This drawing can’t be shown here; open it in another app.'),
      findsOneWidget,
    );
  });
}

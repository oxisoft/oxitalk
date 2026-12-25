import 'dart:convert';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/features/chat/document_viewer.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'support/app.dart';

const _me = '@me:acme.com';
const _room = '!team:acme.com';

const _notes = MediaInfo(
  kind: MediaKind.file,
  source: 'notes',
  filename: 'notes.md',
  size: 120,
);
const _log = MediaInfo(
  kind: MediaKind.file,
  source: 'log',
  filename: 'server.log',
  size: 40,
);
const _fakeText = MediaInfo(
  kind: MediaKind.file,
  source: 'bin',
  filename: 'firmware.txt',
);

/// Reads like the core for these tests: Markdown becomes a heading and a link; a file
/// starting with a NUL is binary; a file named `big` is cut.
class _FakeReader implements DocumentReader {
  final formats = <DocumentFormat>[];

  @override
  Future<DocumentContent> read(Uint8List data, DocumentFormat format) async {
    formats.add(format);
    if (data.isNotEmpty && data.first == 0) return const BinaryDocument();
    final text = utf8.decode(data);
    return switch (format) {
      DocumentFormat.text => TextDocument(text, truncated: text == 'big'),
      _ => RichDocument(const [
        RichBlock(HeadingBlock(1), [RichSpan('Plan')]),
        RichBlock(ParagraphBlock(), [
          RichSpan('See '),
          RichSpan('the site', link: 'https://oxisoft.io'),
        ]),
      ], text),
    };
  }
}

Future<(FakeFileActions, _FakeReader)> _open(
  WidgetTester tester, {
  String log = 'line one\nline two',
  Size size = const Size(1200, 800),
}) async {
  MediaEntry entry(String id, MediaInfo media, int minute) => MediaEntry(
    id: id,
    sender: '@bob:acme.com',
    senderName: 'Bob',
    time: DateTime(2026, 12, 6, 12, minute),
    media: media,
  );
  final session = FakeSession(
    userId: _me,
    rooms: const [Room(id: _room, name: 'Team')],
  );
  session.timelines[_room] = FakeTimeline(
    ownUserId: _me,
    entries: [
      entry('notes', _notes, 1),
      entry('log', _log, 2),
      entry('bin', _fakeText, 3),
    ],
  );
  session.pictures.addAll({
    'notes': Uint8List.fromList(
      utf8.encode('# Plan\n\nSee [the site](https://oxisoft.io)'),
    ),
    'log': Uint8List.fromList(utf8.encode(log)),
    'bin': Uint8List.fromList([0, 1, 2]),
  });
  final files = FakeFileActions();
  final reader = _FakeReader();
  await pumpApp(
    tester,
    FakeMatrixClientFactory(saved: [session]),
    size: size,
    files: files,
    documents: reader,
  );
  await tester.tap(find.text('Team'));
  await tester.pumpAndSettle();
  return (files, reader);
}

Finder _key(String key) => find.byKey(Key(key));

void main() {
  group('which files show in the app', () {
    DocumentFormat? of(String name, {String? type, int? size}) =>
        documentFormatOf(
          MediaInfo(
            kind: MediaKind.file,
            source: 's',
            filename: name,
            mimeType: type,
            size: size,
          ),
        );

    test('by extension, then by type', () {
      expect(of('README.md'), DocumentFormat.markdown);
      expect(of('page.HTML'), DocumentFormat.html);
      expect(of('data.json'), DocumentFormat.text);
      expect(
        of('notes', type: 'text/plain; charset=utf-8'),
        DocumentFormat.text,
      );
      expect(of('x', type: 'text/markdown'), DocumentFormat.markdown);
      expect(
        of('contract.pdf', type: 'application/pdf'),
        isNull,
      ); // the PDF viewer's
      expect(of('app.exe'), isNull);
    });

    test('a huge file opens in another app', () {
      expect(of('dump.log', size: documentDownloadLimit + 1), isNull);
      expect(of('dump.log', size: documentDownloadLimit), DocumentFormat.text);
    });

    test('only files: an image named .txt is still an image', () {
      expect(
        documentFormatOf(
          const MediaInfo(
            kind: MediaKind.image,
            source: 's',
            filename: 'a.txt',
          ),
        ),
        isNull,
      );
    });
  });

  testWidgets('a Markdown file opens formatted in the app, shows its source, '
      'and asks before following a link', (tester) async {
    final (files, reader) = await _open(tester);
    await tester.tap(find.text('notes.md'));
    await tester.pumpAndSettle();
    expect(_key('document.viewer'), findsOneWidget);
    expect(reader.formats, [DocumentFormat.markdown]);
    expect(find.text('Plan'), findsOneWidget);
    expect(files.launched, isEmpty);

    await tester.tap(find.textContaining('the site'));
    await tester.pumpAndSettle();
    expect(_key('document.linkConfirm'), findsOneWidget);
    expect(find.text('https://oxisoft.io'), findsOneWidget);
    await tester.tap(_key('document.linkOpen'));
    await tester.pumpAndSettle();
    expect(files.launched, [Uri.parse('https://oxisoft.io')]);

    await tester.tap(_key('document.source'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('[the site](https://oxisoft.io)'),
      findsOneWidget,
    );
  });

  testWidgets('a text file shows as it is; Open in another app still works', (
    tester,
  ) async {
    final (files, _) = await _open(tester);
    await tester.tap(find.text('server.log'));
    await tester.pumpAndSettle();
    expect(find.textContaining('line one\nline two'), findsOneWidget);
    expect(_key('document.source'), findsNothing);
    expect(_key('document.truncated'), findsNothing);
    await tester.tap(_key('document.openElsewhere'));
    await tester.pumpAndSettle();
    expect(files.launched.single.path, endsWith('server.log'));
  });

  testWidgets('a cut file says only its start is shown', (tester) async {
    await _open(tester, log: 'big');
    await tester.tap(find.text('server.log'));
    await tester.pumpAndSettle();
    expect(_key('document.truncated'), findsOneWidget);
  });

  testWidgets('a binary file with a text name isn’t shown as text', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('firmware.txt'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file isn’t text; open it in another app.'),
      findsOneWidget,
    );
  });

  testWidgets('on a phone, Save and Open are in a menu', (tester) async {
    final (files, _) = await _open(tester, size: const Size(393, 851));
    await tester.tap(find.text('server.log'));
    await tester.pumpAndSettle();
    expect(_key('document.openElsewhere'), findsNothing);
    await tester.tap(_key('document.more'));
    await tester.pumpAndSettle();
    await tester.tap(_key('document.openElsewhere'));
    await tester.pumpAndSettle();
    expect(files.launched.single.path, endsWith('server.log'));
  });
}

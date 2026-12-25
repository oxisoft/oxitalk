import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/features/chat/pdf_viewer.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'support/app.dart';

const _me = '@me:acme.com';
const _room = '!team:acme.com';

const _contract = MediaInfo(
  kind: MediaKind.file,
  source: 'contract',
  filename: 'contract.pdf',
  mimeType: 'application/pdf',
  size: 5,
);

/// Stands in for the PDFium view: shows the file and offers the hooks as buttons.
PdfViewHooks? _hooks;
String? _password;

Widget _pages(Uint8List data, String name, PdfViewHooks hooks) {
  _hooks = hooks;
  return Column(
    children: [
      Text('PDF $name (${data.length} bytes)', key: const Key('pdf.pages')),
      TextButton(
        key: const Key('test.link'),
        onPressed: () => hooks.onLink('https://oxisoft.io/terms'),
        child: const Text('link'),
      ),
      TextButton(
        key: const Key('test.password'),
        onPressed: () async => _password = await hooks.askPassword(),
        child: const Text('password'),
      ),
    ],
  );
}

Future<FakeFileActions> _open(
  WidgetTester tester, {
  Size size = const Size(1200, 800),
  MediaInfo media = _contract,
}) async {
  final session = FakeSession(
    userId: _me,
    rooms: const [Room(id: _room, name: 'Team')],
  );
  session.timelines[_room] = FakeTimeline(
    ownUserId: _me,
    entries: [
      MediaEntry(
        id: 'pdf',
        sender: '@bob:acme.com',
        senderName: 'Bob',
        time: DateTime(2026, 12, 22, 12),
        media: media,
      ),
    ],
  );
  session.pictures[media.source] = Uint8List.fromList([37, 80, 68, 70, 45]);
  final files = FakeFileActions();
  await pumpApp(
    tester,
    FakeMatrixClientFactory(saved: [session]),
    size: size,
    files: files,
    pdfPages: _pages,
  );
  await tester.tap(find.text('Team'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('media.${media.source.hashCode}')));
  await tester.pumpAndSettle();
  return files;
}

Finder _key(String key) => find.byKey(Key(key));

void main() {
  setUp(() {
    _hooks = null;
    _password = null;
  });

  test('which files are PDFs the app shows', () {
    bool pdf(
      String name, {
      String? type,
      int? size,
      MediaKind kind = MediaKind.file,
    }) => isPdfMedia(
      MediaInfo(
        kind: kind,
        source: 's',
        filename: name,
        mimeType: type,
        size: size,
      ),
    );
    expect(pdf('Contract.PDF'), isTrue);
    expect(pdf('scan', type: 'application/pdf'), isTrue);
    expect(pdf('scan', type: 'application/pdf; charset=binary'), isTrue);
    expect(pdf('notes.md'), isFalse);
    expect(pdf('big.pdf', size: pdfViewLimit + 1), isFalse);
    expect(pdf('big.pdf', size: pdfViewLimit), isTrue);
    expect(pdf('photo.pdf', kind: MediaKind.image), isFalse);
  });

  testWidgets('a PDF opens in the app with its bytes and the file actions', (
    tester,
  ) async {
    final files = await _open(tester);
    expect(_key('pdf.viewer'), findsOneWidget);
    expect(find.text('PDF contract.pdf (5 bytes)'), findsOneWidget);
    expect(find.text('contract.pdf'), findsWidgets);
    expect(files.launched, isEmpty); // not handed to another app

    await tester.tap(_key('pdf.openElsewhere'));
    await tester.pumpAndSettle();
    expect(files.launched, hasLength(1));
  });

  testWidgets('a link in the PDF is shown before it opens', (tester) async {
    final files = await _open(tester);
    await tester.tap(_key('test.link'));
    await tester.pumpAndSettle();
    expect(_key('document.linkConfirm'), findsOneWidget);
    expect(find.text('https://oxisoft.io/terms'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(files.launched, isEmpty);

    await tester.tap(_key('test.link'));
    await tester.pumpAndSettle();
    await tester.tap(_key('document.linkOpen'));
    await tester.pumpAndSettle();
    expect(files.launched, [Uri.parse('https://oxisoft.io/terms')]);
  });

  testWidgets('a protected PDF asks for the password', (tester) async {
    await _open(tester);
    await tester.tap(_key('test.password'));
    await tester.pumpAndSettle();
    expect(_key('pdf.password'), findsOneWidget);
    await tester.enterText(_key('pdf.passwordField'), 'secret');
    await tester.tap(_key('pdf.passwordOpen'));
    await tester.pumpAndSettle();
    expect(_password, 'secret');

    await tester.tap(_key('test.password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(_password, isNull);
  });

  testWidgets('on a phone Save and Open are in the menu', (tester) async {
    final files = await _open(tester, size: const Size(390, 800));
    expect(_key('pdf.openElsewhere'), findsNothing);
    await tester.tap(_key('pdf.more'));
    await tester.pumpAndSettle();
    await tester.tap(_key('pdf.openElsewhere'));
    await tester.pumpAndSettle();
    expect(files.launched, hasLength(1));
  });

  testWidgets('a PDF over the size limit goes to another app', (tester) async {
    final files = await _open(
      tester,
      media: const MediaInfo(
        kind: MediaKind.file,
        source: 'huge',
        filename: 'huge.pdf',
        size: pdfViewLimit + 1,
      ),
    );
    expect(_key('pdf.viewer'), findsNothing);
    expect(_hooks, isNull);
    expect(files.launched, hasLength(1));
  });
}

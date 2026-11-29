import 'dart:io';

import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oxitalk/src/app/file_actions.dart';
import 'package:oxitalk/src/features/chat/emoji.dart';
import 'package:oxitalk/src/matrix/api/matrix.dart';
import 'package:oxitalk/src/matrix/fakes/fakes.dart';

import 'support/app.dart';
import 'support/png.dart';

const _wide = Size(1400, 900);
const _me = '@me:acme.com';
const _bob = '@bob:acme.com';
const _room = '!team:acme.com';

MessageEntry _message(
  String id,
  String body, {
  String sender = _bob,
  int minute = 0,
  EventMeta? meta,
  SendState sendState = SendState.sent,
}) => MessageEntry(
  id: id,
  sender: sender,
  senderName: sender == _bob ? 'Bob' : 'Me',
  time: DateTime(2026, 10, 20, 9, minute),
  body: body,
  isOwn: sender == _me,
  sendState: sendState,
  meta: meta ?? EventMeta(eventId: '\$$id', isEditable: sender == _me),
);

/// A chat with [entries] (by default, one message from Bob and one of the user's), opened.
Future<(FakeSession, FakeTimeline, FakeFileActions)> _open(
  WidgetTester tester, {
  List<TimelineEntry>? entries,
}) async {
  final timeline = FakeTimeline(
    ownUserId: _me,
    entries:
        entries ??
        [
          _message('hello', 'Hello there'),
          _message('mine', 'My message', sender: _me, minute: 1),
        ],
  );
  final session = FakeSession(
    userId: _me,
    rooms: const [
      Room(id: _room, name: 'Team'),
      Room(id: '!other:acme.com', name: 'Other team'),
    ],
  );
  session.timelines[_room] = timeline;
  final files = FakeFileActions();
  await pumpApp(
    tester,
    FakeMatrixClientFactory(saved: [session]),
    size: _wide,
    files: files,
  );
  await tester.tap(find.text('Team'));
  await tester.pumpAndSettle();
  return (session, timeline, files);
}

/// Moves the mouse over the message with [text], showing its toolbar.
Future<void> _hover(WidgetTester tester, String text) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(find.text(text)));
  await tester.pumpAndSettle();
}

/// Opens the More menu of the message with [text] and picks [item].
Future<void> _more(WidgetTester tester, String text, String item) async {
  await _hover(tester, text);
  await tester.tap(find.byKey(const Key('hover.more')).hitTestable().first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  group('reactions', () {
    testWidgets('show under the message with counts; a click gives or takes '
        'back the user’s', (tester) async {
      final (_, timeline, _) = await _open(
        tester,
        entries: [
          _message(
            'hello',
            'Hello there',
            meta: const EventMeta(
              eventId: r'$hello',
              reactions: [
                Reaction('👍', [_bob, _me], mine: true),
                Reaction('🎉', [_bob]),
              ],
            ),
          ),
        ],
      );
      // A count shows from two up only.
      expect(find.text('👍'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('🎉'), findsOneWidget);
      expect(find.byKey(const Key('reactionChip.🎉.count')), findsNothing);
      expect(find.text('1'), findsNothing);

      await tester.tap(find.byKey(const Key('reactionChip.🎉')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'react $hello 🎉']);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('reactionChip.🎉.count')))
            .data,
        '2',
      );
    });

    testWidgets('a count is smaller and quieter than its emoji, so 3️⃣ 2 '
        'reads right; the user’s own count is in the text colour', (
      tester,
    ) async {
      await _open(
        tester,
        entries: [
          _message(
            'hello',
            'Hello there',
            meta: const EventMeta(
              eventId: r'$hello',
              reactions: [
                Reaction('3️⃣', [_bob, _me], mine: true),
                Reaction('👀', [_bob, '@carol:acme.com']),
              ],
            ),
          ),
        ],
      );
      final emoji = tester.widget<Text>(
        find.byKey(const Key('reactionChip.3️⃣.emoji')),
      );
      final count = tester.widget<Text>(
        find.byKey(const Key('reactionChip.3️⃣.count')),
      );
      final ratio = count.style!.fontSize! / emoji.style!.fontSize!;
      expect(ratio, inInclusiveRange(0.70, 0.75));
      final theme = Theme.of(
        tester.element(find.byKey(const Key('reactionChip.3️⃣'))),
      );
      // The user's own count is in the text colour, the others' muted.
      expect(count.style!.color, theme.colorScheme.onSurface);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('reactionChip.👀.count')))
            .style!
            .color,
        theme.colorScheme.onSurfaceVariant,
      );
      expect(
        tester.getSize(find.byKey(const Key('reactionChip.3️⃣.count'))).height,
        lessThan(
          tester
              .getSize(find.byKey(const Key('reactionChip.3️⃣.emoji')))
              .height,
        ),
      );
      // Every chip is the same quiet grey: the count marks the user's own.
      Color chipColor(String key) =>
          tester.widget<Material>(find.byKey(Key('reactionChip.$key'))).color!;
      expect(chipColor('3️⃣'), chipColor('👀'));
    });

    testWidgets('the toolbar’s React offers the quick ones and remembers the '
        'one used', (tester) async {
      final (session, timeline, _) = await _open(tester);
      await _hover(tester, 'Hello there');
      await tester.tap(
        find.byKey(const Key('hover.react')).hitTestable().first,
      );
      await tester.pumpAndSettle();
      for (final emoji in quickReactions) {
        expect(find.byKey(Key('reaction.$emoji')), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('reaction.❤️')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'react $hello ❤️']);
      expect(session.recent, ['❤️']);
      expect(find.byKey(const Key('reactionChip.❤️')), findsOneWidget);
      expect(find.byKey(const Key('reactionChip.❤️.count')), findsNothing);
    }, variant: desktop);
  });

  group('composer emoji picker', () {
    testWidgets('a line of the recent emojis sits under the picker, as many '
        'as fit; a tap inserts one and counts it', (tester) async {
      final (session, _, _) = await _open(tester);
      // More than one line holds, the last used first.
      session.recent.addAll([
        '🚀', '😂', '👍', '🎉', '❤️', '🙏', '😮', '😢', '🔥', '✅', '👀', //
        '🤔', '💯', '🙌', '😎', '🥳',
      ]);
      await tester.tap(find.byKey(const Key('composer.emoji')));
      await tester.pumpAndSettle();
      final row = find.byKey(const Key('emoji.recent'));
      expect(row, findsOneWidget);
      // The line is the picker's last, at the dialog's bottom.
      final dialog = tester.getRect(
        find.byKey(const Key('composer.emojiPicker')),
      );
      final line = tester.getRect(row);
      expect(line.bottom, lessThanOrEqualTo(dialog.bottom));
      expect(line.height, lessThan(50));
      // 380 wide: the icon, then 8 of 40 each; the rest wait for a wider window.
      final shown = [
        for (final emoji in session.recent)
          if (find.byKey(Key('emoji.recent.$emoji')).evaluate().isNotEmpty)
            emoji,
      ];
      expect(shown, session.recent.take(8).toList());
      for (final emoji in shown) {
        final cell = tester.getRect(find.byKey(Key('emoji.recent.$emoji')));
        expect(cell.top, greaterThanOrEqualTo(line.top), reason: 'one line');
        expect(cell.bottom, lessThanOrEqualTo(line.bottom), reason: 'one line');
      }

      await tester.tap(find.byKey(const Key('emoji.recent.🎉')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.emojiPicker')), findsNothing);
      final field = tester.widget<TextField>(
        find.byKey(const Key('composer.text')),
      );
      expect(field.controller!.text, '🎉');
      // Counted: it moves to the front of the account's list.
      expect(session.recent.first, '🎉');
    });

    testWidgets('without recent emojis there is no such line; a pick from the '
        'picker starts the list', (tester) async {
      final (session, _, _) = await _open(tester);
      await tester.tap(find.byKey(const Key('composer.emoji')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.emojiPicker')), findsOneWidget);
      expect(find.byKey(const Key('emoji.recent')), findsNothing);
      await tester.tap(find.text('😀').first);
      await tester.pumpAndSettle();
      expect(session.recent, ['😀']);
    });

    testWidgets('the reaction dialog’s full picker has no recent line of its '
        'own', (tester) async {
      final (session, _, _) = await _open(tester);
      session.recent.addAll(['🚀', '🔥']);
      await _hover(tester, 'Hello there');
      await tester.tap(
        find.byKey(const Key('hover.react')).hitTestable().first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reaction.🚀')), findsOneWidget);
      await tester.tap(find.byKey(const Key('reaction.more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('emoji.recent')), findsNothing);
    }, variant: desktop);
  });

  group('reply', () {
    testWidgets('the toolbar’s Reply shows what is answered; sending replies', (
      tester,
    ) async {
      final (_, timeline, _) = await _open(tester);
      await _hover(tester, 'Hello there');
      await tester.tap(
        find.byKey(const Key('hover.reply')).hitTestable().first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Replying to Bob'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('composer.text')), 'Hi Bob');
      // The microphone gives way to Send once there is text.
      await tester.pump();
      await tester.tap(find.byKey(const Key('composer.send')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'reply $hello Hi Bob']);
      expect(find.byKey(const Key('composer.mode')), findsNothing);
    }, variant: desktop);

    testWidgets('Esc stops replying', (tester) async {
      final (_, timeline, _) = await _open(tester);
      await _more(tester, 'Hello there', 'Reply');
      expect(find.byKey(const Key('composer.mode')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.mode')), findsNothing);
      await tester.enterText(find.byKey(const Key('composer.text')), 'New');
      // The microphone gives way to Send once there is text.
      await tester.pump();
      await tester.tap(find.byKey(const Key('composer.send')));
      await tester.pumpAndSettle();
      expect(timeline.calls, isEmpty);
      expect(find.text('New'), findsOneWidget);
    }, variant: desktop);

    testWidgets('a reply shows the message it answers', (tester) async {
      await _open(
        tester,
        entries: [
          _message('hello', 'Hello there'),
          _message(
            'answer',
            'General Kenobi',
            sender: _me,
            minute: 1,
            meta: const EventMeta(
              eventId: r'$answer',
              inReplyTo: ReplyQuote(
                eventId: r'$hello',
                sender: _bob,
                senderName: 'Bob',
                text: 'Hello there',
              ),
            ),
          ),
        ],
      );
      final quote = find.byKey(const Key('message.quote'));
      expect(
        find.descendant(of: quote, matching: find.text('Hello there')),
        findsOneWidget,
      );
      await tester.tap(quote);
      await tester.pumpAndSettle();
    });
  });

  group('edit, delete, forward', () {
    testWidgets('Edit puts the text in the box; Save changes it', (
      tester,
    ) async {
      final (_, timeline, _) = await _open(tester);
      await _more(tester, 'My message', 'Edit');
      expect(find.text('Editing'), findsOneWidget);
      final box = find.byKey(const Key('composer.text'));
      expect(tester.widget<TextField>(box).controller!.text, 'My message');

      await tester.enterText(box, 'My better message');
      await tester.tap(find.byKey(const Key('composer.send')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'edit $mine My better message']);
    }, variant: desktop);

    testWidgets('Up in an empty box edits my last text message; Esc stops', (
      tester,
    ) async {
      final (_, timeline, _) = await _open(tester);
      final box = find.byKey(const Key('composer.text'));
      await tester.tap(box);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.text('Editing'), findsOneWidget);
      expect(tester.widget<TextField>(box).controller!.text, 'My message');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.mode')), findsNothing);
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
      expect(timeline.calls, isEmpty);
    }, variant: desktop);

    testWidgets('Up passes over my photos, deleted messages and the others’', (
      tester,
    ) async {
      await _open(
        tester,
        entries: [
          _message('older', 'Older text', sender: _me),
          _message('hello', 'Hello there', minute: 1),
          MediaEntry(
            id: 'photo',
            sender: _me,
            time: DateTime(2026, 10, 20, 9, 2),
            isOwn: true,
            media: const MediaInfo(
              kind: MediaKind.image,
              source: 'mxc://acme.com/photo',
              filename: 'photo.jpg',
            ),
            meta: const EventMeta(eventId: r'$photo', isEditable: true),
          ),
          RedactedEntry(
            id: 'gone',
            sender: _me,
            time: DateTime(2026, 10, 20, 9, 3),
            meta: const EventMeta(eventId: r'$gone'),
          ),
          _message('bob', 'Last from Bob', minute: 4),
        ],
      );
      final box = find.byKey(const Key('composer.text'));
      await tester.tap(box);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.text('Editing'), findsOneWidget);
      expect(tester.widget<TextField>(box).controller!.text, 'Older text');
    }, variant: desktop);

    testWidgets('Up with text in the box edits nothing', (tester) async {
      await _open(tester);
      final box = find.byKey(const Key('composer.text'));
      await tester.enterText(box, 'Draft');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.mode')), findsNothing);
      expect(tester.widget<TextField>(box).controller!.text, 'Draft');
    }, variant: desktop);

    testWidgets('Up with no text message of mine edits nothing', (
      tester,
    ) async {
      await _open(tester, entries: [_message('hello', 'Hello there')]);
      final box = find.byKey(const Key('composer.text'));
      await tester.tap(box);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('composer.mode')), findsNothing);
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
    }, variant: desktop);

    testWidgets('someone else’s message has no Edit and, for a member, no '
        'Delete', (tester) async {
      await _open(tester);
      await _hover(tester, 'Hello there');
      await tester.tap(find.byKey(const Key('hover.more')).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    }, variant: desktop);

    testWidgets('Delete asks first, then deletes', (tester) async {
      final (_, timeline, _) = await _open(tester);
      await _more(tester, 'My message', 'Delete');
      expect(find.text('Delete this message?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('message.deleteConfirm')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'redact $mine']);
    }, variant: desktop);

    testWidgets('Forward sends it to the picked chat', (tester) async {
      final (_, timeline, _) = await _open(tester);
      await _more(tester, 'Hello there', 'Forward…');
      await tester.enterText(find.byKey(const Key('forward.search')), 'other');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('forward.$_room')), findsNothing);
      await tester.tap(find.byKey(const Key('forward.!other:acme.com')));
      await tester.pumpAndSettle();
      expect(timeline.calls, [r'forward $hello !other:acme.com']);
      expect(find.text('Forwarded to Other team'), findsOneWidget);
    }, variant: desktop);

    testWidgets('deleted and edited messages say so', (tester) async {
      await _open(
        tester,
        entries: [
          RedactedEntry(
            id: 'gone',
            sender: _bob,
            time: DateTime(2026, 10, 20, 9),
            meta: const EventMeta(eventId: r'$gone'),
          ),
          _message(
            'fixed',
            'Fixed typo',
            minute: 1,
            meta: const EventMeta(eventId: r'$fixed', isEdited: true),
          ),
        ],
      );
      expect(find.text('Message deleted'), findsOneWidget);
      expect(find.text('edited'), findsOneWidget);
    });

    testWidgets('a failed message can be sent again or removed', (
      tester,
    ) async {
      final (_, timeline, _) = await _open(
        tester,
        entries: [
          _message(
            'local',
            'Lost in space',
            sender: _me,
            sendState: SendState.failed,
            meta: const EventMeta(transactionId: 'txn1'),
          ),
        ],
      );
      await tester.tap(find.byKey(const Key('message.retry')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('message.remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('message.deleteConfirm')));
      await tester.pumpAndSettle();
      expect(timeline.calls, ['retry txn1', 'redact txn1']);
    });
  });

  group('files', () {
    testWidgets('📎 picks files; the dialog sends them in order, the caption '
        'with the last, compressed', (tester) async {
      final (_, timeline, files) = await _open(tester);
      files.picked = [
        PendingFile('beach.png', 'image/png', png),
        PendingFile('notes.txt', 'text/plain', png),
      ];
      await tester.tap(find.byKey(const Key('composer.attach')));
      await tester.pumpAndSettle();
      expect(find.text('Send 2 files'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('send.caption')), 'Holiday');
      await tester.tap(find.byKey(const Key('send.confirm')));
      await tester.pumpAndSettle();
      expect(timeline.files, {
        'beach.png': (null, true),
        'notes.txt': ('Holiday', true),
      });
    }, variant: desktop);

    testWidgets(
      'on a phone the paperclip asks what to attach: gallery, camera, video, file',
      (tester) async {
        final (_, timeline, files) = await _open(tester);
        files
          ..pickedMedia = [PendingFile('beach.jpg', 'image/jpeg', png)]
          ..photo = [PendingFile('shot.jpg', 'image/jpeg', png)]
          ..video = [PendingFile('clip.mp4', 'video/mp4', png)]
          ..picked = [PendingFile('notes.txt', 'text/plain', png)];
        for (final (source, name) in [
          ('gallery', 'beach.jpg'),
          ('photo', 'shot.jpg'),
          ('video', 'clip.mp4'),
          ('file', 'notes.txt'),
        ]) {
          await tester.tap(find.byKey(const Key('composer.attach')));
          await tester.pumpAndSettle();
          expect(find.text('Gallery'), findsOneWidget);
          expect(find.text('Camera'), findsOneWidget);
          await tester.tap(find.byKey(Key('attach.$source')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('send.confirm')));
          await tester.pumpAndSettle();
          expect(timeline.files.keys, contains(name), reason: source);
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets(
      'several photos from the gallery: all in the dialog, sent in order, the '
      'caption only on the last',
      (tester) async {
        final (_, timeline, files) = await _open(tester);
        files.pickedMedia = [
          PendingFile('one.jpg', 'image/jpeg', png),
          PendingFile('two.jpg', 'image/jpeg', png),
          PendingFile('three.jpg', 'image/jpeg', png),
        ];
        await tester.tap(find.byKey(const Key('composer.attach')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attach.gallery')));
        await tester.pumpAndSettle();
        expect(find.text('Send 3 photos'), findsOneWidget);
        for (var index = 0; index < 3; index++) {
          expect(find.byKey(Key('send.file.$index')), findsOneWidget);
        }
        await tester.enterText(find.byKey(const Key('send.caption')), 'Trip');
        await tester.tap(find.byKey(const Key('send.confirm')));
        await tester.pumpAndSettle();
        expect(timeline.files.keys, ['one.jpg', 'two.jpg', 'three.jpg']);
        expect(timeline.files, {
          'one.jpg': (null, true),
          'two.jpg': (null, true),
          'three.jpg': ('Trip', true),
        });
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets(
      'a photo taken out of the dialog is not sent; the caption goes on the '
      'new last one',
      (tester) async {
        final (_, timeline, files) = await _open(tester);
        files.pickedMedia = [
          PendingFile('one.jpg', 'image/jpeg', png),
          PendingFile('two.jpg', 'image/jpeg', png),
          PendingFile('three.jpg', 'image/jpeg', png),
        ];
        await tester.tap(find.byKey(const Key('composer.attach')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attach.gallery')));
        await tester.pumpAndSettle();
        // The last one out: the caption moves to the one before it.
        await tester.tap(find.byKey(const Key('send.remove.2')));
        await tester.pumpAndSettle();
        expect(find.text('Send 2 photos'), findsOneWidget);
        expect(find.byKey(const Key('send.file.2')), findsNothing);
        await tester.enterText(find.byKey(const Key('send.caption')), 'Trip');
        await tester.tap(find.byKey(const Key('send.confirm')));
        await tester.pumpAndSettle();
        expect(timeline.files, {
          'one.jpg': (null, true),
          'two.jpg': ('Trip', true),
        });
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets('taking all but one out leaves the one-photo dialog', (
      tester,
    ) async {
      final (_, timeline, files) = await _open(tester);
      files.picked = [
        PendingFile('one.png', 'image/png', png),
        PendingFile('two.png', 'image/png', png),
      ];
      await tester.tap(find.byKey(const Key('composer.attach')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('send.remove.0')));
      await tester.pumpAndSettle();
      expect(find.text('Send photo'), findsOneWidget);
      expect(find.byKey(const Key('send.strip')), findsNothing);
      await tester.tap(find.byKey(const Key('send.confirm')));
      await tester.pumpAndSettle();
      expect(timeline.files.keys, ['two.png']);
    }, variant: desktop);

    testWidgets('a pick that fails says so instead of doing nothing', (
      tester,
    ) async {
      final (_, timeline, files) = await _open(tester);
      files.pickError = const FileSystemException('Cannot open file', '/x');
      await tester.tap(find.byKey(const Key('composer.attach')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Can’t attach'), findsOneWidget);
      expect(find.byKey(const Key('sendFiles')), findsNothing);
      expect(timeline.files, isEmpty);
    }, variant: desktop);

    testWidgets('closing the attach sheet sends nothing', (tester) async {
      final (_, timeline, files) = await _open(tester);
      files.picked = [PendingFile('notes.txt', 'text/plain', png)];
      await tester.tap(find.byKey(const Key('composer.attach')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('attach.file')), findsNothing);
      expect(find.byKey(const Key('sendFiles')), findsNothing);
      expect(timeline.files, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('a pasted image goes to the same dialog; Compress can be off', (
      tester,
    ) async {
      final (_, timeline, files) = await _open(tester);
      files.clipboard = png;
      await tester.tap(find.byKey(const Key('composer.text')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Send photo'), findsOneWidget);
      await tester.tap(find.byKey(const Key('send.compress')));
      await tester.tap(find.byKey(const Key('send.confirm')));
      await tester.pumpAndSettle();
      expect(timeline.files, {'pasted.png': (null, false)});
    });

    testWidgets('Enter in the caption sends; Shift+Enter makes a new line', (
      tester,
    ) async {
      final (_, timeline, files) = await _open(tester);
      files.picked = [PendingFile('beach.png', 'image/png', png)];
      await tester.tap(find.byKey(const Key('composer.attach')));
      await tester.pumpAndSettle();
      // Compress sits on the buttons' row, at its start.
      final compress = tester.getCenter(find.byKey(const Key('send.compress')));
      final send = tester.getCenter(find.byKey(const Key('send.confirm')));
      expect((compress.dy - send.dy).abs(), lessThan(8));
      expect(compress.dx, lessThan(send.dx));
      await tester.enterText(find.byKey(const Key('send.caption')), 'Sea');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sendFiles')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sendFiles')), findsNothing);
      expect(timeline.files.keys, ['beach.png']);
      expect(timeline.files['beach.png']!.$1, startsWith('Sea'));
    }, variant: desktop);

    testWidgets('an upload shows its progress', (tester) async {
      await _open(
        tester,
        entries: [
          MediaEntry(
            id: 'up',
            sender: _me,
            time: DateTime(2026, 10, 20, 9),
            isOwn: true,
            sendState: SendState.sending,
            media: const MediaInfo(
              kind: MediaKind.file,
              source: 'local',
              filename: 'big.zip',
            ),
            meta: const EventMeta(transactionId: 'txn2', uploadPercent: 40),
          ),
        ],
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const Key('message.upload')),
      );
      expect(bar.value, 0.4);
    });
  });

  testWidgets('a message of only emojis shows big, without a bubble', (
    tester,
  ) async {
    await _open(tester, entries: [_message('party', '🎉🎉')]);
    expect(tester.widget<Text>(find.text('🎉🎉')).style?.fontSize, 40);
  });

  test('emoji-only messages are told apart', () {
    expect(isEmojiOnly('👍'), isTrue);
    expect(isEmojiOnly('🇵🇱 ❤️'), isTrue);
    expect(isEmojiOnly('👨‍👩‍👧'), isTrue);
    expect(isEmojiOnly('1️⃣'), isTrue);
    expect(isEmojiOnly('👍👍👍👍'), isFalse);
    expect(isEmojiOnly('ok 👍'), isFalse);
    expect(isEmojiOnly('12'), isFalse);
    expect(isEmojiOnly(''), isFalse);
  });
}

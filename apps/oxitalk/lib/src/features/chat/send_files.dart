import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/file_actions.dart';
import '../../app/providers.dart';
import '../../matrix/api/matrix.dart';
import '../../ui/box_sized_image.dart';
import '../../ui/format.dart';

/// Shows [files] with a caption field and, for photos, a Compress switch; on Send, sends
/// them to the chat in the order shown, or with [thread] into that thread. Several files
/// show as a strip of thumbnails, each of which can be taken out. The caption goes with the
/// last file and starts as [caption]. Returns whether the user pressed Send.
Future<bool> confirmAndSendFiles(
  BuildContext context,
  WidgetRef ref, {
  required String account,
  required String roomId,
  required List<PendingFile> files,
  String? thread,
  String caption = '',
}) async {
  if (files.isEmpty) return false;
  final messenger = ScaffoldMessenger.of(context);
  final choice = await showDialog<SendChoice>(
    context: context,
    builder: (_) => _SendFilesDialog(files: files, caption: caption),
  );
  final timeline = ref
      .read(roomTimelineProvider(account, roomId, thread: thread))
      .value;
  final markdown = ref.read(useMarkdownProvider);
  if (choice == null || timeline == null) return false;
  final chosen = choice.files;
  for (final (index, file) in chosen.indexed) {
    try {
      await timeline.sendFile(
        file.bytes,
        filename: file.name,
        mimeType: file.mimeType,
        caption: index == chosen.length - 1 && choice.caption.isNotEmpty
            ? choice.caption
            : null,
        compress: choice.compress,
        markdown: markdown,
      );
    } on MatrixFailure catch (failure) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Can’t send ${file.name}: ${failure.kind.name}'),
        ),
      );
    }
  }
  return true;
}

/// What the send dialog answers on Send: the files left in it, in order, the caption (for
/// the last file) and whether photos are compressed.
typedef SendChoice = ({List<PendingFile> files, String caption, bool compress});

class _SendFilesDialog extends StatefulWidget {
  const _SendFilesDialog({required this.files, this.caption = ''});

  final List<PendingFile> files;

  /// What the caption field starts with: the message box's draft when an image is pasted.
  final String caption;

  @override
  State<_SendFilesDialog> createState() => _SendFilesDialogState();
}

class _SendFilesDialogState extends State<_SendFilesDialog> {
  late final _caption = TextEditingController(text: widget.caption);
  late final _files = [...widget.files];
  var _compress = true;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  void _send() => Navigator.of(context).pop<SendChoice>((
    files: List.unmodifiable(_files),
    caption: _caption.text.trim(),
    compress: _compress,
  ));

  /// Takes the file at [index] out. Only several files show a remove button, so one is
  /// always left; Cancel drops that.
  void _remove(int index) => setState(() => _files.removeAt(index));

  String get _title {
    final files = _files;
    if (files.length == 1) {
      return files.single.isImage ? 'Send photo' : 'Send file';
    }
    return files.every((file) => file.isImage)
        ? 'Send ${files.length} photos'
        : 'Send ${files.length} files';
  }

  @override
  Widget build(BuildContext context) {
    final files = _files;
    final images = files.where((file) => file.isImage).length;
    return AlertDialog(
      key: const Key('sendFiles'),
      title: Text(_title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (files.length == 1)
                _Preview(file: files.single)
              else
                _Strip(files: files, onRemove: _remove),
              const SizedBox(height: 8),
              // Enter sends, as in the message box; Shift+Enter makes a new line.
              CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.enter): _send,
                  const SingleActivator(LogicalKeyboardKey.numpadEnter): _send,
                },
                child: TextField(
                  key: const Key('send.caption'),
                  controller: _caption,
                  autofocus: true,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Caption',
                    helperText: files.length > 1
                        ? 'Goes with the last one'
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // One row: Compress at the start, level with Cancel and Send at the end.
      actions: [
        Row(
          children: [
            // Made smaller rather than pushing the buttons out on a phone.
            Expanded(
              child: images > 0
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _CompressToggle(
                          value: _compress,
                          onChanged: (on) => setState(() => _compress = on),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('send.confirm'),
              onPressed: _send,
              child: const Text('Send'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Several files as a row of thumbnails in the order they are sent, each with a button that
/// takes it out.
class _Strip extends StatelessWidget {
  const _Strip({required this.files, required this.onRemove});

  final List<PendingFile> files;
  final ValueChanged<int> onRemove;

  static const _side = 96.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: _side,
      child: ListView.separated(
        key: const Key('send.strip'),
        scrollDirection: Axis.horizontal,
        itemCount: files.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final file = files[index];
          return SizedBox(
            key: Key('send.file.$index'),
            width: _side,
            height: _side,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: file.isImage
                      // Decoded only as big as the tile, so many photos stay cheap.
                      ? BoxSizedMemoryImage(
                          file.bytes,
                          width: _side,
                          height: _side,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        )
                      : ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.insert_drive_file_outlined),
                                const SizedBox(height: 4),
                                Text(
                                  file.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                PositionedDirectional(
                  top: 2,
                  end: 2,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: Key('send.remove.$index'),
                      customBorder: const CircleBorder(),
                      onTap: () => onRemove(index),
                      child: Tooltip(
                        message: 'Remove ${file.name}',
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.file});

  final PendingFile file;

  @override
  Widget build(BuildContext context) {
    final details = Text(
      '${file.name} · ${fileSize(file.bytes.length)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall,
    );
    if (file.isImage) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                // Decoded only as big as it shows, so a handful of photos picked at once
                // don't take 48 MB of graphics memory each.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final ratio = MediaQuery.devicePixelRatioOf(context);
                    return Image(
                      image: BoxSizedImage(
                        MemoryImage(file.bytes),
                        width:
                            ((constraints.hasBoundedWidth
                                        ? constraints.maxWidth
                                        : 960) *
                                    ratio)
                                .ceil(),
                        height: (240 * ratio).ceil(),
                        cover: false,
                      ),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined, size: 48),
                    );
                  },
                ),
              ),
            ),
            details,
          ],
        ),
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.insert_drive_file_outlined),
      title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(fileSize(file.bytes.length)),
    );
  }
}

/// Compress as a small switch with a short label at the dialog's bottom left; the tooltip
/// says what it does.
class _CompressToggle extends StatelessWidget {
  const _CompressToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Tooltip(
    message:
        'Big photos are made smaller (2048 px, JPEG). Off sends the original '
        'file.',
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: 0.7,
              child: Switch(
                key: const Key('send.compress'),
                value: value,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            Text('Compress', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

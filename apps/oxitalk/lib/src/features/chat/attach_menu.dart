import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Where the files to attach come from.
enum AttachSource {
  gallery,
  photo,
  video,
  file,

  /// A round video message, recorded in the app (phones, where the composer has no room
  /// for its own button).
  videoMessage,
}

/// On a touch screen, what the paperclip opens, as other phone messengers do: a sheet from
/// the bottom that asks what to attach first. `null` if the user closes it. With
/// [videoMessage] it also offers to record a video message.
Future<AttachSource?> showAttachMenu(
  BuildContext context, {
  bool videoMessage = false,
}) {
  unawaited(HapticFeedback.selectionClick());
  return showModalBottomSheet<AttachSource>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => AttachMenu(videoMessage: videoMessage),
  );
}

/// The sheet [showAttachMenu] shows. It pops with the chosen [AttachSource].
class AttachMenu extends StatelessWidget {
  const AttachMenu({this.videoMessage = false, super.key});

  /// Whether to offer recording a video message too.
  final bool videoMessage;

  static const _items = [
    (AttachSource.gallery, Icons.photo_library_outlined, 'Gallery'),
    (AttachSource.photo, Icons.photo_camera_outlined, 'Camera'),
    (AttachSource.video, Icons.videocam_outlined, 'Video'),
    (AttachSource.file, Icons.insert_drive_file_outlined, 'File'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.oxi;
    final items = [
      ..._items,
      if (videoMessage)
        (
          AttachSource.videoMessage,
          Icons.video_camera_front_outlined,
          'Video message',
        ),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          // A label on two lines ("Video message") keeps its circle in line.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (source, icon, label) in items)
              Expanded(
                child: InkWell(
                  key: Key('attach.${source.name}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).pop(source),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: palette.panel2,
                          foregroundColor: palette.text,
                          child: Icon(icon, size: 26),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(color: palette.text, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/saved_files.dart';
import '../../matrix/api/matrix.dart';

/// Shows [file], a saved copy, in the system's file manager.
Future<void> showSavedInFolder(
  BuildContext context,
  WidgetRef ref,
  SavedFile file,
) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await ref.read(fileActionsProvider).showInFolder(file)) {
    messenger.showSnackBar(
      SnackBar(
        content: Text('Can’t show ${file.name}: it is in ${file.place}'),
      ),
    );
  }
}

/// "Show in Finder" (Explorer, Files…) for a chat file saved on this device; nothing for
/// one that isn't.
class ShowInFolderButton extends ConsumerWidget {
  const ShowInFolderButton({
    required this.account,
    required this.media,
    this.color,
    super.key,
  });

  final String account;
  final MediaInfo media;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedFileProvider(account, media.source)).value;
    if (saved == null) return const SizedBox.shrink();
    return IconButton(
      key: const Key('file.showInFolder'),
      tooltip: ref.read(fileActionsProvider).showInFolderLabel,
      color: color,
      icon: const Icon(Icons.folder_open_rounded),
      onPressed: () => unawaited(showSavedInFolder(context, ref, saved)),
    );
  }
}

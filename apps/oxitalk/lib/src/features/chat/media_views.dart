import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/matrix_link.dart';
import '../../app/matrix_links.dart';
import '../../app/providers.dart';
import '../../matrix/api/matrix.dart';
import '../../ui/avatar.dart';
import '../../ui/box_sized_image.dart';
import '../../ui/format.dart';
import '../../ui/rich_text_view.dart';
import '../../ui/svg_view.dart';
import '../../ui/touch.dart';
import 'document_viewer.dart';
import 'pdf_viewer.dart';
import 'saved_file_actions.dart';
import 'video/video_viewer.dart';
import 'voice/audio_player_view.dart';

/// Opens a message's file in the system's app for it: the copy saved on this device if
/// there is one, else downloaded into the cache first.
Future<void> openMedia(
  BuildContext context,
  WidgetRef ref,
  String account,
  MediaInfo media,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final session = ref.read(accountsProvider).value?.byId(account);
  final files = ref.read(fileActionsProvider);
  if (session == null) return;
  if (await ref.read(savedFileProvider(account, media.source).future)
      case final saved?) {
    if (!await files.openSavedFile(saved, media.mimeType)) {
      messenger.showSnackBar(
        SnackBar(content: Text('No app can open ${saved.name}')),
      );
    }
    return;
  }
  try {
    final path = await files.tempPathFor(media.filename);
    await session.saveMedia(media.source, path);
    if (!await files.launch(Uri.file(path))) {
      messenger.showSnackBar(
        SnackBar(content: Text('No app can open ${media.filename}')),
      );
    }
  } on MatrixFailure catch (failure) {
    messenger.showSnackBar(
      SnackBar(content: Text('Can’t open the file: ${failure.kind.name}')),
    );
  }
}

/// Saves a message's file on this device (where the user picks on desktop; Downloads on
/// Android; the Files app on iOS) and remembers where, so it can be shown in the file
/// manager and opened from there.
Future<void> saveMediaAs(
  BuildContext context,
  WidgetRef ref,
  String account,
  MediaInfo media,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final session = ref.read(accountsProvider).value?.byId(account);
  final files = ref.read(fileActionsProvider);
  if (session == null) return;
  try {
    final saved = await files.keepFile(
      media.filename,
      media.mimeType,
      (path) => session.saveMedia(media.source, path),
    );
    if (saved == null) return;
    await ref
        .read(savedFilesStoreProvider)
        .remember(account, media.source, saved);
    ref.invalidate(savedFileProvider(account, media.source));
    messenger.showSnackBar(
      SnackBar(
        content: Text('Saved to ${saved.place}'),
        action: SnackBarAction(
          label: files.showInFolderLabel,
          onPressed: () => unawaited(files.showInFolder(saved)),
        ),
      ),
    );
  } on MatrixFailure catch (failure) {
    messenger.showSnackBar(
      SnackBar(content: Text('Can’t save the file: ${failure.kind.name}')),
    );
  } on Exception {
    // The disk is full, the folder is read-only, Android refused the copy…
    messenger.showSnackBar(
      SnackBar(content: Text('Can’t save ${media.filename}')),
    );
  }
}

/// Puts a message's image on the clipboard, as a PNG, for pasting in another app.
Future<void> copyMediaImage(
  BuildContext context,
  WidgetRef ref,
  String account,
  MediaInfo media,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final session = ref.read(accountsProvider).value?.byId(account);
  final files = ref.read(fileActionsProvider);
  if (session == null) return;
  try {
    final bytes = await session.mediaContent(media.source);
    await files.copyImage(await asPng(bytes));
    messenger.showSnackBar(
      const SnackBar(content: Text('Image copied to the clipboard')),
    );
  } on MatrixFailure catch (failure) {
    messenger.showSnackBar(
      SnackBar(content: Text('Can’t copy the image: ${failure.kind.name}')),
    );
  } on Object {
    messenger.showSnackBar(
      const SnackBar(content: Text('Can’t copy the image')),
    );
  }
}

/// [bytes] as a PNG: as they are if they already are one, else decoded and encoded again
/// (JPEG, WebP, GIF's first frame; an SVG drawn on white), since PNG is what every
/// clipboard takes.
Future<Uint8List> asPng(Uint8List bytes) async {
  if (looksLikeSvg(bytes)) return svgToPng(bytes);
  const magic = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  if (bytes.length > magic.length &&
      [for (var i = 0; i < magic.length; i++) bytes[i] == magic[i]]
          .every((same) => same)) {
    return bytes;
  }
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  if (data == null) throw StateError('not an image');
  return data.buffer.asUint8List();
}

/// What a click on a message's file does: images, and SVG drawings sent as files, open in
/// the viewer, videos play in the app where it has a player, text, Markdown and HTML files
/// show in the app ([DocumentViewer]), the rest opens in the system's app.
void showMedia(
  BuildContext context,
  WidgetRef ref,
  String account,
  MediaInfo media,
) {
  final svg = isSvgMedia(media);
  if (svg && (media.size ?? 0) > svgViewLimit) {
    unawaited(openMedia(context, ref, account, media));
  } else if (media.kind == MediaKind.image || svg) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => ImageViewer(account: account, media: media),
      ),
    );
  } else if ((media.kind == MediaKind.video
          ? ref.read(inlineVideoPlayerProvider)
          : null)
      case final player?) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialog) => VideoViewer(
          account: account,
          media: media,
          player: player,
          onSave: () => unawaited(saveMediaAs(dialog, ref, account, media)),
          onOpenElsewhere: () =>
              unawaited(openMedia(dialog, ref, account, media)),
        ),
      ),
    );
  } else if (isPdfMedia(media)) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialog) => PdfDocumentViewer(
          account: account,
          media: media,
          onSave: () => unawaited(saveMediaAs(dialog, ref, account, media)),
          onOpenElsewhere: () =>
              unawaited(openMedia(dialog, ref, account, media)),
        ),
      ),
    );
  } else if (documentFormatOf(media) case final format?) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialog) => DocumentViewer(
          account: account,
          media: media,
          format: format,
          onSave: () => unawaited(saveMediaAs(dialog, ref, account, media)),
          onOpenElsewhere: () =>
              unawaited(openMedia(dialog, ref, account, media)),
        ),
      ),
    );
  } else {
    unawaited(openMedia(context, ref, account, media));
  }
}

/// A message's file inside its bubble, with the caption under it.
class MediaMessageView extends ConsumerWidget {
  const MediaMessageView({
    required this.account,
    required this.media,
    super.key,
  });

  final String account;
  final MediaInfo media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caption = media.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        switch (media.kind) {
          MediaKind.image || MediaKind.video => MediaPreview(
            account: account,
            media: media,
            maxSize: 320,
            onTap: () => showMedia(context, ref, account, media),
          ),
          MediaKind.audio => AudioMessageView(account: account, media: media),
          MediaKind.file => FileRow(account: account, media: media),
        },
        if (caption != null && caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: switch (media.formattedCaption) {
              final blocks? => RichTextView(
                blocks: blocks,
                onLink: (url) => _openLink(ref, url),
              ),
              null => LinkifiedText(
                text: caption,
                onLink: (url) => _openLink(ref, url),
              ),
            },
          ),
      ],
    );
  }
}

void _openLink(WidgetRef ref, String url) {
  if (isMatrixLink(url)) {
    openMatrixLinkInApp(ref, url);
    return;
  }
  final uri = Uri.tryParse(url);
  if (uri != null) unawaited(ref.read(fileActionsProvider).launch(uri));
}

/// An image or a video's picture, at its shape within [maxSize]; a video gets a ▶ and its
/// length. Loads by itself.
class MediaPreview extends ConsumerWidget {
  const MediaPreview({
    required this.account,
    required this.media,
    required this.maxSize,
    required this.onTap,
    this.square = false,
    super.key,
  });

  final String account;
  final MediaInfo media;
  final double maxSize;
  final VoidCallback onTap;

  /// Cropped to a square, as in a grid.
  final bool square;

  Size get _size {
    if (square) return Size.square(maxSize);
    final width = media.width ?? 4;
    final height = media.height ?? 3;
    final scale = maxSize / (width > height ? width : height);
    // Not narrower than a third of the box, so a tall strip stays tappable.
    return Size(
      (width * scale).clamp(maxSize / 3, maxSize),
      (height * scale).clamp(maxSize / 3, maxSize),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVideo = media.kind == MediaKind.video;
    // A video without an attached thumbnail has no picture to show.
    final picture = isVideo && media.thumbnail == null
        ? null
        : ref.watch(
            mediaThumbnailProvider(account, media.source, media.thumbnail),
          );
    final size = _size;
    final placeholder = ColoredBox(
      color: Colors.black26,
      child: Center(
        child: switch (picture) {
          AsyncError() => const Icon(Icons.broken_image_outlined),
          AsyncLoading() => const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          _ => null,
        },
      ),
    );
    final bytes = picture?.value;
    return Semantics(
      button: true,
      label: media.filename,
      child: GestureDetector(
        key: Key('media.${media.source.hashCode}'),
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(square ? 4 : 10),
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (bytes != null)
                  _PlaysOnHover(
                    // A GIF without a still thumbnail shows (and moves) as it is.
                    enabled:
                        media.mimeType == 'image/gif' &&
                        media.thumbnail == null,
                    child: _Picture(
                      bytes: bytes,
                      size: size,
                      fallback: placeholder,
                    ),
                  )
                else
                  placeholder,
                if (isVideo) ...[
                  const Center(
                    child: IconAvatar(
                      icon: Icons.play_arrow_rounded,
                      background: Colors.black54,
                      foreground: Colors.white,
                    ),
                  ),
                  if (media.duration case final duration?)
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: _Chip(text: mediaDuration(duration)),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture({
    required this.bytes,
    required this.size,
    required this.fallback,
  });

  final Uint8List bytes;
  final Size size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => looksLikeSvg(bytes)
      // A server that can't make a thumbnail of a drawing sends the drawing itself.
      ? SvgView(
          bytes,
          width: size.width,
          height: size.height,
          onError: (_) => fallback,
        )
      : BoxSizedMemoryImage(
          bytes,
          width: size.width,
          height: size.height,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback,
        );
}

/// On desktop, an animated picture holds still on its first frame, marked GIF, and moves
/// only under the mouse: a chat full of GIFs doesn't keep decoding all of them. Where the
/// screen is touched, it moves while it is on screen, as before.
class _PlaysOnHover extends StatefulWidget {
  const _PlaysOnHover({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_PlaysOnHover> createState() => _PlaysOnHoverState();
}

class _PlaysOnHoverState extends State<_PlaysOnHover> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || isTouchPlatform(context)) return widget.child;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        fit: StackFit.expand,
        children: [
          TickerMode(enabled: _hovered, child: widget.child),
          if (!_hovered)
            const Positioned(
              left: 6,
              top: 6,
              child: _Chip(key: Key('media.gif'), text: 'GIF'),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    ),
  );
}

/// An audio or other file: its icon, name and size; a click opens it, the button saves it.
class FileRow extends ConsumerWidget {
  const FileRow({required this.account, required this.media, super.key});

  final String account;
  final MediaInfo media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final files = ref.watch(fileActionsProvider);
    final saved = ref.watch(savedFileProvider(account, media.source)).value;
    final details = [
      if (media.duration case final duration?) mediaDuration(duration),
      if (media.size case final size?) fileSize(size),
    ].join(' · ');
    return InkWell(
      key: Key('media.${media.source.hashCode}'),
      borderRadius: BorderRadius.circular(8),
      onTap: () => showMedia(context, ref, account, media),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconAvatar(
              icon: media.kind == MediaKind.audio
                  ? Icons.play_arrow_rounded
                  : Icons.insert_drive_file_outlined,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    media.filename,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (details.isNotEmpty)
                    Text(details, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            // Saved on this device: show it in the file manager or open the copy.
            if (saved != null) ...[
              IconButton(
                key: const Key('file.showInFolder'),
                tooltip: files.showInFolderLabel,
                icon: const Icon(Icons.folder_open_rounded),
                onPressed: () =>
                    unawaited(showSavedInFolder(context, ref, saved)),
              ),
              IconButton(
                key: const Key('file.open'),
                tooltip: 'Open',
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () =>
                    unawaited(openMedia(context, ref, account, media)),
              ),
            ] else
              IconButton(
                key: const Key('file.save'),
                tooltip: 'Save as…',
                icon: const Icon(Icons.download_rounded),
                onPressed: () =>
                    unawaited(saveMediaAs(context, ref, account, media)),
              ),
          ],
        ),
      ),
    );
  }
}

/// An image over the whole window, zoomable, with Copy, Save as and Open.
class ImageViewer extends ConsumerWidget {
  const ImageViewer({required this.account, required this.media, super.key});

  final String account;
  final MediaInfo media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(mediaContentProvider(account, media.source));
    return Dialog.fullscreen(
      key: const Key('viewer'),
      backgroundColor: Colors.black,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(media.filename, overflow: TextOverflow.ellipsis),
          leading: const CloseButton(),
          actions: [
            IconButton(
              tooltip: 'Copy image',
              icon: const Icon(Icons.copy_rounded),
              onPressed: () =>
                  unawaited(copyMediaImage(context, ref, account, media)),
            ),
            IconButton(
              tooltip: 'Save as…',
              icon: const Icon(Icons.download_rounded),
              onPressed: () =>
                  unawaited(saveMediaAs(context, ref, account, media)),
            ),
            ShowInFolderButton(account: account, media: media),
            IconButton(
              tooltip: 'Open in default app',
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () =>
                  unawaited(openMedia(context, ref, account, media)),
            ),
          ],
        ),
        body: Center(
          child: switch (content) {
            AsyncData(:final value) when looksLikeSvg(value) =>
              InteractiveViewer(
                maxScale: 16,
                // Tight, so the FittedBox below has the whole screen to fit into.
                child: SizedBox.expand(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    // A drawing sized by its viewBox alone comes out small: fit it
                    // to the screen, still drawn as vectors.
                    child: FittedBox(
                      child: SvgView(
                        value,
                        onError: (_) => const SizedBox(
                          width: 280,
                          child: _ViewerMessage(
                            'This drawing can’t be shown here; open it in another app.',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            AsyncData(:final value) => InteractiveViewer(
              maxScale: 8,
              child: _ViewerImage(value),
            ),
            AsyncError() => const _ViewerMessage('Can’t load the image.'),
            _ => const CircularProgressIndicator(),
          },
        ),
      ),
    );
  }
}

/// The viewer's image, decoded at twice the window's size (sharp when zoomed in a little,
/// and a 50-megapixel photo doesn't take 200 MB), and let go as soon as the viewer closes.
class _ViewerImage extends StatefulWidget {
  const _ViewerImage(this.bytes);

  final Uint8List bytes;

  @override
  State<_ViewerImage> createState() => _ViewerImageState();
}

class _ViewerImageState extends State<_ViewerImage> {
  BoxSizedImage? _image;

  @override
  void dispose() {
    unawaited(_image?.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context) * 2;
    final image = BoxSizedImage(
      MemoryImage(widget.bytes),
      width: (window.width * ratio).ceil(),
      height: (window.height * ratio).ceil(),
      cover: false,
    );
    if (image != _image) unawaited(_image?.evict());
    _image = image;
    return Image(
      image: image,
      errorBuilder: (_, _, _) => const _ViewerMessage(
        'This image can’t be shown here; open it in another app.',
      ),
    );
  }
}

class _ViewerMessage extends StatelessWidget {
  const _ViewerMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: Colors.white70));
}

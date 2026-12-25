import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/matrix_link.dart';
import '../../app/matrix_links.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../matrix/api/matrix.dart';
import '../../matrix/rust/mapping.dart';
import '../../rust/api/document.dart' as rust;
import '../../ui/format.dart';
import '../../ui/rich_text_view.dart';
import 'saved_file_actions.dart';

/// How a file is shown in the app instead of in another one.
enum DocumentFormat { text, markdown, html }

/// Files larger than this open in another app: the whole file is fetched to show its
/// start, and a phone shouldn't download 100 MB for that.
const documentDownloadLimit = 20 * 1024 * 1024;

/// How much of a file is shown: the core's `PREVIEW_LIMIT`.
const documentPreviewLimit = 1024 * 1024;

const _markdown = {'md', 'markdown', 'mdown', 'mkd'};
const _html = {'html', 'htm', 'xhtml'};
const _text = {
  'txt', 'text', 'log', 'csv', 'tsv', 'json', 'xml', 'yaml', 'yml', 'toml', //
  'ini', 'cfg', 'conf', 'srt', 'vtt', 'diff', 'patch', 'sql', 'sh', 'py',
  'dart', 'rs', 'go', 'js', 'ts', 'css', 'kt', 'swift', 'java', 'c', 'h',
  'cpp', 'tex', 'rst', 'adoc', 'org', 'nfo',
};

/// How [media] is shown in the app, or `null` when another app opens it: by its name's
/// extension, else by its type.
DocumentFormat? documentFormatOf(MediaInfo media) {
  if (media.kind != MediaKind.file) return null;
  if (media.size case final size? when size > documentDownloadLimit) {
    return null;
  }
  final name = media.filename.toLowerCase();
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1);
  if (_markdown.contains(extension)) return DocumentFormat.markdown;
  if (_html.contains(extension)) return DocumentFormat.html;
  if (_text.contains(extension)) return DocumentFormat.text;
  final type = media.mimeType?.toLowerCase().split(';').first.trim() ?? '';
  return switch (type) {
    'text/markdown' || 'text/x-markdown' => DocumentFormat.markdown,
    'text/html' || 'application/xhtml+xml' => DocumentFormat.html,
    'application/json' || 'application/xml' => DocumentFormat.text,
    _ when type.startsWith('text/') => DocumentFormat.text,
    _ => null,
  };
}

/// A file read for showing.
sealed class DocumentContent {
  const DocumentContent();
}

final class TextDocument extends DocumentContent {
  const TextDocument(this.text, {this.truncated = false});

  final String text;

  /// Only the start is shown.
  final bool truncated;
}

final class RichDocument extends DocumentContent {
  const RichDocument(this.blocks, this.source, {this.truncated = false});

  final List<RichBlock> blocks;

  /// The Markdown or HTML it was made from.
  final String source;
  final bool truncated;
}

/// Not text after all: only another app can show it.
final class BinaryDocument extends DocumentContent {
  const BinaryDocument();
}

/// Reads a file for showing; tests use a fake.
abstract interface class DocumentReader {
  Future<DocumentContent> read(Uint8List data, DocumentFormat format);
}

/// The core's reader: decodes the text and cleans Markdown and HTML as a message's
/// formatting is cleaned (no scripts, no remote images), off the UI thread.
final class RustDocumentReader implements DocumentReader {
  const RustDocumentReader();

  @override
  Future<DocumentContent> read(Uint8List data, DocumentFormat format) async {
    final preview = await rust.previewDocument(
      data: data,
      format: switch (format) {
        DocumentFormat.text => rust.DocumentFormat.text,
        DocumentFormat.markdown => rust.DocumentFormat.markdown,
        DocumentFormat.html => rust.DocumentFormat.html,
      },
    );
    return switch (preview) {
      rust.DocumentPreview_Text(:final text, :final truncated) => TextDocument(
        text,
        truncated: truncated,
      ),
      rust.DocumentPreview_Rich(
        :final blocks,
        :final source,
        :final truncated,
      ) =>
        RichDocument(richOf(blocks), source, truncated: truncated),
      rust.DocumentPreview_Binary() => const BinaryDocument(),
    };
  }
}

final documentReaderProvider = Provider<DocumentReader>(
  (ref) => const RustDocumentReader(),
);

/// Opens a link found in someone else's file (a document, a PDF). Its address may not be
/// what its text says, so it is shown first, and only http(s) and mail links open; a Matrix
/// link closes the viewer and opens in the app.
Future<void> openFileLink(
  BuildContext context,
  WidgetRef ref,
  String url,
) async {
  if (isMatrixLink(url)) {
    Navigator.of(context).pop();
    openMatrixLinkInApp(ref, url);
    return;
  }
  final uri = Uri.tryParse(url);
  if (uri == null || !const {'http', 'https', 'mailto'}.contains(uri.scheme)) {
    return;
  }
  final open = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const Key('document.linkConfirm'),
      title: const Text('Open this link?'),
      content: SelectableText(url),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('document.linkOpen'),
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Open'),
        ),
      ],
    ),
  );
  if (open ?? false) unawaited(ref.read(fileActionsProvider).launch(uri));
}

/// A text, Markdown or HTML file over the window, with its source, Copy, Save as and Open.
class DocumentViewer extends ConsumerStatefulWidget {
  const DocumentViewer({
    required this.account,
    required this.media,
    required this.format,
    required this.onSave,
    required this.onOpenElsewhere,
    super.key,
  });

  final String account;
  final MediaInfo media;
  final DocumentFormat format;
  final VoidCallback onSave;
  final VoidCallback onOpenElsewhere;

  @override
  ConsumerState<DocumentViewer> createState() => _DocumentViewerState();
}

class _DocumentViewerState extends ConsumerState<DocumentViewer> {
  late final Future<DocumentContent> _content = _load();
  var _showSource = false;

  Future<DocumentContent> _load() async {
    final data = await ref.read(
      mediaContentProvider(widget.account, widget.media.source).future,
    );
    return ref.read(documentReaderProvider).read(data, widget.format);
  }

  Future<void> _openLink(String url) => openFileLink(context, ref, url);

  @override
  Widget build(BuildContext context) {
    final saved = ref
        .watch(savedFileProvider(widget.account, widget.media.source))
        .value;
    return Dialog.fullscreen(
      key: const Key('document.viewer'),
      child: FutureBuilder<DocumentContent>(
        future: _content,
        builder: (context, snapshot) {
          final content = snapshot.data;
          final text = switch (content) {
            TextDocument(:final text) => text,
            RichDocument(:final source) => source,
            _ => null,
          };
          return Scaffold(
            appBar: AppBar(
              leading: const CloseButton(),
              title: Text(
                widget.media.filename,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                if (content is RichDocument)
                  IconButton(
                    key: const Key('document.source'),
                    tooltip: _showSource ? 'Show formatted' : 'Show source',
                    isSelected: _showSource,
                    icon: const Icon(Icons.code_rounded),
                    onPressed: () => setState(() => _showSource = !_showSource),
                  ),
                if (text != null)
                  IconButton(
                    key: const Key('document.copy'),
                    tooltip: 'Copy text',
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () {
                      unawaited(Clipboard.setData(ClipboardData(text: text)));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Text copied')),
                      );
                    },
                  ),
                // A phone: Save and Open go in a menu, so the file's name has room.
                if (MediaQuery.sizeOf(context).width < compactChatWidth)
                  PopupMenuButton<VoidCallback>(
                    key: const Key('document.more'),
                    tooltip: 'More',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      if (saved != null)
                        PopupMenuItem(
                          key: const Key('document.showInFolder'),
                          value: () =>
                              unawaited(showSavedInFolder(context, ref, saved)),
                          child: ListTile(
                            leading: const Icon(Icons.folder_open_rounded),
                            title: Text(
                              ref.read(fileActionsProvider).showInFolderLabel,
                            ),
                          ),
                        ),
                      PopupMenuItem(
                        value: widget.onSave,
                        child: const ListTile(
                          leading: Icon(Icons.download_rounded),
                          title: Text('Save as…'),
                        ),
                      ),
                      PopupMenuItem(
                        key: const Key('document.openElsewhere'),
                        value: widget.onOpenElsewhere,
                        child: const ListTile(
                          leading: Icon(Icons.open_in_new_rounded),
                          title: Text('Open in another app'),
                        ),
                      ),
                    ],
                  )
                else ...[
                  IconButton(
                    tooltip: 'Save as…',
                    icon: const Icon(Icons.download_rounded),
                    onPressed: widget.onSave,
                  ),
                  ShowInFolderButton(
                    account: widget.account,
                    media: widget.media,
                  ),
                  IconButton(
                    key: const Key('document.openElsewhere'),
                    tooltip: 'Open in another app',
                    icon: const Icon(Icons.open_in_new_rounded),
                    onPressed: widget.onOpenElsewhere,
                  ),
                ],
              ],
            ),
            body: switch (snapshot) {
              AsyncSnapshot(hasError: true) => _Message(
                'Can’t load the file.',
                onOpenElsewhere: widget.onOpenElsewhere,
              ),
              AsyncSnapshot(:final data?) => _body(data),
              _ => const Center(child: CircularProgressIndicator()),
            },
          );
        },
      ),
    );
  }

  Widget _body(DocumentContent content) {
    final (view, truncated) = switch (content) {
      BinaryDocument() => (null, false),
      TextDocument(:final text, :final truncated) => (
        _TextView(text),
        truncated,
      ),
      RichDocument(:final source, :final truncated) when _showSource => (
        _TextView(source),
        truncated,
      ),
      RichDocument(:final blocks, :final truncated) => (
        _RichView(blocks, onLink: (url) => unawaited(_openLink(url))),
        truncated,
      ),
    };
    if (view == null) {
      return _Message(
        'This file isn’t text; open it in another app.',
        onOpenElsewhere: widget.onOpenElsewhere,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (truncated)
          MaterialBanner(
            key: const Key('document.truncated'),
            content: Text(
              'Only the first ${fileSize(documentPreviewLimit)} is shown.',
            ),
            actions: [
              OutlinedButton(
                onPressed: widget.onOpenElsewhere,
                child: const Text('Open in another app'),
              ),
            ],
          ),
        Expanded(child: SelectionArea(child: view)),
      ],
    );
  }
}

/// Lines per item of the text's list: a long file is laid out as it scrolls.
const _linesPerItem = 60;

/// Blocks per item of a formatted file's list.
const _blocksPerItem = 20;

/// The width text is kept to on a wide window, to stay easy to read.
const _readingWidth = 860.0;

class _TextView extends StatelessWidget {
  _TextView(String text) : _chunks = _chunk(text.split('\n'));

  final List<String> _chunks;

  static List<String> _chunk(List<String> lines) => [
    for (var i = 0; i < lines.length; i += _linesPerItem)
      lines.sublist(i, (i + _linesPerItem).clamp(0, lines.length)).join('\n'),
  ];

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Consolas', 'Roboto Mono'],
      height: 1.4,
    );
    return _Centered(
      child: ListView.builder(
        key: const Key('document.text'),
        padding: const EdgeInsets.all(16),
        itemCount: _chunks.length,
        itemBuilder: (_, index) => Text(_chunks[index], style: style),
      ),
    );
  }
}

class _RichView extends StatelessWidget {
  const _RichView(this.blocks, {required this.onLink});

  final List<RichBlock> blocks;
  final void Function(String url) onLink;

  @override
  Widget build(BuildContext context) {
    final count = (blocks.length / _blocksPerItem).ceil();
    return _Centered(
      child: ListView.builder(
        key: const Key('document.rich'),
        padding: const EdgeInsets.all(16),
        itemCount: count,
        itemBuilder: (_, index) => Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : 4),
          child: RichTextView(
            blocks: blocks.sublist(
              index * _blocksPerItem,
              ((index + 1) * _blocksPerItem).clamp(0, blocks.length),
            ),
            onLink: onLink,
          ),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _readingWidth),
      child: child,
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text, {required this.onOpenElsewhere});

  final String text;
  final VoidCallback onOpenElsewhere;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, key: const Key('document.message')),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onOpenElsewhere,
          child: const Text('Open in another app'),
        ),
      ],
    ),
  );
}

import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../matrix/api/matrix.dart';
import 'document_viewer.dart';
import 'saved_file_actions.dart';

/// PDFs larger than this open in another app: the whole file is fetched before it shows.
const pdfViewLimit = 50 * 1024 * 1024;

/// Whether [media] is a PDF the app shows itself: by its name's extension, else its type.
bool isPdfMedia(MediaInfo media) {
  if (media.kind != MediaKind.file) return false;
  if (media.size case final size? when size > pdfViewLimit) return false;
  if (media.filename.toLowerCase().endsWith('.pdf')) return true;
  return media.mimeType?.toLowerCase().split(';').first.trim() ==
      'application/pdf';
}

/// What the page view needs from the viewer around it.
final class PdfViewHooks {
  const PdfViewHooks({
    required this.onLink,
    required this.askPassword,
    required this.onOpenElsewhere,
  });

  /// A web or mail link in the file was tapped (shown to the user before it opens).
  final void Function(String url) onLink;

  /// The file is protected: the password, or `null` when the user gives up.
  final Future<String?> Function() askPassword;

  /// Hands the file to the system's app (offered when PDFium can't show it).
  final VoidCallback onOpenElsewhere;
}

/// The pages of a PDF, drawn by PDFium (pdfrx). Tests swap it for a stand-in: PDFium is a
/// native library the widget tests don't load.
typedef PdfPagesBuilder = Widget Function(
  Uint8List data,
  String name,
  PdfViewHooks hooks,
);

final pdfPagesViewProvider = Provider<PdfPagesBuilder>(
  (ref) =>
      (data, name, hooks) => PdfPagesView(data: data, name: name, hooks: hooks),
);

/// A PDF over the window, with Save as, Show in folder and Open in another app.
class PdfDocumentViewer extends ConsumerStatefulWidget {
  const PdfDocumentViewer({
    required this.account,
    required this.media,
    required this.onSave,
    required this.onOpenElsewhere,
    super.key,
  });

  final String account;
  final MediaInfo media;
  final VoidCallback onSave;
  final VoidCallback onOpenElsewhere;

  @override
  ConsumerState<PdfDocumentViewer> createState() => _PdfDocumentViewerState();
}

class _PdfDocumentViewerState extends ConsumerState<PdfDocumentViewer> {
  late final Future<Uint8List> _data = ref.read(
    mediaContentProvider(widget.account, widget.media.source).future,
  );

  Future<String?> _askPassword() => showDialog<String>(
    context: context,
    builder: (_) => const TextPromptDialog(
      key: Key('pdf.password'),
      title: 'This PDF is protected',
      label: 'Password',
      fieldKey: Key('pdf.passwordField'),
      submitKey: Key('pdf.passwordOpen'),
      submit: 'Open',
      obscure: true,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final saved = ref
        .watch(savedFileProvider(widget.account, widget.media.source))
        .value;
    final phone = MediaQuery.sizeOf(context).width < compactChatWidth;
    return Dialog.fullscreen(
      key: const Key('pdf.viewer'),
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(widget.media.filename, overflow: TextOverflow.ellipsis),
          actions: [
            // A phone: Save and Open go in a menu, so the file's name has room.
            if (phone)
              PopupMenuButton<VoidCallback>(
                key: const Key('pdf.more'),
                tooltip: 'More',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  if (saved != null)
                    PopupMenuItem(
                      key: const Key('pdf.showInFolder'),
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
                    key: const Key('pdf.openElsewhere'),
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
              ShowInFolderButton(account: widget.account, media: widget.media),
              IconButton(
                key: const Key('pdf.openElsewhere'),
                tooltip: 'Open in another app',
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: widget.onOpenElsewhere,
              ),
            ],
          ],
        ),
        body: FutureBuilder<Uint8List>(
          future: _data,
          builder: (context, snapshot) => switch (snapshot) {
            AsyncSnapshot(hasError: true) => PdfMessage(
              'Can’t load the file.',
              onOpenElsewhere: widget.onOpenElsewhere,
            ),
            AsyncSnapshot(:final data?) => ref.read(pdfPagesViewProvider)(
              data,
              widget.media.filename,
              PdfViewHooks(
                onLink: (url) => unawaited(openFileLink(context, ref, url)),
                askPassword: _askPassword,
                onOpenElsewhere: widget.onOpenElsewhere,
              ),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

/// Asks for one line of text (a password, a page number); the text, or `null` on Cancel.
/// Owns its field's controller, so it lives exactly as long as the dialog does.
class TextPromptDialog extends StatefulWidget {
  const TextPromptDialog({
    required this.title,
    required this.label,
    required this.submit,
    this.initial = '',
    this.obscure = false,
    this.number = false,
    this.fieldKey,
    this.submitKey,
    super.key,
  });

  final String title;
  final String label;
  final String submit;
  final String initial;
  final bool obscure;
  final bool number;
  final Key? fieldKey;
  final Key? submitKey;

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_text.text);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: widget.fieldKey,
      controller: _text,
      autofocus: true,
      obscureText: widget.obscure,
      keyboardType: widget.number ? TextInputType.number : null,
      decoration: InputDecoration(labelText: widget.label),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: widget.submitKey,
        onPressed: _submit,
        child: Text(widget.submit),
      ),
    ],
  );
}

/// A line of text with "Open in another app" under it, for a PDF the app can't show.
class PdfMessage extends StatelessWidget {
  const PdfMessage(this.text, {required this.onOpenElsewhere, super.key});

  final String text;
  final VoidCallback? onOpenElsewhere;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            key: const Key('pdf.message'),
            textAlign: TextAlign.center,
          ),
          if (onOpenElsewhere case final open?) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: open,
              child: const Text('Open in another app'),
            ),
          ],
        ],
      ),
    ),
  );
}

/// The pages: scroll, pinch or Ctrl+wheel to zoom, select and copy text, search, a page
/// counter that also jumps to a page. PDFium runs without JavaScript and nothing is fetched:
/// the file comes from memory and links go through [PdfViewHooks.onLink].
class PdfPagesView extends StatefulWidget {
  const PdfPagesView({
    required this.data,
    required this.name,
    required this.hooks,
    super.key,
  });

  final Uint8List data;
  final String name;
  final PdfViewHooks hooks;

  @override
  State<PdfPagesView> createState() => _PdfPagesViewState();
}

class _PdfPagesViewState extends State<PdfPagesView> {
  final _controller = PdfViewerController();
  late final _searcher = PdfTextSearcher(_controller)..addListener(_changed);
  final _query = TextEditingController();
  var _searching = false;
  var _passwordAsked = false;
  int? _page;
  int _pages = 0;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searcher
      ..removeListener(_changed)
      ..dispose();
    _query.dispose();
    super.dispose();
  }

  Future<String?> _password() async {
    _passwordAsked = true;
    return widget.hooks.askPassword();
  }

  Future<void> _jumpToPage() async {
    if (_pages < 2) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => TextPromptDialog(
        title: 'Go to page',
        label: '1 – $_pages',
        submit: 'Go',
        initial: '${_page ?? 1}',
        number: true,
      ),
    );
    final page = int.tryParse(text?.trim() ?? '');
    if (page != null && page >= 1 && page <= _pages) {
      await _controller.goToPage(pageNumber: page);
    }
  }

  void _closeSearch() {
    _searcher.resetTextSearch();
    _query.clear();
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viewer = PdfViewer.data(
      widget.data,
      sourceName: widget.name,
      controller: _controller,
      passwordProvider: _password,
      params: PdfViewerParams(
        backgroundColor: scheme.surfaceContainerLowest,
        textSelectionParams: const PdfTextSelectionParams(),
        linkHandlerParams: PdfLinkHandlerParams(
          onLinkTap: (link) {
            if (link.url case final url?) {
              widget.hooks.onLink(url.toString());
            } else if (link.dest case final dest?) {
              unawaited(_controller.goToDest(dest));
            }
          },
        ),
        onViewerReady: (document, controller) => setState(() {
          _pages = document.pages.length;
          _page = controller.pageNumber ?? 1;
        }),
        onPageChanged: (page) => setState(() => _page = page),
        loadingBannerBuilder: (context, _, _) =>
            const Center(child: CircularProgressIndicator()),
        errorBannerBuilder: (context, error, _, _) => PdfMessage(
          error is PdfPasswordException || _passwordAsked
              ? 'This PDF is protected and wasn’t opened.'
              : 'This file can’t be shown. It may be damaged or not a PDF.',
          onOpenElsewhere: widget.hooks.onOpenElsewhere,
        ),
      ),
    );
    final matches = _searcher.matches.length;
    final current = _searcher.currentIndex;
    return Column(
      children: [
        if (_searching)
          Material(
            color: scheme.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('pdf.searchField'),
                      controller: _query,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Find in the file',
                        border: InputBorder.none,
                      ),
                      onChanged: (text) => text.trim().isEmpty
                          ? _searcher.resetTextSearch()
                          : _searcher.startTextSearch(
                              text.trim(),
                              caseInsensitive: true,
                            ),
                      onSubmitted: (_) => unawaited(_searcher.goToNextMatch()),
                    ),
                  ),
                  Text(
                    _searcher.isSearching && matches == 0
                        ? '…'
                        : matches == 0
                        ? (_query.text.trim().isEmpty ? '' : 'None')
                        : '${(current ?? 0) + 1} / $matches',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  IconButton(
                    tooltip: 'Previous',
                    icon: const Icon(Icons.keyboard_arrow_up_rounded),
                    onPressed: matches == 0
                        ? null
                        : () => unawaited(_searcher.goToPrevMatch()),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    onPressed: matches == 0
                        ? null
                        : () => unawaited(_searcher.goToNextMatch()),
                  ),
                  IconButton(
                    tooltip: 'Close search',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _closeSearch,
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: viewer),
              if (_pages > 0)
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_searching)
                        FloatingActionButton.small(
                          heroTag: null,
                          tooltip: 'Find in the file',
                          onPressed: () => setState(() => _searching = true),
                          child: const Icon(Icons.search_rounded),
                        ),
                      const SizedBox(width: 8),
                      ActionChip(
                        key: const Key('pdf.page'),
                        tooltip: 'Go to page',
                        label: Text('${_page ?? 1} / $_pages'),
                        onPressed: () => unawaited(_jumpToPage()),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

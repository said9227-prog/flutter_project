import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/utils/bi.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// PDF viewer: pinch zoom, page navigation and per-page bookmarks.
class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, required this.documentId});

  final String documentId;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  PdfControllerPinch? _controller;
  int _page = 1;
  int _pages = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    final doc = ref.read(labRepositoryProvider).documentById(widget.documentId);
    if (doc != null) {
      try {
        _controller = PdfControllerPinch(document: PdfDocument.openAsset(doc.assetPath));
      } catch (e) {
        _error = e.toString();
      }
    }
    Future.microtask(() {
      if (mounted) ref.read(recentDocumentsProvider.notifier).view(widget.documentId);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final doc = repo.documentById(widget.documentId);
    final bookmarks = ref.watch(pdfBookmarksProvider);
    final marks = bookmarks[widget.documentId] ?? const <int>[];
    final isMarked = marks.contains(_page);
    if (doc == null) {
      return PageScaffold(
        title: context.tr('pdf_library'),
        body: EmptyState(message: context.tr('not_found')),
      );
    }

    return PageScaffold(
      title: context.bi(doc.title),
      actions: [
        IconButton(
          key: const Key('pdfBookmarkButton'),
          tooltip: context.tr('bookmark_page'),
          icon: Icon(isMarked ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () =>
              ref.read(pdfBookmarksProvider.notifier).toggle(widget.documentId, _page),
        ),
        IconButton(
          tooltip: context.tr('bookmarks'),
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: marks.isEmpty
              ? null
              : () => showModalBottomSheet<void>(
                    context: context,
                    builder: (ctx) => SafeArea(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final p in marks)
                            ListTile(
                              leading: const Icon(Icons.bookmark),
                              title: Text('${ctx.tr('page')} $p'),
                              onTap: () {
                                Navigator.pop(ctx);
                                _controller?.jumpToPage(p);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
        ),
      ],
      body: _controller == null || _error != null
          ? EmptyState(message: _error ?? context.tr('pdf_error'), icon: Icons.error_outline)
          : Column(
              children: [
                Expanded(
                  child: PdfViewPinch(
                    controller: _controller!,
                    onDocumentLoaded: (d) => setState(() => _pages = d.pagesCount),
                    onPageChanged: (p) => setState(() => _page = p),
                    onDocumentError: (e) => setState(() => _error = e.toString()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: context.tr('previous_page'),
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _page > 1
                            ? () => _controller!.previousPage(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                )
                            : null,
                      ),
                      Text('${context.tr('page')} $_page / ${_pages == 0 ? '…' : _pages}'),
                      IconButton(
                        tooltip: context.tr('next_page'),
                        icon: const Icon(Icons.chevron_right),
                        onPressed: (_pages > 0 && _page < _pages)
                            ? () => _controller!.nextPage(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(context.tr('pinch_to_zoom'), style: const TextStyle(fontSize: 11.5)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

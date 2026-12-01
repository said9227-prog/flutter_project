import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// Offline PDF library: categories, search, recent documents and bookmarks.
class PdfLibraryScreen extends ConsumerStatefulWidget {
  const PdfLibraryScreen({super.key});

  @override
  ConsumerState<PdfLibraryScreen> createState() => _PdfLibraryScreenState();
}

class _PdfLibraryScreenState extends ConsumerState<PdfLibraryScreen> {
  String _query = '';
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final recents = ref.watch(recentDocumentsProvider);
    final bookmarks = ref.watch(pdfBookmarksProvider);
    final cs = Theme.of(context).colorScheme;
    final q = normalizeText(_query);

    final docs = repo.documents.where((d) {
      if (_category != 'all' && d.categoryId != _category) return false;
      if (q.isEmpty) return true;
      return normalizeText('${d.title.ar} ${d.title.en} ${d.description.ar} ${d.description.en}').contains(q);
    }).toList();
    final recentDocs = [
      for (final id in recents)
        if (repo.documentById(id) != null) repo.documentById(id)!,
    ].take(4).toList();

    Widget tile(MedicalDocument d) {
      final marks = bookmarks[d.id] ?? const <int>[];
      return GlassCard(
        key: Key('doc_${d.id}'),
        margin: const EdgeInsets.only(bottom: 10),
        onTap: () => context.push('/pdf/${d.id}'),
        child: Row(
          children: [
            Icon(Icons.picture_as_pdf_outlined, color: cs.primary, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.bi(d.title), style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    context.bi(kDocCategories[d.categoryId]),
                    style: TextStyle(fontSize: 12, color: cs.primary, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(context.bi(d.description), style: const TextStyle(fontSize: 12.5, height: 1.45)),
                ],
              ),
            ),
            if (marks.isNotEmpty) const Icon(Icons.bookmark, size: 20),
          ],
        ),
      );
    }

    return PageScaffold(
      title: context.tr('pdf_library'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const NoticeBanner(
            text: Bi(
              'مستندات ملخصات تعليمية أصلية من العوني لاب. لا يتم توزيع مواد محمية بحقوق النشر دون إذن.',
              'Original AL-AWNI LAB educational summaries. No copyrighted material is distributed without permission.',
            ),
            icon: Icons.copyright,
          ),
          TextField(
            key: const Key('pdfSearchField'),
            onChanged: (v) => setState(() => _query = v),
            decoration: fieldDecoration(
              context,
              hint: context.tr('search_documents_hint'),
              prefix: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(context.tr('all')),
                    selected: _category == 'all',
                    onSelected: (_) => setState(() => _category = 'all'),
                  ),
                ),
                for (final e in kDocCategories.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(context.bi(e.value)),
                      selected: _category == e.key,
                      onSelected: (_) => setState(() => _category = e.key),
                    ),
                  ),
              ],
            ),
          ),
          if (recentDocs.isNotEmpty) ...[
            SectionHeader(title: context.tr('recently_opened')),
            for (final d in recentDocs) tile(d),
          ],
          SectionHeader(title: context.tr('all_documents')),
          if (docs.isEmpty)
            Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(context.tr('no_results'))))
          else
            for (final d in docs) tile(d),
        ],
      ),
    );
  }
}

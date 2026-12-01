import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/labels.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/icon_map.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

const List<String> kSearchKinds = [
  'test',
  'department',
  'tube',
  'specimen',
  'range',
  'calculator',
  'document',
];

/// Global offline search (SQLite FTS5 with typo-tolerant fallback).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String? _kind;
  List<SearchResult> _results = const [];
  List<String> _suggestions = const [];
  bool _searched = false;
  int _token = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () => _run(value));
  }

  Future<void> _run(String value) async {
    final repo = ref.read(labRepositoryProvider);
    final token = ++_token;
    if (value.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _results = const [];
          _suggestions = const [];
          _searched = false;
        });
      }
      return;
    }
    final results = await repo.search(value, kind: _kind);
    if (!mounted || token != _token) return;
    setState(() {
      _results = results;
      _suggestions = repo.suggestions(value);
      _searched = true;
    });
  }

  void _open(SearchResult r) {
    ref.read(searchHistoryProvider.notifier).add(_controller.text);
    switch (r.kind) {
      case 'test':
      case 'range':
        context.push('/test/${r.id}');
      case 'department':
        context.push('/department/${r.id}');
      case 'tube':
        ref.read(selectedTubeProvider.notifier).select(r.id);
        context.go('/tubes');
      case 'specimen':
        context.push('/specimens');
      case 'calculator':
        context.push('/calculator/${r.id}');
      case 'document':
        context.push('/pdf/${r.id}');
    }
  }

  void _useQuery(String q) {
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    _run(q);
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(searchHistoryProvider);
    final cs = Theme.of(context).colorScheme;

    return PageScaffold(
      title: context.tr('search'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('globalSearchField'),
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (v) {
                ref.read(searchHistoryProvider.notifier).add(v);
                _run(v);
              },
              decoration: fieldDecoration(
                context,
                hint: context.tr('search_hint'),
                prefix: const Icon(Icons.search),
                suffix: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _run('');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(context.tr('all')),
                    selected: _kind == null,
                    onSelected: (_) {
                      setState(() => _kind = null);
                      _run(_controller.text);
                    },
                  ),
                ),
                for (final k in kSearchKinds)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(context.bi(searchKindLabel(k))),
                      selected: _kind == k,
                      onSelected: (_) {
                        setState(() => _kind = k);
                        _run(_controller.text);
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (_suggestions.isNotEmpty && _controller.text.isNotEmpty)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final s in _suggestions)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: ActionChip(
                        avatar: const Icon(Icons.lightbulb_outline, size: 16),
                        label: Text(s),
                        onPressed: () => _useQuery(s),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: _controller.text.trim().isEmpty
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      SectionHeader(
                        title: context.tr('recent_searches'),
                        actionLabel: history.isEmpty ? null : context.tr('clear'),
                        onAction: () => ref.read(searchHistoryProvider.notifier).clear(),
                      ),
                      if (history.isEmpty)
                        Text(
                          context.tr('no_recent_searches'),
                          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6)),
                        )
                      else
                        for (final h in history)
                          ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(h),
                            onTap: () => _useQuery(h),
                          ),
                    ],
                  )
                : (_searched && _results.isEmpty)
                    ? EmptyState(message: context.tr('no_results'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _results.length,
                        itemBuilder: (context, i) {
                          final r = _results[i];
                          return GlassCard(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            onTap: () => _open(r),
                            child: Row(
                              children: [
                                Icon(iconForKind(r.kind), color: cs.primary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.bi(r.title),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        context.bi(searchKindLabel(r.kind)),
                                        style: TextStyle(fontSize: 11.5, color: cs.primary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

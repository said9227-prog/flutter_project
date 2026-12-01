import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import 'language_toggle.dart';

/// Settings tab: language, theme, text size, 3D, history, database, about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final repo = ref.watch(labRepositoryProvider);
    final enabled3d = ref.watch(tube3dEnabledProvider);
    final info = repo.info;
    final cs = Theme.of(context).colorScheme;
    final lang = settings.languageCode;

    Widget card(String title, IconData icon, List<Widget> children) {
      return GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: cs.primary),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );
    }

    return PageScaffold(
      title: context.tr('nav_settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          card(context.tr('language'), Icons.language, [const LanguageToggle()]),
          card(context.tr('theme'), Icons.dark_mode_outlined, [
            SegmentedButton<ThemeMode>(
              key: const Key('themeToggle'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeMode.dark, label: Text(context.tr('theme_dark'))),
                ButtonSegment(value: ThemeMode.light, label: Text(context.tr('theme_light'))),
                ButtonSegment(value: ThemeMode.system, label: Text(context.tr('theme_system'))),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => notifier.setThemeMode(s.first),
            ),
          ]),
          card(context.tr('text_size'), Icons.text_fields, [
            Slider(
              key: const Key('textScaleSlider'),
              min: 0.85,
              max: 1.4,
              divisions: 11,
              label: '${(settings.textScale * 100).round()}%',
              value: settings.textScale.clamp(0.85, 1.4).toDouble(),
              onChanged: (v) => notifier.setTextScale(v),
            ),
            Text(
              context.tr('text_size_preview'),
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
            ),
          ]),
          card(context.tr('tube_3d'), Icons.view_in_ar_outlined, [
            SwitchListTile(
              key: const Key('tube3dSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('use_3d_viewer')),
              subtitle: Text(context.tr('use_3d_viewer_hint')),
              value: enabled3d,
              onChanged: (v) => ref.read(tube3dEnabledProvider.notifier).setEnabled(v),
            ),
          ]),
          card(context.tr('search_history'), Icons.history, [
            FilledButton.tonalIcon(
              key: const Key('clearHistoryButton'),
              icon: const Icon(Icons.delete_outline),
              label: Text(context.tr('clear_search_history')),
              onPressed: () async {
                await ref.read(searchHistoryProvider.notifier).clear();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('history_cleared'))),
                  );
                }
              },
            ),
          ]),
          card(context.tr('database_info'), Icons.storage_outlined, [
            InfoRow(label: context.tr('db_engine'), value: Text(info.engine)),
            InfoRow(label: context.tr('db_schema'), value: Text('${info.schemaVersion}')),
            InfoRow(label: context.tr('db_search_mode'), value: Text(info.searchMode)),
            InfoRow(
              label: context.tr('db_records'),
              value: Text(info.counts.entries.map((e) => '${e.key}: ${e.value}').join('\n')),
            ),
            if (info.engine != 'sqlite')
              Text(
                context.tr('db_recovery_mode'),
                style: const TextStyle(color: Colors.amber),
              ),
          ]),
          card(context.tr('sources_and_verification'), Icons.menu_book_outlined, [
            Text(context.tr('sources_hint'), style: const TextStyle(height: 1.5)),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              key: const Key('sourcesButton'),
              icon: const Icon(Icons.list_alt),
              label: Text('${context.tr('view_sources')} (${repo.sources.length})'),
              onPressed: () => context.push('/sources'),
            ),
          ]),
          card(context.tr('medical_disclaimer'), Icons.health_and_safety_outlined, [
            Text(context.bi(kDisclaimer), style: const TextStyle(height: 1.6)),
          ]),
          GlassCard(
            child: Column(
              children: [
                const AppLogo(size: 56),
                const SizedBox(height: 10),
                Text(kAppNameAr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(kAppNameEn, style: TextStyle(letterSpacing: 3, color: cs.primary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('${context.tr('version')} $kAppVersion'),
                Text('${context.tr('content_date')}: ${formatDate(kSeedDate, lang)}'),
                const SizedBox(height: 8),
                Text(context.tr('about_text'), textAlign: TextAlign.center, style: const TextStyle(height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// All scientific sources with their verification status and reviewer notes.
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final cs = Theme.of(context).colorScheme;
    return PageScaffold(
      title: context.tr('sources_and_verification'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          NoticeBanner(
            text: Bi(context.tr('sources_hint'), context.tr('sources_hint')),
            icon: Icons.fact_check_outlined,
          ),
          for (final s in repo.sources)
            GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.organization, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      StatusBadge(s.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${s.sourceName} — ${s.documentTitle}', style: const TextStyle(fontSize: 12.5, height: 1.5)),
                  if (s.publicationDate != null)
                    Text('${context.tr('publication_date')}: ${s.publicationDate}', style: const TextStyle(fontSize: 12)),
                  Text(
                    '${context.tr('access_date')}: ${s.accessDate ?? context.tr('not_accessed')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (s.url != null)
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(s.url!, style: TextStyle(fontSize: 12, color: cs.primary)),
                    ),
                  if (s.reviewerNotes != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${context.tr('reviewer_notes')}: ${s.reviewerNotes}',
                      style: TextStyle(fontSize: 11.5, height: 1.5, color: cs.onSurface.withValues(alpha: 0.65)),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

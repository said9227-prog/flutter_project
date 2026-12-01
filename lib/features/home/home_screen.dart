import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bi.dart';
import '../../core/utils/icon_map.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import '../tests/test_tile.dart';
import '../tools/tool_items.dart';

/// Dashboard: identity, search, quick actions, departments and test lists.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final settings = ref.watch(settingsProvider);
    final favorites = ref.watch(favoritesProvider);
    final recents = ref.watch(recentTestsProvider);
    final cs = Theme.of(context).colorScheme;

    final popular = repo.tests.where((t) => t.popular).take(6).toList();
    final recentTests = [
      for (final id in recents)
        if (repo.testById(id) != null) repo.testById(id)!,
    ].take(5).toList();
    final favoriteTests = [
      for (final id in favorites)
        if (repo.testById(id) != null) repo.testById(id)!,
    ];

    return Scaffold(
      body: MedicalBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  const AppLogo(size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          kAppNameAr,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          kAppNameEn,
                          style: TextStyle(
                            letterSpacing: 3,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('quickLanguageButton'),
                    tooltip: 'العربية / English',
                    icon: const Icon(Icons.translate),
                    onPressed: () => ref
                        .read(settingsProvider.notifier)
                        .setLanguage(settings.isArabic ? 'en' : 'ar'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('welcome_message'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('home_subtitle'),
                      style: const TextStyle(height: 1.6, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                key: const Key('homeSearchBar'),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                onTap: () => context.push('/search'),
                child: Row(
                  children: [
                    Icon(Icons.search, color: cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('search_hint'),
                        style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6)),
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeader(title: context.tr('quick_actions')),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.78,
                children: [for (final item in kToolItems) ToolTile(item: item)],
              ),
              SectionHeader(
                title: context.tr('departments'),
                actionLabel: context.tr('see_all'),
                onAction: () => context.push('/departments'),
              ),
              SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: repo.departments.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final d = repo.departments[i];
                    return _DepartmentCard(
                      department: d,
                      testCount: repo.testsForDepartment(d.id).length,
                    );
                  },
                ),
              ),
              SectionHeader(title: context.tr('popular_tests')),
              for (final t in popular) TestTile(test: t),
              SectionHeader(title: context.tr('recently_viewed')),
              if (recentTests.isEmpty)
                _HintText(context.tr('no_recent'))
              else
                for (final t in recentTests) TestTile(test: t),
              SectionHeader(title: context.tr('favorites')),
              if (favoriteTests.isEmpty)
                _HintText(context.tr('no_favorites'))
              else
                for (final t in favoriteTests) TestTile(test: t),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({required this.department, required this.testCount});

  final Department department;
  final int testCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 150,
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push('/department/${department.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(iconFor(department.icon), color: cs.primary, size: 28),
            const Spacer(),
            Text(
              context.bi(department.name),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              '$testCount ${context.tr('tests_count')}',
              style: TextStyle(
                fontSize: 11.5,
                color: cs.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

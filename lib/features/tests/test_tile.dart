import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/bi.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../domain/entities/entities.dart';
import '../../services/providers.dart';

/// List tile of a laboratory test with a favorite toggle.
class TestTile extends ConsumerWidget {
  const TestTile({super.key, required this.test});

  final LabTest test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final isFavorite = ref.watch(favoritesProvider).contains(test.id);
    final dept = repo.departmentById(test.departmentId);
    final tube = repo.tubeById(test.tubeId);
    final cs = Theme.of(context).colorScheme;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => context.push('/test/${test.id}'),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 54),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              test.abbreviation,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.bi(test.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  dept == null ? '' : context.bi(dept.name),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          if (tube != null) TubeDot(Color(tube.capColor)),
          IconButton(
            tooltip: 'favorite',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.pinkAccent : null,
            ),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(test.id),
          ),
        ],
      ),
    );
  }
}

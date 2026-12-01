import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/bi.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../core/widgets/tube_painter.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';

/// Educational order-of-draw sequence (CLSI-style) built from the tube data.
const Map<int, Bi> kOrderGroups = {
  1: Bi('زجاجات زرع الدم / الأنابيب المعقمة', 'Blood culture / sterile tubes'),
  2: Bi('سيترات الصوديوم', 'Sodium citrate (coagulation)'),
  3: Bi('المصل (منشّط تخثر / جل)', 'Serum (clot activator / gel)'),
  4: Bi('الهيبارين', 'Heparin'),
  5: Bi('EDTA', 'EDTA'),
  6: Bi('مثبّط تحلل السكر', 'Glycolytic inhibitor'),
};

const Map<int, Bi> kOrderReasons = {
  1: Bi('تُسحب أولاً لتجنب التلوث الجرثومي وانتقال المضافات.', 'Drawn first to avoid bacterial contamination and additive carry-over.'),
  2: Bi('قبل أنابيب المضافات الأخرى كي لا تتأثر نتائج التخثر بمنشّطات التخثر أو الهيبارين.', 'Before other additive tubes so coagulation results are not affected by clot activators or heparin.'),
  3: Bi('قبل أنابيب الهيبارين وEDTA لتجنب تلوث المصل بمانعات التخثر.', 'Before heparin and EDTA tubes to avoid contaminating serum with anticoagulants.'),
  4: Bi('قبل EDTA لأن انتقال EDTA يرفع البوتاسيوم ويخفض الكالسيوم.', 'Before EDTA because EDTA carry-over raises potassium and lowers calcium.'),
  5: Bi('بعد الهيبارين وقبل الفلوريد.', 'After heparin and before fluoride.'),
  6: Bi('أخيراً لأن الفلوريد والأوكسالات تؤثران على أنابيب أخرى (بوتاسيوم، إنزيمات).', 'Last because fluoride/oxalate affects other tubes (potassium, enzymes).'),
};

class OrderOfDrawScreen extends ConsumerWidget {
  const OrderOfDrawScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(labRepositoryProvider);
    final cs = Theme.of(context).colorScheme;
    final tubes = repo.orderOfDraw;
    final sources = repo.sourcesFor(const ['clsi', 'who_phleb']);

    return PageScaffold(
      title: context.tr('order_of_draw'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          NoticeBanner(text: Bi(context.tr('order_intro'), context.tr('order_intro'))),
          for (var step = 1; step <= 6; step++) ...[
            GlassCard(
              key: Key('orderStep_$step'),
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        child: Text('$step', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.bi(kOrderGroups[step]),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  BiText(kOrderReasons[step], style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 8),
                  for (final t in tubes.where((t) => t.drawOrder == step))
                    InkWell(
                      onTap: () {
                        ref.read(selectedTubeProvider.notifier).select(t.id);
                        context.go('/tubes');
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TubeIcon2D(
                              cap: Color(t.capColor),
                              height: 64,
                              bottle: t.id == 'culture',
                              slim: t.id == 'esr',
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.bi(t.name),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${context.tr('additive')}: ${context.bi(t.additive)}',
                                    style: const TextStyle(fontSize: 12, height: 1.45),
                                  ),
                                  Text(
                                    '${context.tr('specimen_type')}: ${context.bi(t.specimen)}',
                                    style: const TextStyle(fontSize: 12, height: 1.45),
                                  ),
                                  Text(
                                    '${context.tr('common_tests')}: ${context.bi(t.commonTests)}',
                                    style: const TextStyle(fontSize: 12, height: 1.45),
                                  ),
                                  Text(
                                    '${context.tr('special_precautions')}: ${context.bi(t.precautions)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.45,
                                      color: cs.onSurface.withValues(alpha: 0.75),
                                    ),
                                  ),
                                  Text(
                                    context.tr('view_in_3d'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('section_sources'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                for (final s in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${s.organization} — ${s.documentTitle}', style: const TextStyle(fontSize: 12.5)),
                  ),
                Text(context.tr('manufacturer_note'), style: const TextStyle(fontSize: 12.5, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

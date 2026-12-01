import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/bi.dart';
import '../../core/utils/text_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../core/widgets/tube_painter.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import 'tube_camera.dart';
import 'tube_viewer.dart';

/// Tubes tab: 3D tube library with rack selector, camera controls, compare
/// mode and the full information of the selected tube.
class TubesScreen extends ConsumerStatefulWidget {
  const TubesScreen({super.key});

  @override
  ConsumerState<TubesScreen> createState() => _TubesScreenState();
}

class _TubesScreenState extends ConsumerState<TubesScreen> {
  TubeCamera _camera = TubeCamera();
  TubeCamera _compareCamera = TubeCamera();
  bool _compare = false;
  String _compareId = 'gold';
  String? _lastTubeId;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(labRepositoryProvider);
    final selectedId = ref.watch(selectedTubeProvider);
    final enabled = ref.watch(tube3dEnabledProvider);
    final tube = repo.tubeById(selectedId) ?? repo.tubes.first;
    if (_lastTubeId != tube.id) {
      // New model => new camera (the controller is bound to one viewer).
      _lastTubeId = tube.id;
      _camera = TubeCamera();
    }
    final compareTube = repo.tubeById(_compareId) ?? repo.tubes.last;
    final cs = Theme.of(context).colorScheme;
    final tests = [
      for (final id in tube.testIds)
        if (repo.testById(id) != null) repo.testById(id)!,
    ];
    final sources = repo.sourcesFor(tube.sourceIds);

    return PageScaffold(
      title: context.tr('tube_library'),
      actions: [
        IconButton(
          key: const Key('orderOfDrawButton'),
          tooltip: context.tr('order_of_draw'),
          icon: const Icon(Icons.format_list_numbered),
          onPressed: () => context.push('/order-of-draw'),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          if (_compare)
            Row(
              children: [
                Expanded(
                  child: TubeViewer(tube: tube, camera: _camera, height: 300),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TubeViewer(tube: compareTube, camera: _compareCamera, height: 300),
                ),
              ],
            )
          else
            TubeViewer(tube: tube, camera: _camera),
          const SizedBox(height: 8),
          if (enabled) _controls(context) else _fallbackSwitch(context),
          if (_compare)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Text('${context.tr('compare_with')}: '),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _compareId,
                      items: [
                        for (final t in repo.tubes)
                          DropdownMenuItem(value: t.id, child: Text(context.bi(t.name))),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _compareId = v;
                          _compareCamera = TubeCamera();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          SectionHeader(title: context.tr('tube_rack')),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: repo.tubes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final t = repo.tubes[i];
                final selected = t.id == tube.id;
                return SizedBox(
                  width: 84,
                  child: GlassCard(
                    key: Key('tube_${t.id}'),
                    accent: selected ? cs.primary : null,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    onTap: () => ref.read(selectedTubeProvider.notifier).select(t.id),
                    child: Column(
                      children: [
                        TubeIcon2D(
                          cap: Color(t.capColor),
                          height: 54,
                          bottle: t.id == 'culture',
                          slim: t.id == 'esr',
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Text(
                            context.bi(t.name),
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.2,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            key: const Key('tubeInfoHeader'),
            child: Row(
              children: [
                TubeDot(Color(tube.capColor), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.bi(tube.name),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                      ),
                      Text(
                        context.isAr ? tube.name.en : tube.name.ar,
                        style: TextStyle(color: cs.onSurface.withValues(alpha: 0.65)),
                      ),
                    ],
                  ),
                ),
                StatusBadge(tube.status),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ExpandableSection(
            title: context.tr('tube_overview'),
            icon: Icons.info_outline,
            initiallyExpanded: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(label: context.tr('cap_color'), value: BiText(tube.capColorName)),
                InfoRow(label: context.tr('additive'), value: BiText(tube.additive)),
                InfoRow(label: context.tr('specimen_type'), value: BiText(tube.specimen)),
                InfoRow(
                  label: context.tr('draw_position'),
                  value: Text(
                    tube.drawOrder > 0
                        ? '${tube.drawOrder} / 6'
                        : context.tr('draw_position_none'),
                  ),
                ),
                if (tube.orderNote != null) BiText(tube.orderNote),
              ],
            ),
          ),
          ExpandableSection(
            title: context.tr('common_tests'),
            icon: Icons.biotech_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BiText(tube.commonTests),
                if (tests.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final t in tests)
                        ActionChip(
                          label: Text(t.abbreviation),
                          onPressed: () => context.push('/test/${t.id}'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          ExpandableSection(
            title: context.tr('lab_applications'),
            icon: Icons.science_outlined,
            child: BiText(tube.applications),
          ),
          ExpandableSection(
            title: context.tr('mixing_instructions'),
            icon: Icons.sync,
            child: BiText(tube.mixing),
          ),
          ExpandableSection(
            title: context.tr('special_precautions'),
            icon: Icons.warning_amber_rounded,
            child: BiText(tube.precautions),
          ),
          ExpandableSection(
            title: context.tr('manufacturer_variations'),
            icon: Icons.factory_outlined,
            child: BiText(tube.variations),
          ),
          ExpandableSection(
            title: context.tr('section_sources'),
            icon: Icons.menu_book_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  label: context.tr('last_reviewed'),
                  value: Text(formatDate(
                    tube.lastReviewed,
                    Localizations.localeOf(context).languageCode,
                  )),
                ),
                for (final s in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${s.organization} — ${s.documentTitle}'),
                  ),
                const Text(kNotVerifiedFootnote),
              ],
            ),
          ),
          const NoticeBanner(),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context) {
    Widget btn(IconData icon, String tooltip, VoidCallback onTap, {Key? key}) {
      return IconButton.filledTonal(
        key: key,
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: () {
          onTap();
          setState(() {});
        },
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        btn(Icons.zoom_in, context.tr('zoom_in'), () {
          _camera.zoomIn();
          if (_compare) _compareCamera.zoomIn();
        }, key: const Key('zoomInButton')),
        btn(Icons.zoom_out, context.tr('zoom_out'), () {
          _camera.zoomOut();
          if (_compare) _compareCamera.zoomOut();
        }, key: const Key('zoomOutButton')),
        btn(Icons.restart_alt, context.tr('reset_camera'), () {
          _camera.reset();
          if (_compare) _compareCamera.reset();
        }, key: const Key('resetCameraButton')),
        btn(
          _camera.rotating ? Icons.pause_circle_outline : Icons.threed_rotation,
          context.tr('auto_rotate'),
          () {
            final r = _camera.toggleRotation();
            if (_compare && _compareCamera.rotating != r) _compareCamera.toggleRotation();
          },
          key: const Key('autoRotateButton'),
        ),
        PopupMenuButton<TubeViewPreset>(
          key: const Key('viewAngleMenu'),
          tooltip: context.tr('view_angle'),
          icon: const Icon(Icons.threesixty),
          onSelected: (p) {
            _camera.setPreset(p);
            if (_compare) _compareCamera.setPreset(p);
          },
          itemBuilder: (context) => [
            for (final p in kTubeViewPresets)
              PopupMenuItem(value: p, child: Text(context.tr(p.id))),
          ],
        ),
        FilterChip(
          key: const Key('compareChip'),
          label: Text(context.tr('compare')),
          selected: _compare,
          onSelected: (v) => setState(() {
            _compare = v;
            _compareCamera = TubeCamera();
          }),
        ),
        TextButton.icon(
          key: const Key('use2dButton'),
          icon: const Icon(Icons.view_in_ar_outlined),
          label: Text(context.tr('use_2d')),
          onPressed: () => ref.read(tube3dEnabledProvider.notifier).setEnabled(false),
        ),
      ],
    );
  }

  Widget _fallbackSwitch(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FilledButton.tonalIcon(
          key: const Key('try3dButton'),
          icon: const Icon(Icons.view_in_ar),
          label: Text(context.tr('try_3d')),
          onPressed: () => ref.read(tube3dEnabledProvider.notifier).setEnabled(true),
        ),
      ],
    );
  }
}

/// Footnote shown below the tube sources.
const String kNotVerifiedFootnote =
    'Procedurally generated GLB reference models; tube geometry and colours vary by manufacturer. / نماذج مرجعية ثلاثية الأبعاد مولّدة برمجياً؛ تختلف الأبعاد والألوان بين الشركات.';

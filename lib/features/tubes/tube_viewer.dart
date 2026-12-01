import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/tube_painter.dart';
import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import 'tube_camera.dart';

/// Interactive viewer of a tube: real GLB model in 3D (rotate / pinch-zoom)
/// with an automatic, functional 2D fallback.
class TubeViewer extends ConsumerWidget {
  const TubeViewer({
    super.key,
    required this.tube,
    required this.camera,
    this.height = 340,
  });

  final CollectionTube tube;
  final TubeCamera camera;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(tube3dEnabledProvider);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.0,
              colors: [Color(0xFF1B4170), Color(0xFF081426)],
            ),
          ),
          child: enabled
              ? Flutter3DViewer(
                  key: ValueKey('viewer_${tube.id}'),
                  src: tube.modelAsset,
                  controller: camera.controller,
                  progressBarColor: AppColors.cyan,
                  onError: (error) {
                    // 3D initialisation / loading failed: switch to the 2D
                    // fallback; the rest of the application is unaffected.
                    ref.read(tube3dEnabledProvider.notifier).setEnabled(false);
                  },
                )
              : TubeFallback2D(tube: tube),
        ),
      ),
    );
  }
}

/// Functional 2D fallback: zoomable / pannable flat rendering of the tube.
class TubeFallback2D extends StatelessWidget {
  const TubeFallback2D({super.key, required this.tube});

  final CollectionTube tube;

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: const Key('tubeFallback2d'),
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            minScale: 0.7,
            maxScale: 4,
            child: Center(
              child: TubeIcon2D(
                cap: Color(tube.capColor),
                height: 240,
                bottle: tube.id == 'culture',
                slim: tube.id == 'esr',
              ),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 10,
          child: Text(
            context.tr('fallback_2d_note'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}

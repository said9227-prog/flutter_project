import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/providers.dart';

/// Arabic / English segmented switch (persisted in the settings).
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(settingsProvider).languageCode;
    return SegmentedButton<String>(
      key: const Key('languageToggle'),
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: 'ar', label: Text('العربية')),
        ButtonSegment(value: 'en', label: Text('English')),
      ],
      selected: {code},
      onSelectionChanged: (s) =>
          ref.read(settingsProvider.notifier).setLanguage(s.first),
    );
  }
}

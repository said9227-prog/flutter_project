import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';
import '../../services/providers.dart';
import '../settings/language_toggle.dart';

/// First screen: shows the identity, a language switch and the greeting button.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _greeted = false;

  Future<void> _continue() async {
    await ref.read(settingsProvider.notifier).markWelcomeSeen();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: MedicalBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: LanguageToggle(),
                    ),
                    const SizedBox(height: 24),
                    const AppLogo(size: 104),
                    const SizedBox(height: 22),
                    Text(
                      kAppNameAr,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kAppNameEn,
                      style: TextStyle(
                        letterSpacing: 5,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('tagline'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(height: 1.6),
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      key: const Key('welcomeButton'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 16),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => setState(() => _greeted = true),
                      child: Text(context.tr('welcome_button')),
                    ),
                    const SizedBox(height: 22),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _greeted
                          ? Column(
                              key: const ValueKey('greeted'),
                              children: [
                                Text(
                                  context.tr('welcome_message'),
                                  key: const Key('welcomeMessage'),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.tonal(
                                  key: const Key('continueButton'),
                                  onPressed: _continue,
                                  child: Text(context.tr('continue')),
                                ),
                              ],
                            )
                          : const SizedBox(key: ValueKey('empty'), height: 4),
                    ),
                    const SizedBox(height: 28),
                    const NoticeBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

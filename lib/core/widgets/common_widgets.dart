import 'package:flutter/material.dart';

import '../../domain/entities/entities.dart';
import '../../localization/app_strings.dart';
import '../constants/app_constants.dart';
import '../constants/labels.dart';
import '../theme/app_theme.dart';
import '../utils/bi.dart';
import 'layout_widgets.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Bilingual text that shows "Not verified" (muted, italic) when missing.
class BiText extends StatelessWidget {
  const BiText(this.value, {super.key, this.style});

  final Bi? value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final missing = value == null || value!.isEmpty;
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    return Text(
      context.bi(value),
      style: base?.copyWith(
        height: 1.6,
        color: missing ? muted : base?.color,
        fontStyle: missing ? FontStyle.italic : FontStyle.normal,
      ),
    );
  }
}

/// Expandable information section used by detail pages.
class ExpandableSection extends StatelessWidget {
  const ExpandableSection({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.initiallyExpanded = false,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: icon == null ? null : Icon(icon, color: cs.primary),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedAlignment: AlignmentDirectional.centerStart,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [child],
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (status) {
      case VerificationStatus.verified:
        c = AppColors.ok;
      case VerificationStatus.needsReview:
        c = AppColors.amber;
      case VerificationStatus.unverified:
        c = const Color(0xFF94A3B8);
      case VerificationStatus.outdated:
        c = AppColors.danger;
    }
    return _Pill(text: context.bi(statusLabel(status)), color: c);
  }
}

class KindBadge extends StatelessWidget {
  const KindBadge(this.kind, {super.key});

  final RangeKind kind;

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (kind) {
      case RangeKind.reference:
        c = Theme.of(context).colorScheme.primary;
      case RangeKind.decisionLimit:
        c = AppColors.amber;
      case RangeKind.diagnosticThreshold:
        c = const Color(0xFFA78BFA);
      case RangeKind.critical:
        c = AppColors.danger;
    }
    return _Pill(text: context.bi(rangeKindLabel(kind)), color: c);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class TubeDot extends StatelessWidget {
  const TubeDot(this.color, {super.key, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.2),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.icon = Icons.search_off});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Medical disclaimer / warning banner.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, this.text = kDisclaimer, this.icon = Icons.info_outline});

  final Bi text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accent: AppColors.amber,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.amber, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.bi(text),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label / value row.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 3),
          value,
        ],
      ),
    );
  }
}

/// Plain string value, or the "not verified" marker when null/empty.
class PlainText extends StatelessWidget {
  const PlainText(this.value, {super.key});

  final String? value;

  @override
  Widget build(BuildContext context) {
    final missing = value == null || value!.isEmpty;
    return Text(
      missing ? kNotVerified : value!,
      style: TextStyle(
        height: 1.55,
        fontStyle: missing ? FontStyle.italic : FontStyle.normal,
        color: missing
            ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)
            : null,
      ),
    );
  }
}

InputDecoration fieldDecoration(
  BuildContext context, {
  String? label,
  String? hint,
  Widget? prefix,
  Widget? suffix,
  String? error,
  String? suffixText,
}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final cs = Theme.of(context).colorScheme;
  OutlineInputBorder border(double w, double a) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.primary.withValues(alpha: a), width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    suffixIcon: suffix,
    suffixText: suffixText,
    errorText: error,
    filled: true,
    fillColor: dark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
    border: border(1, 0.25),
    enabledBorder: border(1, 0.25),
    focusedBorder: border(1.8, 0.9),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

/// Helper used by pages that need a localized title string.
String screenTitle(BuildContext context, String key) => context.tr(key);

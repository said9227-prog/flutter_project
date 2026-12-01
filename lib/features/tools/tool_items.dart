import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/layout_widgets.dart';
import '../../localization/app_strings.dart';

/// A tool/shortcut shown on the home dashboard and the Tools tab.
class ToolItem {
  const ToolItem(this.icon, this.labelKey, this.route, {this.isTab = false});

  final IconData icon;
  final String labelKey;
  final String route;

  /// Tab routes use `go`, other routes use `push`.
  final bool isTab;

  void open(BuildContext context) {
    if (isTab) {
      context.go(route);
    } else {
      context.push(route);
    }
  }
}

const List<ToolItem> kToolItems = [
  ToolItem(Icons.bloodtype_outlined, 'tube_library', '/tubes', isTab: true),
  ToolItem(Icons.straighten, 'reference_ranges', '/ranges'),
  ToolItem(Icons.calculate_outlined, 'calculators', '/calculators'),
  ToolItem(Icons.fact_check_outlined, 'interpretation', '/interpret'),
  ToolItem(Icons.vaccines_outlined, 'phlebotomy_guide', '/phlebotomy'),
  ToolItem(Icons.inventory_2_outlined, 'specimen_guide', '/specimens'),
  ToolItem(Icons.picture_as_pdf_outlined, 'pdf_library', '/pdfs'),
  ToolItem(Icons.format_list_numbered, 'order_of_draw', '/order-of-draw'),
];

/// Compact square action tile.
class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.item});

  final ToolItem item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      onTap: () => item.open(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: cs.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            context.tr(item.labelKey),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.25),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Maps the icon keys stored in the database to Material icons.
IconData iconFor(String key) {
  switch (key) {
    case 'bloodtype':
      return Icons.bloodtype;
    case 'science':
      return Icons.science;
    case 'shield':
      return Icons.shield_outlined;
    case 'vaccines':
      return Icons.vaccines;
    case 'biotech':
      return Icons.biotech;
    case 'bug':
      return Icons.bug_report_outlined;
    case 'water':
      return Icons.water_drop_outlined;
    case 'zoom':
      return Icons.zoom_in;
    case 'healing':
      return Icons.healing;
    case 'monitor':
      return Icons.monitor_heart_outlined;
    case 'hub':
      return Icons.hub_outlined;
    case 'track':
      return Icons.track_changes;
    case 'tree':
      return Icons.account_tree_outlined;
    case 'donate':
      return Icons.volunteer_activism_outlined;
    case 'star':
      return Icons.auto_awesome;
    case 'fingerprint':
      return Icons.fingerprint;
    case 'hands':
      return Icons.clean_hands_outlined;
    case 'build':
      return Icons.handyman_outlined;
    case 'needle':
      return Icons.vaccines_outlined;
    case 'sort':
      return Icons.format_list_numbered;
    case 'mix':
      return Icons.sync;
    case 'label':
      return Icons.label_outline;
    case 'truck':
      return Icons.local_shipping_outlined;
    case 'warning':
      return Icons.warning_amber_rounded;
    case 'block':
      return Icons.block;
    case 'safety':
      return Icons.health_and_safety_outlined;
    case 'drop':
      return Icons.opacity;
    case 'lungs':
      return Icons.air;
    case 'brain':
      return Icons.psychology_outlined;
    case 'swab':
      return Icons.cleaning_services_outlined;
    case 'tissue':
      return Icons.grain;
    case 'fluid':
      return Icons.waves;
    case 'stool':
      return Icons.inventory_2_outlined;
    case 'special':
      return Icons.auto_awesome_outlined;
    default:
      return Icons.science_outlined;
  }
}

/// Icon used for each search result kind.
IconData iconForKind(String kind) {
  switch (kind) {
    case 'test':
      return Icons.biotech_outlined;
    case 'department':
      return Icons.apartment_outlined;
    case 'tube':
      return Icons.bloodtype_outlined;
    case 'specimen':
      return Icons.inventory_2_outlined;
    case 'range':
      return Icons.straighten;
    case 'calculator':
      return Icons.calculate_outlined;
    case 'document':
      return Icons.picture_as_pdf_outlined;
    default:
      return Icons.search;
  }
}

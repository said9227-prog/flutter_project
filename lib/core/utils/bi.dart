import 'package:flutter/widgets.dart';

/// Shown whenever reliable information is not available.
const String kNotVerified = 'غير موثق / Not verified';

/// A bilingual (Arabic / English) piece of text.
class Bi {
  const Bi(this.ar, this.en);

  final String ar;
  final String en;

  String of(bool isArabic) => isArabic ? ar : en;

  bool get isEmpty => ar.isEmpty && en.isEmpty;

  Map<String, dynamic> toJson() => {'ar': ar, 'en': en};

  factory Bi.fromJson(Map<String, dynamic> json) =>
      Bi((json['ar'] ?? '') as String, (json['en'] ?? '') as String);

  static Bi? tryFrom(Object? value) {
    if (value is Map) {
      return Bi.fromJson(Map<String, dynamic>.from(value));
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Bi && other.ar == ar && other.en == en;

  @override
  int get hashCode => Object.hash(ar, en);
}

extension BiContext on BuildContext {
  /// True when the active locale is Arabic (RTL).
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';

  /// Resolves a [Bi] for the active locale, or the "not verified" marker.
  String bi(Bi? value) =>
      value == null || value.isEmpty ? kNotVerified : value.of(isAr);
}

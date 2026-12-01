import 'dart:math';

import 'package:intl/intl.dart';

/// Converts Arabic-Indic and Persian digits (and separators) to Latin ones.
String toLatinDigits(String input) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  var out = input;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(arabicIndic[i], '$i').replaceAll(persian[i], '$i');
  }
  return out.replaceAll('٫', '.').replaceAll('،', ',');
}

/// Normalises Arabic and English text for offline search.
///
/// - lower-cases Latin text
/// - removes Arabic diacritics and tatweel
/// - unifies alef / ya / ta-marbuta / hamza variants
/// - converts Arabic digits to Latin digits
/// - strips punctuation
String normalizeText(String input) {
  var s = toLatinDigits(input).toLowerCase();
  s = s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '');
  s = s.replaceAll(RegExp('[\u0622\u0623\u0625\u0671]'), '\u0627');
  s = s.replaceAll('\u0649', '\u064A').replaceAll('\u0629', '\u0647');
  s = s.replaceAll('\u0624', '\u0648').replaceAll('\u0626', '\u064A');
  s = s.replaceAll(RegExp(r'[^\p{L}\p{N}\s%/+.\-]', unicode: true), ' ');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Levenshtein edit distance.
int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      cur[j] = min(min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Parses a user supplied number (accepts Arabic digits and comma decimals).
/// Returns null when the text is empty or not a valid finite number.
double? parseNumber(String? text) {
  if (text == null) return null;
  final t = toLatinDigits(text).trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return v;
}

/// Locale-independent (Latin digits) number formatting with grouping.
String formatNumber(double value, {int maxDecimals = 2}) {
  final decimals = maxDecimals <= 0 ? '' : '.${'#' * maxDecimals}';
  return NumberFormat('#,##0$decimals', 'en').format(value);
}

/// Formats an ISO date (yyyy-MM-dd) for the given language code.
String formatDate(String iso, String languageCode) {
  try {
    return DateFormat.yMMMd(languageCode).format(DateTime.parse(iso));
  } catch (_) {
    return iso;
  }
}

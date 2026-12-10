import 'package:flutter/material.dart';

import '../../l10n.dart';

String _fmt(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();

/// Translation keys (l10n.dart) for the fixed stash values: the colors,
/// weights and units offered on the Add Yarn page. Items keep storing the
/// English value; it is only translated when shown.
const _stashValueKeys = {
  'Dusty Pink': 'col_pink',
  'Pink': 'yc_pink',
  'Cream': 'col_cream',
  'Sage Green': 'col_sage',
  'Lavender': 'yc_lavender',
  'Sky Blue': 'col_blue',
  'Butter Yellow': 'yc_butter',
  'Terracotta': 'yc_terracotta',
  'Charcoal': 'yc_charcoal',
  'Lace (0)': 'w0',
  'Super fine (1)': 'w1',
  'Fine (2)': 'w2',
  'Light (3)': 'w3',
  'Medium (4)': 'w4',
  'Bulky (5)': 'w5',
  'Super bulky (6)': 'w6',
  'Jumbo (7)': 'w7',
  'g': 'g',
  'oz': 'unit_oz',
  'skeins': 'unit_skeins',
};

/// A stash color / weight / unit in the app language.
/// Anything else (like a name the user typed) is shown as it is.
String trStash(BuildContext context, String value) {
  final key = _stashValueKeys[value];
  return key == null ? value : context.tr(key);
}

class YarnItem {
  const YarnItem({
    required this.id,
    required this.name,
    required this.colorName,
    required this.color,
    required this.weight,
    required this.quantity,
    required this.unit,
    required this.addedAt,
  });

  final String id;
  final String name;
  final String colorName;
  final Color color;
  final String weight; // e.g. "Medium (4)"
  final double quantity;
  final String unit; // g, oz, skeins
  /// Newest first in the list; Undo puts an item back at its old place.
  final DateTime addedAt;

  /// The number in the weight name: "Medium (4)" -> 4.
  int? get weightNumber =>
      int.tryParse(RegExp(r'\((\d+)\)').firstMatch(weight)?.group(1) ?? '');

  String get quantityLabel => '${_fmt(quantity)} $unit';

  /// "320 g" in the app language.
  String quantityText(BuildContext context) =>
      '${_fmt(quantity)} ${trStash(context, unit)}';
}

class ToolItem {
  const ToolItem({
    required this.id,
    required this.name,
    required this.addedAt,
    this.detail = '',
    this.quantity = 1,
  });

  final String id;
  final String name;
  final String detail;
  final int quantity;
  final DateTime addedAt; // newest first, like yarns
}

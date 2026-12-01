import 'package:flutter/material.dart';

/// A text in two languages.
class LText {
  final String en;
  final String ar;
  const LText(this.en, this.ar);
  String get(bool isArabic) => isArabic ? ar : en;
}

/// (Named CrochetPattern because Dart already has a class called Pattern.)
class CrochetPattern {
  final String id;
  final LText name;
  final LText description;
  final int level; // 0 beginner, 1 intermediate, 2 advanced
  final int hoursMin;
  final int hoursMax;
  final String category; // bags, toys, wearables, home
  final int yarnWeight; // 3, 4 or 5
  final int rows;
  final String hook;
  final Color color; // fallback color if a photo is missing
  final List<String> images; // asset paths, first = card photo
  final LText colors;
  final LText other;
  final List<String> techniques; // stitch abbreviations

  const CrochetPattern({
    required this.id,
    required this.name,
    required this.description,
    required this.level,
    required this.hoursMin,
    required this.hoursMax,
    required this.category,
    required this.yarnWeight,
    required this.rows,
    required this.hook,
    required this.color,
    required this.images,
    required this.colors,
    required this.other,
    required this.techniques,
  });

  IconData get icon {
    switch (category) {
      case 'bags':
        return Icons.shopping_bag_outlined;
      case 'toys':
        return Icons.toys_outlined;
      case 'wearables':
        return Icons.checkroom_outlined;
      default:
        return Icons.home_outlined;
    }
  }

  /// 0: < 2h, 1: 2-4h, 2: 4-8h, 3: 8h+
  int get timeBucket {
    if (hoursMin < 2) return 0;
    if (hoursMin < 4) return 1;
    if (hoursMin < 8) return 2;
    return 3;
  }
}

/// A project the user started from a pattern.
class Project {
  final String id;
  final String patternId;
  final DateTime startedAt;
  int currentRow;
  final int totalRows;
  int seconds;
  bool completed;
  int stepIndex;
  String note;

  Project({
    required this.id,
    required this.patternId,
    required this.startedAt,
    required this.totalRows,
    this.currentRow = 0,
    this.seconds = 0,
    this.completed = false,
    this.stepIndex = 0,
    this.note = '',
  });

  double get progress => totalRows == 0 ? 0 : currentRow / totalRows;

  Map<String, dynamic> toJson() => {
    'id': id,
    'patternId': patternId,
    'startedAt': startedAt.toIso8601String(),
    'currentRow': currentRow,
    'totalRows': totalRows,
    'seconds': seconds,
    'completed': completed,
    'stepIndex': stepIndex,
    'note': note,
  };

  factory Project.fromJson(Map<String, dynamic> j) => Project(
    id: j['id'] as String,
    patternId: j['patternId'] as String,
    startedAt: DateTime.parse(j['startedAt'] as String),
    currentRow: j['currentRow'] as int,
    totalRows: j['totalRows'] as int,
    seconds: j['seconds'] as int,
    completed: j['completed'] as bool,
    stepIndex: (j['stepIndex'] as int?) ?? 0,
    note: (j['note'] as String?) ?? '',
  );
}

/// A yarn in the stash.
class Yarn {
  final String id;
  final String name;
  final String colorKey; // key of yarnColors
  final int weight; // 3, 4 or 5
  final int grams;

  const Yarn({
    required this.id,
    required this.name,
    required this.colorKey,
    required this.weight,
    required this.grams,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorKey': colorKey,
    'weight': weight,
    'grams': grams,
  };

  factory Yarn.fromJson(Map<String, dynamic> j) => Yarn(
    id: j['id'] as String,
    name: j['name'] as String,
    colorKey: j['colorKey'] as String,
    weight: j['weight'] as int,
    grams: j['grams'] as int,
  );
}

const Map<String, Color> yarnColors = {
  'pink': Color(0xFFC27BA0),
  'cream': Color(0xFFF3E3D0),
  'sage': Color(0xFF9CB59A),
  'blue': Color(0xFF8FB4D9),
  'yellow': Color(0xFFF2D36B),
  'purple': Color(0xFFB68DB5),
  'white': Color(0xFFFFFFFF),
  'black': Color(0xFF2B2B2B),
};

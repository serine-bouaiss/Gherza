import 'package:flutter/material.dart';

import 'stash_models.dart';

/// In-memory stash. Swap the internals for sqflite / Hive / Firestore later;
/// the pages only use these methods and listen for changes.
class StashStore extends ChangeNotifier {
  StashStore._();
  static final StashStore instance = StashStore._();

  // Sample data copied from the Figma mock-ups. Delete when real data exists.
  final List<YarnItem> _yarns = [
    const YarnItem(
        id: 'y1', name: 'Milk Cotton', colorName: 'Pink',
        color: Color(0xFFE8A7C0), weight: 'Medium (4)', quantity: 320, unit: 'g'),
    const YarnItem(
        id: 'y2', name: 'Acrylic Yarn', colorName: 'Cream',
        color: Color(0xFFF5ECDD), weight: 'Medium (4)', quantity: 240, unit: 'g'),
    const YarnItem(
        id: 'y3', name: 'Cotton Yarn', colorName: 'Sage Green',
        color: Color(0xFFA3B59A), weight: 'Light (3)', quantity: 180, unit: 'g'),
  ];

  final List<ToolItem> _tools = [
    const ToolItem(id: 't1', name: 'Hook 4.0 mm', detail: 'Ergonomic grip'),
    const ToolItem(id: 't2', name: 'Hook 5.0 mm', detail: 'Aluminium'),
    const ToolItem(id: 't3', name: 'Stitch markers', detail: 'Pack of 12', quantity: 12),
    const ToolItem(id: 't4', name: 'Yarn needle', detail: 'Large eye', quantity: 2),
  ];

  List<YarnItem> get yarns => List.unmodifiable(_yarns);
  List<ToolItem> get tools => List.unmodifiable(_tools);

  void addYarn(YarnItem item) {
    _yarns.insert(0, item);
    notifyListeners();
  }

  void insertYarn(int index, YarnItem item) {
    _yarns.insert(index.clamp(0, _yarns.length), item);
    notifyListeners();
  }

  void removeYarn(String id) {
    _yarns.removeWhere((y) => y.id == id);
    notifyListeners();
  }

  void addTool(ToolItem item) {
    _tools.insert(0, item);
    notifyListeners();
  }

  void insertTool(int index, ToolItem item) {
    _tools.insert(index.clamp(0, _tools.length), item);
    notifyListeners();
  }

  void removeTool(String id) {
    _tools.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}

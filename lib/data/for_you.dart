import '../models.dart';
import 'sample_data.dart';

/// "For you" order (Home and Explore): patterns from the categories the user
/// pinned come first, then the ones closest to their skill level.
List<CrochetPattern> forYouPatterns({
  required Set<String> pins,
  required int level,
}) {
  final cats = pins
      .map((id) => patternById(id)?.category)
      .whereType<String>()
      .toSet();
  final list = [...samplePatterns];
  list.sort((a, b) {
    final sa = cats.contains(a.category) ? 0 : 1;
    final sb = cats.contains(b.category) ? 0 : 1;
    if (sa != sb) return sa.compareTo(sb);
    return (a.level - level).abs().compareTo((b.level - level).abs());
  });
  return list;
}

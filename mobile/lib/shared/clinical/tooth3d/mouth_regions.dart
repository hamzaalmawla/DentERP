import '../../models/enums.dart';

/// Which parts of `assets/models/mouth.glb` belong to each area of form F1. A node is named
/// `part-number`, and the number is also in the colour of its points.
abstract final class MouthRegions {
  /// 0 is the skin around the mouth, which belongs to no area.
  static const Map<MouthArea, Set<int>> _numbers = {
    MouthArea.lips: {1, 2, 3, 4},
    MouthArea.cheeks: {5, 10, 11},
    MouthArea.gums: {6, 7},
    MouthArea.hardPalate: {8},
    MouthArea.softPalate: {9},
    MouthArea.tongue: {12, 13, 14},
    MouthArea.floor: {15},
    MouthArea.throat: {16},
  };

  static final List<String> nodes = [
    for (final number in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 15, 16]) 'body-$number',
    for (final part in ['rest', 'raised'])
      for (final number in [12, 13, 14, 16]) '$part-$number',
  ];

  static MouthArea? areaOf(String node) {
    final number = int.tryParse(node.split('-').last);
    for (final MapEntry(key: area, value: numbers) in _numbers.entries) {
      if (numbers.contains(number)) return area;
    }
    return null;
  }

  /// The state of the parts 1 to 16 for the shader: 1 a finding, 2 on the page, 3 both.
  static List<double> states({required MouthArea? area, required Set<MouthArea> findings}) => [
    for (var number = 1; number <= 16; number++)
      (findings.any((found) => _numbers[found]?.contains(number) ?? false) ? 1 : 0) +
          ((_numbers[area]?.contains(number) ?? false) ? 2 : 0),
  ];
}

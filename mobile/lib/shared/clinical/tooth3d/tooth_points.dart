/// The fixed points of one tooth in `assets/models/teeth.glb`, in the model's units
/// (about a centimetre). Written by the script that builds the model.
///
/// The model has the teeth of the patient's left side only; the right side is the
/// same teeth mirrored.
class ToothPoints {
  const ToothPoints(this.centre, this.margin, this.frontSpot, this.topSpot);

  final List<double> centre;

  /// The height of the gum margin.
  final double margin;

  /// Where decay or a filling shows on the outer side.
  final List<double> frontSpot;

  /// The same on the biting surface; far away on front teeth, which have none.
  final List<double> topSpot;

  /// The points of an FDI number of the permanent teeth.
  static ToothPoints of(int tooth) => _points[meshKey(tooth)]!;

  /// The number of the tooth in the model that [tooth] is drawn with.
  static int meshKey(int tooth) =>
      switch (tooth ~/ 10) {
        1 || 2 => 20,
        _ => 30,
      } +
      tooth % 10;

  static bool isMirrored(int tooth) => tooth ~/ 10 == 1 || tooth ~/ 10 == 4;
  static bool isUpper(int tooth) => tooth < 30;
}

const _points = <int, ToothPoints>{
  21: ToothPoints([0.367, 0.119, 2.069], 0.517, [0.438, 0.017, 2.399], [
    0,
    99,
    0,
  ]),
  22: ToothPoints([1.003, 0.083, 1.92], 0.427, [1.141, -0.073, 2.134], [
    0,
    99,
    0,
  ]),
  23: ToothPoints([1.499, 0.157, 1.607], 0.579, [1.701, 0.079, 1.777], [
    0,
    99,
    0,
  ]),
  24: ToothPoints([1.844, 0.158, 1.187], 0.488, [2.099, -0.012, 1.309], [
    1.844,
    0.068,
    1.187,
  ]),
  25: ToothPoints([2.135, 0.197, 0.621], 0.524, [2.404, 0.024, 0.669], [
    2.135,
    0.071,
    0.621,
  ]),
  26: ToothPoints([2.379, 0.228, -0.091], 0.595, [2.776, 0.095, -0.091], [
    2.379,
    0.117,
    -0.091,
  ]),
  27: ToothPoints([2.578, 0.371, -0.905], 0.72, [2.872, 0.22, -0.905], [
    2.578,
    0.24,
    -0.905,
  ]),
  28: ToothPoints([2.731, 0.454, -1.709], 0.796, [3.082, 0.296, -1.709], [
    2.731,
    0.319,
    -1.709,
  ]),
  31: ToothPoints([0.278, -0.272, 1.907], -0.676, [0.356, -0.176, 2.336], [
    0,
    99,
    0,
  ]),
  32: ToothPoints([0.756, -0.33, 1.752], -0.722, [0.913, -0.222, 2.044], [
    0,
    99,
    0,
  ]),
  33: ToothPoints([1.174, -0.354, 1.47], -0.783, [1.394, -0.283, 1.684], [
    0,
    99,
    0,
  ]),
  34: ToothPoints([1.58, -0.362, 1.054], -0.729, [1.777, -0.229, 1.149], [
    1.58,
    -0.109,
    1.054,
  ]),
  35: ToothPoints([1.942, -0.314, 0.496], -0.64, [2.185, -0.14, 0.529], [
    1.942,
    -0.141,
    0.496,
  ]),
  36: ToothPoints([2.284, -0.221, -0.338], -0.588, [2.695, -0.088, -0.338], [
    2.284,
    -0.06,
    -0.338,
  ]),
  37: ToothPoints([2.544, -0.027, -1.21], -0.37, [2.797, 0.13, -1.21], [
    2.544,
    0.056,
    -1.21,
  ]),
  38: ToothPoints([2.755, 0.053, -2.159], -0.253, [3.026, 0.247, -2.159], [
    2.755,
    0.207,
    -2.159,
  ]),
};

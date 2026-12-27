import 'package:spu_dental/shared/grading/grading.dart';

/// Grading schemes as the super admin configures them (the values are configuration).
const numeric0to10 = GradingScheme(
  id: 1,
  type: GradingType.numeric,
  min: 0,
  max: 10,
);

const numeric0to100 = GradingScheme(
  id: 4,
  type: GradingType.numeric,
  min: 0,
  max: 100,
);

const letterCodes = GradingScheme(
  id: 2,
  type: GradingType.code,
  codes: ['A', 'B', 'C', 'D'],
);

const passFail = GradingScheme(id: 3, type: GradingType.passFail);

// Builds lib/l10n/app_ar.arb and lib/l10n/app_en.arb from the fragments under
// l10n/. Run from mobile/: `dart run tool/merge_arb.dart`, then `flutter gen-l10n`.
// The output files are generated and gitignored; edit the fragments instead.
import 'dart:io';

import 'src/arb_merger.dart';

void main(List<String> args) {
  final source = Directory(args.isNotEmpty ? args[0] : 'l10n');
  final output = Directory(args.length > 1 ? args[1] : 'lib/l10n');
  try {
    final written = writeMergedArb(source, output);
    for (final file in written) {
      stdout.writeln('wrote ${file.path}');
    }
  } on ArbMergeException catch (e) {
    stderr.writeln(e);
    exitCode = 1;
  }
}

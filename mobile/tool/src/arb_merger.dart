/// Merges the per-feature ARB fragments under `l10n/` into one ARB file per
/// language (`lib/l10n/app_ar.arb`, `lib/l10n/app_en.arb`), which
/// `flutter gen-l10n` then turns into `AppLocalizations`.
///
/// A fragment is a file named `<name>_ar.arb` or `<name>_en.arb` anywhere under
/// `l10n/`. The merge fails when:
/// - a fragment has no partner in the other language in the same folder;
/// - a fragment and its partner do not have the same message keys;
/// - two fragments of the same language define the same key;
/// - a fragment is not a JSON object.
library;

import 'dart:convert';
import 'dart:io';

/// The languages of the app. Arabic is the default.
const List<String> arbLanguages = <String>['ar', 'en'];

/// Thrown when the fragments cannot be merged. [problems] lists every problem
/// found, so one run reports all of them.
class ArbMergeException implements Exception {
  ArbMergeException(this.problems);

  final List<String> problems;

  @override
  String toString() => 'ARB merge failed:\n${problems.map((p) => '  - $p').join('\n')}';
}

/// Reads every fragment under [sourceDir] and returns the merged ARB content
/// per language, keyed by language code. Keys are sorted, `@@locale` first.
Map<String, Map<String, Object?>> mergeArbFragments(Directory sourceDir) {
  final problems = <String>[];
  final fragments = <String, Map<String, File>>{}; // base path -> language -> file
  final pattern = RegExp(r'^(.*)_(' + arbLanguages.join('|') + r')\.arb$');

  final files = sourceDir.existsSync()
      ? (sourceDir.listSync(recursive: true).whereType<File>().toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];
  for (final file in files) {
    final path = _relative(file.path, sourceDir.path);
    if (!path.endsWith('.arb')) continue;
    final match = pattern.firstMatch(path);
    if (match == null) {
      problems.add('$path: name must end in ${arbLanguages.map((l) => '_$l.arb').join(' or ')}');
      continue;
    }
    fragments.putIfAbsent(match.group(1)!, () => <String, File>{})[match.group(2)!] = file;
  }
  if (fragments.isEmpty && problems.isEmpty) {
    problems.add('no ARB fragments found under ${sourceDir.path}');
  }

  final merged = <String, Map<String, Object?>>{
    for (final lang in arbLanguages) lang: <String, Object?>{},
  };
  final keyOwner = <String, Map<String, String>>{
    for (final lang in arbLanguages) lang: <String, String>{},
  };

  for (final entry in fragments.entries) {
    final base = entry.key;
    final byLang = <String, Map<String, Object?>>{};
    for (final lang in arbLanguages) {
      final file = entry.value[lang];
      if (file == null) {
        problems.add('${base}_$lang.arb is missing (its partner in the other language exists)');
        continue;
      }
      final content = _readJsonObject(file, '${base}_$lang.arb', problems);
      if (content != null) byLang[lang] = content;
    }
    if (byLang.length != arbLanguages.length) continue;

    final keySets = {
      for (final lang in arbLanguages) lang: _messageKeys(byLang[lang]!),
    };
    for (final lang in arbLanguages) {
      for (final other in arbLanguages.where((l) => l != lang)) {
        for (final key in keySets[lang]!.difference(keySets[other]!)) {
          problems.add('${base}_$other.arb: key "$key" is missing (it is in ${base}_$lang.arb)');
        }
      }
    }

    for (final lang in arbLanguages) {
      final fileName = '${base}_$lang.arb';
      byLang[lang]!.forEach((key, value) {
        if (key.startsWith('@@')) return; // file-level metadata; the merger sets @@locale
        final previous = keyOwner[lang]![key];
        if (previous != null) {
          problems.add('$fileName: key "$key" is already defined in $previous');
          return;
        }
        keyOwner[lang]![key] = fileName;
        merged[lang]![key] = value;
      });
    }
  }

  if (problems.isNotEmpty) throw ArbMergeException(problems);

  return {
    for (final lang in arbLanguages)
      lang: <String, Object?>{
        '@@locale': lang,
        for (final key in merged[lang]!.keys.toList()..sort(_compareKeys)) key: merged[lang]![key],
      },
  };
}

/// Merges [sourceDir] and writes `app_<lang>.arb` files into [outputDir].
/// Returns the files written.
List<File> writeMergedArb(Directory sourceDir, Directory outputDir) {
  final merged = mergeArbFragments(sourceDir);
  outputDir.createSync(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  return [
    for (final lang in arbLanguages)
      File('${outputDir.path}/app_$lang.arb')
        ..writeAsStringSync('${encoder.convert(merged[lang])}\n'),
  ];
}

Set<String> _messageKeys(Map<String, Object?> content) =>
    content.keys.where((k) => !k.startsWith('@')).toSet();

/// Sorts message keys alphabetically and keeps each `@key` right after `key`.
int _compareKeys(String a, String b) {
  final baseA = a.startsWith('@') ? a.substring(1) : a;
  final baseB = b.startsWith('@') ? b.substring(1) : b;
  final byBase = baseA.compareTo(baseB);
  if (byBase != 0) return byBase;
  return a.startsWith('@') ? 1 : -1;
}

Map<String, Object?>? _readJsonObject(File file, String name, List<String> problems) {
  try {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is Map<String, Object?>) return decoded;
    problems.add('$name: must be a JSON object');
  } on FormatException catch (e) {
    problems.add('$name: invalid JSON (${e.message})');
  }
  return null;
}

String _relative(String path, String root) {
  var rel = path.substring(root.length);
  rel = rel.replaceAll(r'\', '/');
  return rel.startsWith('/') ? rel.substring(1) : rel;
}

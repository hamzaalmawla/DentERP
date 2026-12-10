# features/

One folder per area (`auth/`, `student/`, `supervisor/`, `maintenance/`, `notifications/`) and one
folder per feature inside it, each with (CLAUDE.md, mobile rules):

- `model/` freezed data classes and the repositories (abstract class plus one implementation);
- `viewmodel/` a Riverpod `Notifier` per screen; no widget code, unit-tested with fake repositories;
- `view/` screens and widgets that read their ViewModel only.

A feature's strings live in its own ARB fragments, `l10n/<area>/<feature>/<feature>_ar.arb` and
`_en.arb`; tests mirror this folder under `test/features/`.

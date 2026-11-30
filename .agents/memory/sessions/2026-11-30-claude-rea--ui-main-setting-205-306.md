# 2026-11-30 | claude | rea | ui-main-setting-205-306

## Task
Owner: the rule dialog is wrong for 205 / 206 / 305 / 306 on `:8081` — a colleague's front-end spec
and four shots. Then: is `origin/feature-210000-field-adjust` merged and related? Then: the plan is
signed, implement; abandon plans 306-main-setting and ui-map-orphans.

## Done
- Spec and shots ingested under `rea-ui/sources/` (`2026-11-30-…`). Spec §3 checked against
  `REA_kernel@45d27c0` (`demo`), its "修改前" blocks against `REA_UI@7c7e480`: both match.
- Plan ui-main-setting-205-306: drafted, signed by the owner on
  `debug-ui_205-206-305-306-main-setting`, shipped `REA_UI@5bad34c` over `develop@7c7e480` — 9 files,
  vitest 58 / 1072 (was 1048), lint 0 errors / 24 warnings (unchanged), build OK. Not pushed.
- Modules: rule-codes › 205 / 206 (new), › 305, › 306 (rewritten at `5bad34c`); rule-editor (the
  three map keys, `GroupAddInput`'s new behaviour, the top-level `textAdd` form item); ruleset-api ›
  Save (a translator `ArgumentException` is a 500).
- Branch: `edddf91` is in `origin/develop` (merge `3268017`); 304 and 210000 only — unrelated.
- Plans 306-main-setting and ui-map-orphans: `Abandoned:` on the owner's word, then `plan done`;
  field-map and scope-conditions no longer name the second.

## Decisions & pitfalls
- Before signing, the spec's code ran on a copy under `.agents/scratch/ui-main-205-306` (own
  `git init`, `node_modules` symlinked): 9 failures = the 9 tests the spec rewrites. After signing the
  five source files were copied from it — its base files were byte-identical to the child's.
- Found there, not in the spec: a top-level `textAdd` had no form item, so 306's required list
  passed empty. One form item added; the spec's two over-long lines wrapped.
- The existing `GroupAddInput` tests stub `el-form`, so rules never run there: the period cases
  mount with real Element Plus and assert on what `validateAll()` rejects with.
- zsh does not word-split `$p`, so `set -- $p` gave `ingest` one bad path: one call per file, `NAME=`.
- Line numbers from the scratch copy were off: cite from `projects/ui`. The child commit went through.

## TODO
- Owner: plan › Done when (mock, then the `demo` kernel); push the branch, merge; `Verified:`.
- Owner's call, plan › Not in this plan: blank cells of a top-level code list, the raw read view,
  the served labels inside a 305 row.
- `origin/feature-210000-field-adjust` is merged and can be deleted on the remote.

# 2026-11-30 | claude | rea | ui-main-setting-205-306

## Task
Owner: the rule dialog is wrong for 205 / 206 / 305 / 306 on `:8081` — a colleague's front-end spec
and four shots. Mid-session: is `origin/feature-210000-field-adjust` merged, and is it related?

## Done
- Spec and shots ingested under `rea-ui/sources/` (`2026-11-30-…`). Spec §3 checked against
  `REA_kernel@45d27c0` (`demo`), its "修改前" blocks against `REA_UI@7c7e480`: both match.
- Facts to modules: rule-codes › 205 / 206 (new), › 305 and › 306 (rewritten: the kernel replaced the
  fields 2026-10-29…11-06, the map did not follow); rule-editor (a top-level `textAdd` is never
  validated; the inert keys); ruleset-api › Save (a translator `ArgumentException` is a 500).
- Plan ui-main-setting-205-306 (draft): the spec's change, plus a form item around the top-level
  `textAdd` (306's required list was unchecked), minus two over-long lines. No child write.
- Branch: `edddf91` is in `origin/develop` (merge `3268017`); 304 and 210000 only — unrelated.

## Decisions & pitfalls
- The spec's code was applied to a copy of the ui under `.agents/scratch/ui-main-205-306` (own
  `git init`, `node_modules` symlinked) and run there: 9 failures = the 9 tests the spec rewrites; the
  rest of the plan's "Tried before signing" comes from mounting with real Element Plus.
- vitest shows `console.log` only with `--reporter=verbose --silent=false`; in jsdom a failed
  validate leaves no `.el-form-item__error` — count `.is-error`.
- zsh does not word-split `$p`, so `set -- $p` gave `ingest` one bad path: one call per file, `NAME=`.
- Line numbers copied from the scratch copy were off by the lines already added there; re-read them
  from `projects/ui` before citing.
- Rewriting rule-codes › 306 dropped the four 2026-09-16 shots plan 306-main-setting rests on
  (`check` then offers them to `prune`); one sentence keeps them cited.

## TODO
- Owner: `Writes: REA_UI (<branch>)` and `Signed:` on plan ui-main-setting-205-306; then the Steps.
  Three calls listed under "Not in this plan" (blank cells of a top-level code list, raw read view,
  served labels inside a 305 row).
- Owner: plan 306-main-setting (shipped `8281dbb`, unverified) is moot — the kernel removed its
  fields; plan ui-map-orphans' count of inert keys is stale for the same reason. Neither edited here.
- `origin/feature-210000-field-adjust` is merged and can be deleted on the remote.

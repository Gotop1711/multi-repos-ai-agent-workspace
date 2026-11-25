# 2026-11-25 | claude | rea | ui-docs-exports-history

## Task
Owner: before `REA_UI@5e23e52`, did REA_UI have no `docs/` and no `exports/`? Then: made by 99's
local agent, so delete and ignore? Then, agreed with 99: delete both, ignore both; first take
`docs/addon-board-design.md` into the workspace (plan ui-addon-level-evaluation L40 cites its §7).

## Done
- History (read-only git): `exports/` first appears at `5e23e52`; `docs/` existed 2026-07-28 →
  2026-09-21, removed by `a024004`. `5e23e52` reached `develop` in `f07ae93`.
- Origin: the spec names `.kombai/prototype/` (gitignored in the same commit) as prototype and
  generator; `exports/*.html` are `build-export.mjs` output (`:14`); `exports/*.md` is an older copy.
- Plan ui-remove-docs-exports: drafted, signed on `develop` (owner), `Amended:` to match; shipped
  `REA_UI@9180866` on local `develop` over `2843adf` — 4 files gone, `/docs/` `/exports/` ignored
  (`.gitignore:44-46`); vitest 57 / 1037, lint 0 errors, build OK. Owner pushed `develop` and
  verified (`Verified:` dash fixed to ` — `, `Status:` set); `plan done`.

## Decisions & pitfalls
- Not ingested: `ingest` refuses a file inside `projects/` (a child's document is cited
  `<repo>@<sha>` + path). `REA_UI@5e23e52 docs/addon-board-design.md:386` stays readable after the
  removal — `5e23e52` is on `origin/develop`. Copying it out to dodge the guard was not done.
- Plan ui-addon-level-evaluation is held as draft, so its L40 re-cite is left to it (Done when).
- The index sat at 120: the new hook kept to one line, and the rea-proto-payment-snapshot hook lost
  its history clause (`plan payment-snapshot, verified 2026-11-16`). A first cut on the drawer
  hook saved no line — macOS `fold -w 100` did not count as estimated; measure with `fold` itself.
- First draft said `5e23e52` reached `develop` in `66aaf3b`; it was already there (`f07ae93`).
- zsh: `$C:exports/…` applies the `:e` modifier — write `${C}:path` in git object names.
- rea-ui index sits at its cap (100): the ignore is not restated there — `.gitignore:44` and the
  commit say it.

## TODO
- 99: keep a copy of the spec before pulling `9180866` — the pull deletes it from his tree.
- Plan ui-addon-level-evaluation L40: re-cite to `REA_UI@5e23e52 docs/addon-board-design.md:386`
  when that plan is taken up (the file is gone from `develop`).

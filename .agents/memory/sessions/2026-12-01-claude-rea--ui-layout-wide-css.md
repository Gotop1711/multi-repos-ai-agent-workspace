# 2026-12-01 | claude | rea | ui-layout-wide-css

## Task
Owner asks for an opinion on two changes to `REA_UI src/layouts/DefaultLayout.vue`'s CSS: drop
`container-wide` (`wide-mode` on the parent can say it), and drop the button width the wide-mode
right aside still reserves, the 申報資料上傳 button having moved to `Payment.vue`.

## Done
- Both confirmed at `REA_UI@a39d606` (`develop`, clean); answer given in session.
- Plan ui-layout-wide-css drafted (not signed, nothing written to the child): the two changes, plus
  two more leftovers of the same button in the same style block; the exact style block in Steps.
- Owner then: do it directly on `develop`. Unsigned, so first only a scratch copy of `a39d606`
  (Steps 1-3; vitest 60 / 1089, lint 0 errors, build OK). Owner signed; the same change landed as
  `REA_UI@eb1d3ea` on `develop` (same numbers); the owner pushed it. `Shipped:` written; rea-ui › Layout
  re-cited at `eb1d3ea`.

## Decisions & pitfalls
- The 48px rule is not a survivor of the move: `5e23e52` (a colleague's 加成 commit) added it one
  commit after `147c44d` emptied the aside. Its comment was stale the day it landed.
- `.container.container-wide` and `.wide-mode .container` have the same specificity under
  `scoped` (the attribute sits on the last compound either way), so nothing else shifts.
- CSS is not something vitest (jsdom) can check: the plan's claims rest on the cascade and on
  Element Plus's stylesheet, marked inferred where so; the browser check is the owner's step.
- rea-ui/index.md was at its cap (100 wrapped): the new sentence cost two history clauses in the
  same bullet (the file before `bd068c8`; the two deleted right-drawer files). `git log` has them.
- The child `git commit` on the signed `Writes:` branch went through this time.
- Running vitest / build for the child from the workspace root (`npm --prefix`, `--root`) left
  an `.eslintrc-auto-import.json` here (auto-import writes to the cwd); `check` caught it, removed.
- `cd` into `projects/ui` in a compound command moved the shell's start folder: `git -C` instead.

## TODO
- Owner: `npm run dev` (plan › Done when — the layout was reasoned, not seen in a browser);
  `Verified:`.
- Lint warnings went 24 → 942 with `68bcf48` (819 auto-fixable, two 檢核結果 views): not this plan.

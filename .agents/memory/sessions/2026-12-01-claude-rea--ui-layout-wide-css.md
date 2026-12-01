# 2026-12-01 | claude | rea | ui-layout-wide-css

## Task
Owner asks for an opinion on two changes to `REA_UI src/layouts/DefaultLayout.vue`'s CSS: drop
`container-wide` (`wide-mode` on the parent can say it), and drop the button width the wide-mode
right aside still reserves, the 申報資料上傳 button having moved to `Payment.vue`.

## Done
- Both confirmed at `REA_UI@a39d606` (`develop`, clean); answer given in session.
- Plan ui-layout-wide-css drafted (not signed, nothing written to the child): the two changes, plus
  two more leftovers of the same button in the same style block; the exact style block in Steps.
- rea-ui › Layout: wide mode since `5e23e52` and the 48px strip, one sentence.

## Decisions & pitfalls
- The 48px rule is not a survivor of the move: `5e23e52` (a colleague's 加成 commit) added it one
  commit after `147c44d` emptied the aside. Its comment was stale the day it landed.
- `.container.container-wide` and `.wide-mode .container` have the same specificity under
  `scoped` (the attribute sits on the last compound either way), so nothing else shifts.
- CSS is not something vitest (jsdom) can check: the plan's claims rest on the cascade and on
  Element Plus's stylesheet, marked inferred where so; the browser check is the owner's step.
- rea-ui/index.md was at its cap (100 wrapped): the new sentence cost two history clauses in the
  same bullet (the file before `bd068c8`; the two deleted right-drawer files). `git log` has them.
- `cd` into `projects/ui` in a compound command moved the shell's start folder: `git -C` instead.

## TODO
- Owner: read the plan; branch name (`feature-layout-wide-css` proposed); `Writes:` + `Signed:`.
- Then: apply Steps 1-4, `Shipped:`, rewrite rea-ui › Layout at the shipped sha.

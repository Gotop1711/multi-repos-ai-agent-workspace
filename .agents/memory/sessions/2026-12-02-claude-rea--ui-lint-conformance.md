# 2026-12-02 | claude | rea | ui-lint-conformance

## Task
Owner: does nhia-frontend-standard (or the 三代 regulations generally) require a project's lint
setup — and if so, does `REA_UI`'s lint meet it?

## Done
- Regulation: searched the whole text layer and looked at `R.p9`, `R.p55`, `R.p301`, `R.p303`.
  ESLint + Prettier are 肆 四 best practice, off the mandatory list; no rule set is printed; 附件六
  is the style a lint can hold; the whitelist bounds the packages.
- `REA_UI@eb1d3ea`: read `eslint.config.js`, `package.json`, the lock, `.editorconfig`, the
  pipeline; ran `npx eslint ./src -f json` (0 errors, 942 warnings, 76 files, no `.ts`).
- Module ui-lint (new): asked / has / against. nhia-frontend-standard › Tooling: one clause.
- Plan ui-lint-conformance (draft): the pin, the warnings, and four rulings for the owner.

## Decisions & pitfalls
- A module, not the rea-ui index: that doc sits at its cap (100) and lint is more than a line.
- The product index is at 120 of 120 after the two hooks — both kept to one wrapped line.
- OCR pointed at the two picture-only facts (`lintOnSave: false`, the scaffold's 否 to ESLint);
  both are cited as the pictures, after looking.
- A `prettier --check` dry run on a scratch export (`npx prettier@3.6.2`) was refused by the
  harness (fetching and running a package): the plan says "not measured" instead of a file count.
- An earlier `cd .agents/memory/sessions && …` moved the shell's folder; later calls `cd` back by
  absolute path. Lint in the child ran in a subshell — nothing written (`git status` clean).
- Not widened to the other whitelist rows (`vitest`, `vite` …): the question was lint.

## TODO
- Owner: the four rulings in plan ui-lint-conformance, then `Signed:` — or `plan rm` if no change.
- Owner, another task's line: nhia-regulation › The five-character subsystem code says `REA_UI`
  "already follows" 肆's file naming with `Payment.vue` — 肆 asks kebab-case files (R L675), so
  only the component half holds. Reported, not edited.
- Owner: push `rea` when ready.

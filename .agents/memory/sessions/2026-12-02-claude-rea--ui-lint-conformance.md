# 2026-12-02 | claude | rea | ui-lint-conformance

## Task
Owner: does the 三代 regulation require a project's lint setup, and does `REA_UI` meet it? Then,
the plan signed, four rulings: pin `eslint` 9.39.1 and clear the warnings, commit; Prettier now
from the regulation, no architect; `.ts` left; the `lint:fix` changes a new commit.

## Done
- Regulation read whole (text layer, `R.p9`, `R.p55`, `R.p301`, `R.p303`): ESLint + Prettier are
  best practice, no rule set, no Prettier version; the whitelist gives the ceilings. Module ui-lint.
- Plan ui-lint-conformance: drafted, signed by the owner, `Amended:`, `Shipped:` — four commits on
  REA_UI's local `develop` over `eb1d3ea`: `e5ea8ae` pin, `412a40f` warnings 942 → 0, `3fcb5ad`
  Prettier config, `e974cf2` format (134 files) — pushed by the owner — then `b73cf2f` (local),
  `no-console` allowing `console.error`. vitest 60 / 1089, build, lint, format check clean.
- Docs re-cited: rea-ui › Run / test, ui-deployment › The pipeline (`format:check`), the index.

## Decisions & pitfalls
- zsh does not word-split `$opts`: the first Prettier dry run ran with defaults (double quotes,
  23k lines) and looked like a different tool. Options go in a `.prettierrc.json`, also in scratch.
- Prettier × Vue condense: a line break Prettier puts between inline siblings drops the space
  that separated them. Found by parsing every template before and after (`@vue/compiler-dom`),
  not by the tests, which passed. Seven spaces, one file; `<!-- prettier-ignore -->` must be the
  exact comment — with a reason inside it, Prettier ignored the directive.
- `singleAttributePerLine` chosen over the signed step's literal JSON: it is the old ESLint rule.
- `eslint-config-prettier` zeroes `curly`; the ui's rules therefore come after it.
- An `npx prettier@3.6.2` dry run before signing was refused by the harness; after signing,
  `npm install` and all four child commits went through.
- A `cd projects/ui && …` moves the shell's folder; every call starts with an absolute `cd`.
- Not widened to the other whitelist rows (`vitest`, `vite` …): the question was lint.
- Owner asked afterwards what else was read. 附件六 had been read as text only; its eight sample
  pictures, looked at after shipping, agree with the Prettier options and show `console.error`
  in a 正確 `catch` — the line `412a40f` removed. Owner: allow it, restore: `b73cf2f`, a new
  commit, since `e974cf2` was already on `origin/develop` (checked before choosing not to fold).

## TODO
- Owner: look at 檢核結果 (both views) and a rule dialog in a browser; push `b73cf2f`; `Verified:`.
- Owner: open branches will conflict with `e974cf2`; rebase them and run `npm run format`.
- Owner, another task's line: nhia-regulation › The five-character subsystem code says `REA_UI`
  "already follows" 肆's file naming with `Payment.vue` — 肆 asks kebab-case files (R L675).
- Owner: push `rea` when ready.

# 2026-11-19 | claude | rea | ui-addon-rebase-develop

## Task
Owner: `feature-addOn-refurbish` (450dafe over develop@e64940f) conflicts when rebased onto
`develop`, which gained `b7a9839` (支付標準 back on the Payment snapshot). Resolve.

## Done
- Three textual conflicts (`mock/index.js`, `AddOn.vue`, its test) — but `b7a9839` also removed the
  PayItem layer the new page queried through (`usePayItemSearch`, `mock/payItemData.js`, `odata.ts`).
- Rebased: page and test take the branch; mock takes develop's routes plus the AddOn handler; new
  `composables/useOrderCodeSearch.js` (`getOrderCodeList`, keyword, `totalPages`) replaces the
  composable in `AddOnQueryPanel` / `AddOnCopyDialog`; demo PayItem rows dropped from `addOnData.js`.
- vitest 938/938, lint 0 errors, build OK. `REA_UI@8242685` on `feature-addOn-refurbish`, local.
- Plan ui-addon-refurbish amended (header line, Writes, steps 5 / 7); add-on, rea-ui, index re-cited.

## Decisions & pitfalls
- `git merge-tree --write-tree --merge-base=<base> <onto> <tip>` previews a rebase's conflicts and
  the marked files without touching the worktree — cheaper than rebase/abort.
- During `git rebase`, `--ours` is the upstream (develop) and `--theirs` the replayed commit.
- The real conflict was semantic: grep the replayed tree for imports of files the upstream deleted
  before resolving markers; the markers alone would have left a page that fails to build.
- Snapshot `Detail/Get` is read-only and public dev; probing it for 83037C settled whether the
  seeds need PayItem rows (they do not).

- The pipeline's vitest timed out AddOn.test.js and DefaultLayout.test.js (≈6 s on the runner, 1.5–1.9 s
  here): the first test in a file pays the Element Plus import; `testTimeout: 20000` in
  `vite.config.js`, amended into the one commit → `REA_UI@8242685`.

## TODO
- Owner: push `feature-addOn-refurbish`, try `VITE_USE_MOCK=true npm run dev` (search 83037C; the
  medical-order list now comes from the snapshot), then `Verified:`.
- Owner pushed `feature-addOn-refurbish` (force, = `8242685`) and `develop` (= `b7a9839`); docs re-worded.

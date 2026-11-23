# 2026-11-23 | claude | rea | upload-drawer-plan-review

## Task
Owner: REA_UI has moved — does plan ui-upload-drawer-payment-only (draft, against `bd068c8`) need
adjusting? Assessment only; no document changed but this log.

## Done
- `develop@e7e7cb7` merges `feature-layout-routing-refactor` as `69d952b` — same tree as the
  `9e92dba` the routing plan's `Shipped:` names (`git rev-parse <sha>^{tree}` equal), so the
  precondition "after ui-layout-routing" is met and the drawer block is still in the layout.
- Needs amending, not rewriting: (1) layout lines shifted — button `DefaultLayout.vue:43-48`, drawer
  `:49-59`, imports `:66-67`, `isRightDrawerVisible` `:73`, aside width `:87-95` (plan says
  `53-69`, `84`, `120-128` at `bd068c8`); (2) `tests/unit/layouts/DefaultLayout.test.js:54` now
  asserts `[aria-label="申報資料上傳"]` exists — the Writes' "if it asserts the aside" is no longer
  conditional, the assertion flips; (3) the drawer will sit inside `.el-tabs__content { overflow:
  clip }` (`DefaultLayout.vue:98-99`) and under `KeepAlive` — `ValidationResult.vue:498` already
  does the same (not teleported, `:497`), so a dev check, not a design change; a drawer left open
  on 支付標準 comes back open when the tab returns.
- Unchanged since `bd068c8`, citations hold: `Payment.vue` (top bar is `:3-78`, the plan's `3-100`
  was loose), `HospitalDataUploadPanel.vue:158,160`, its test, `ValidationResult.vue:498`.
  `tests/unit/views/payment/` has only `SaveDialog.test.js` — the new drawer case is a new file.
- Owner's open point stands: button in the top bar's right group or at the top of the body.

## Decisions & pitfalls
- A `Shipped:` sha can leave `develop` under a different sha after a rebase-merge; compare trees
  before calling a line stale. Reported, not fixed (another plan's documents): routing plan
  `Shipped:` / index L57 / rea-ui › Layout say "local, not yet on develop"; rea-ui › Layout still
  cites the drawer at `:53-69,84 @442ef39`. Those move with the routing plan's `Verified:`.

## TODO
- Owner: say the word and the plan is amended as above against `develop@e7e7cb7`; choose the
  button's place; `Verified:` on ui-layout-routing (merged `e7e7cb7`) then its docs re-cite.

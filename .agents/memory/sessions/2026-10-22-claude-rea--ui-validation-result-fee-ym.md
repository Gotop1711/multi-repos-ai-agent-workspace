# 2026-10-22 | claude | rea | ui-validation-result-fee-ym

## Task
Owner: the 檢核結果 tab's month filter, 申報年月 `APPL_DATE` since `REA_UI@8bd3b9f`, goes back to
費用年月 `FEE_YM`. The earlier plan is verified and removed, so this is a new plan.

## Done
- `REA_UI` `develop` = `origin/develop` = `9540926` (the owner pushed the five validation-result
  commits and ui-scope-same-op-chain); clean.
- Plan ui-validation-result-fee-ym drafted, signed in the IDE, shipped: `REA_UI@3cb65b7` (`develop`,
  unpushed) — `feeYm` key, `FeeYm` month match, default `2025-12`, label 費用年月 `FEE_YM`; three
  tests re-pinned. 55 files / 1183 tests, lint clean. validation-result › Scope form re-cited;
  rea-ui › Branches (origin/develop was `9540926` already, the doc said `8bd3b9f`).

## Decisions & pitfalls
- The label is plain 費用年月, not the mock-up's 申報年月／費用年月: 申報年月 would again suggest
  `ApplDate`. The drawer already says 費用年月 and `FEE_YM`, so it needs no change.
- Not a revert of `8bd3b9f`: that commit also removed the 統計依… line, which stays removed.

## TODO
- Owner: verify on `npm run dev`, then `Verified:`; push `develop` and `rea`.

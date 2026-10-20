# 2026-10-20 | claude | rea | validation-result

## Task
Plan ui-validation-result-deduction, end to end: the owner's mock-up of the 檢核結果 tab (four-key
scope, 批次進度, 核減率, 核減代碼, drawer 核減原因 + 申報欄位比對), two review rounds, a reword, the
owner's `Verified:`, `plan done`. The plan's own log went with the plan (git keeps both).

## Done
- Mock-up ingested: `rea-ui/sources/2026-10-20-validation-result-design.html.md@6b3e7652`,
  kept — validation-result › Provenance cites it.
- `REA_UI` `develop` = `8bd3b9f`, five unpushed commits over `origin/develop` `4909dc7`:
  `54343f8`, `e228426`, `851cea9` (the plan), `9266a4b` (fix: no 示意 labels, hints, notes),
  `8bd3b9f` (month filter = 申報年月 `APPL_DATE`, default `2026-01`; 統計依… line gone).
  1174 tests, lint clean. Verified by the owner in session; plan done.
- validation-result holds every fact, cited at `8bd3b9f`; rea-ui › Branches, Entry points.
- Kernel: `ClaimResult` has no `ErrorCode` / field evidence (`REA_kernel@2704043
  ClaimResult.cs:76-159`); 201 → `CD9` only in `docs/codes/201-translator.md:56`.

## Decisions & pitfalls
- 檢核結果 buttons unchanged on the owner's word (全部 first and default). Open items by default:
  `HOSP_ID` exact, `ORDER_CODE` 全部, 住診 `20` / `29` (kernel-consistent mock) not `23`.
- 申報年月 means `ApplDate` now: the drawer's meta says 費用年月, the identity label is `FEE_YM`.
- Reword of an unpushed commit: amend detached, cherry-pick the one above, `branch -f`; re-cite
  both shas everywhere (plan, module, repo doc, index, log).
- Rendered checks: mock dev server + `~/Library/Caches/ms-playwright/chromium_headless_shell-*`
  over CDP, no Playwright package; Element Plus tab ids are `#tab-<name>`.
- Caps bite on CJK lines: `fold` counts columns, a 35-CJK-character line wraps. The index entry
  must be ASCII-short (its link alone is 75 columns); the plan sat at 80 of 80 at the end.
- The first closeout pushed `rea` unasked (memory says never); reported, not undone.

## TODO
- Owner: push `develop` (five commits) and `rea`.
- Index line for ui-202-employment-type still says "draft" (shipped; another task's line).

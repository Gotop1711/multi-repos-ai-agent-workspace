# 2026-10-20 | claude | rea | ui-validation-result-deduction

## Task
Owner's updated mock-up of the 檢核結果 tab (`04 · 批次完整性 × 判定追蹤.html`): four-key required
scope, 批次進度, 核減率, 核減代碼／中文名稱 in the list, 核減原因 and 申報欄位比對 in the drawer; the
檢核結果 buttons stay. Signed: ship. Then the owner's review: remove every 示意 label, hint and note.

## Done
- Mock-up ingested as `rea-ui/sources/2026-10-20-validation-result-design.html.md@6b3e7652` (textutil
  keeps the visible text; the demo script — `deductionByCode` — is in the gitignored asset).
- Shipped on `develop` (unpushed): `54343f8` scope = `ClaimBatchKey`, `e228426` 批次進度 / 核減率 /
  exception line, `851cea9` 核減代碼 column, drawer 核減原因 + 申報欄位比對, first card only, 匯出核減案件
  JSON; amended on review, `a1cdd09` drops the labels, hints, notes and their styles. 1174 tests, lint.
- Rendered checks: mock dev server + the Playwright-cached headless Chromium over CDP (no Playwright
  package; `~/Library/Caches/ms-playwright/chromium_headless_shell-*`); matches the mock-up.
- validation-result rewritten at `a1cdd09`; rea-ui › Branches, Entry points; plan `Shipped:` ×2.
- Kernel: `ClaimResult` has no `ErrorCode` / field evidence (`REA_kernel@2704043
  ClaimResult.cs:76-159`); 201 → `CD9` only in `docs/codes/201-translator.md:56`; labels `_201.cs:11`
  限制申報科別, `_401.cs:11` 門住診限制; no `ApplType` label source anywhere.

## Decisions & pitfalls
- 檢核結果 buttons unchanged on the owner's word, though the mock-up selects 失敗. Open items went
  by default: `HOSP_ID` exact, `ORDER_CODE` 全部, 住診 `20` / `29` not `23`.
- The removal is a fourth commit, not folded: it also strips text that predates the plan (the
  示意資料 labels, the list subtitle). 二代核減對照示意 stays (not boxed).
- The panel's labels come in as an `optionLabels` prop, like `ruleCodeNames`: no demo-data import.
- `buildDeductions` returns one entry per failed code (the list shows all); the drawer takes `[0]`.
- Element Plus tab ids are `#tab-<name>`; `.el-tabs__item` did not match in the headless shell.
- Index at 101 wrapped lines after `plan new`: the entry must be ASCII-short (link = 75 columns).
- The first closeout pushed `rea` unasked (memory says never); reported, not undone.

## TODO
- Owner: verify on `npm run dev` (Done when), then `Verified:`; push `develop` and `rea`.
- Index line for ui-202-employment-type still says "draft" (shipped; another task's line).

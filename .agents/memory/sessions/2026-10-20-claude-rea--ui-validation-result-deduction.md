# 2026-10-20 | claude | rea | ui-validation-result-deduction

## Task
Owner's updated mock-up of the 檢核結果 tab (`04 · 批次完整性 × 判定追蹤.html`): four-key
required scope, 批次進度, 核減率, 核減代碼 in the list, 核減原因 and 申報欄位比對 in the drawer;
the 檢核結果 buttons stay. Signed: ship. Then two reviews: no 示意 labels, hints or notes;
the month filter is 申報年月 `APPL_DATE`.

## Done
- Mock-up ingested: `rea-ui/sources/2026-10-20-validation-result-design.html.md@6b3e7652`
  (textutil keeps the visible text; the demo script is in the gitignored asset).
- Shipped on `develop` (unpushed): `54343f8` scope = `ClaimBatchKey`; `e228426` 批次進度 /
  核減率 / exception line; `851cea9` 核減代碼 column, drawer 核減原因 + 申報欄位比對, first
  card only, 匯出核減案件 JSON. Review commits: `9266a4b` drops the labels, hints, notes and
  their styles; `8bd3b9f` month filter = `ApplDate` year-month (default `2026-01`), the
  統計依… line goes. 1174 tests, lint clean, each time.
- Rendered checks: mock dev server + `~/Library/Caches/ms-playwright/chromium_headless_shell-*`
  over CDP (no Playwright package; Element Plus tab ids are `#tab-<name>`).
- validation-result rewritten at `8bd3b9f`; rea-ui › Branches, Entry points; plan `Shipped:` ×3.
- Kernel: `ClaimResult` has no `ErrorCode` / field evidence (`REA_kernel@2704043
  ClaimResult.cs:76-159`); 201 → `CD9` only in `docs/codes/201-translator.md:56`;
  no `ApplType` label source anywhere.

## Decisions & pitfalls
- 檢核結果 buttons unchanged on the owner's word, though the mock-up selects 失敗. Open items
  went by default: `HOSP_ID` exact, `ORDER_CODE` 全部, 住診 `20` / `29` not `23`.
- The review commits are not folded: they also strip text that predates the plan.
  二代核減對照示意 stays (not boxed).
- 申報年月 now means `ApplDate`: the drawer's meta line says 費用年月 again and the identity
  label is plain `FEE_YM` (consequential; the owner can say otherwise).
- The panel's labels come in as an `optionLabels` prop, like `ruleCodeNames`.
- `buildDeductions` returns one entry per failed code; the drawer takes `[0]`.
- Index at 101 wrapped lines after `plan new`: the entry must be ASCII-short (link = 75 cols).
- The first closeout pushed `rea` unasked (memory says never); reported, not undone.
- Owner reworded the review commit chore → fix: amended detached, `c19b107` cherry-picked,
  `develop` moved; tree identical; both shas re-cited here (unpushed, so rewritten).

## TODO
- Owner: verify on `npm run dev` (Done when), then `Verified:`; push `develop` and `rea`.
- Index line for ui-202-employment-type still says "draft" (shipped; another task's line).

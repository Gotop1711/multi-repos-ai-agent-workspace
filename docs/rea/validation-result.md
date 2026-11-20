# rea / validation-result

The 檢核結果 tab of `REA_UI`: a screen that shows, per 醫令, what the kernel's validation job decided,
and — as a demo mapping — which 二代核減代碼 a failed module would raise. It runs on four built-in
demo rows today, because no kernel endpoint returns a result yet. Cited at `REA_UI@3cb65b7`
(`develop`, paths under `src/`) and `REA_kernel@2704043` (paths under `src/Model/`).

## Provenance
- Written by binghan60 on `origin/feature-ValidationResult` (`caadcfd` init, `7aa9400` feat, merged
  onto `develop` by livia.chen as `63a1f57`, a merge the owner did not push); the owner squashed that
  tree onto `bdd28ec` as `ae5a379` (2026-10-19), identical except the layout's aside comment restored
  to its original wording and the test's `ValidationResult` mock dropped (`git diff 7264c61 ae5a379`).
  The demo data's header says the screen follows a design sketch 「批次完整性 × 判定追蹤」
  (`views/validationResult/validationResultDemoData.js:2`); the owner's 2026-10-20 update of it is
  `rea-ui/sources/2026-10-20-validation-result-design.html.md`, shipped as plan
  ui-validation-result-deduction (`54343f8`, `e228426`, `851cea9`): the four-key scope, the overview,
  the 核減 columns and the drawer's two new sections below; the owner's review then removed every
  示意 label, hint and note from the page and the drawer (`9266a4b`) and made the month filter
  申報年月 `APPL_DATE` (`8bd3b9f`); plan ui-validation-result-fee-ym returned it to 費用年月 `FEE_YM`
  (`3cb65b7`, 2026-10-22).

## What the screen is
- The fifth tab of the frame, label 檢核結果, name `validationResult`: since `REA_UI@9e92dba`
  (`feature-layout-routing-refactor`, plan ui-layout-routing) the child route `/validation-result`
  of `/`, rendering `views/ValidationResult.vue` under the layout's `<KeepAlive>`
  (`src/router/index.js:14-18`); until `bd068c8` the view embedded in the pane
  (`layouts/DefaultLayout.vue:43-49,81`). Ruling (owner, 2026-10-20):
  no 示意 label, section hint or explanatory note on the screen; the demo nature is in the data only.
- Scope form: 院所代號 `HOSP_ID`, 費用年月 `FEE_YM` (a month picker matched against the claim's `FeeYm`
  year-month — ruling, owner, 2026-10-22, after a day as 申報年月 `APPL_DATE`; the label is plain
  費用年月, not the mock-up's 申報年月／費用年月), 醫事類別
  `HOSP_DATA_TYPE` (an `el-option-group` select, 門診 / 住診 / 其他, disabled until an 院所代號 is typed
  and emptied when it is cleared), 申報類別 `APPL_TYPE` — all four required, matched exactly — and
  醫令代號 `ORDER_CODE`, optional (`ValidationResult.vue:19-165`, `:532-537`, `:552-554`;
  `claimResult.js:74-88`). 查詢 refuses with 請填寫必要條件：… listing the empty ones (`:160-166`,
  `:680-690`), 清除條件 empties all five and resets the mode (`:692-699`). Defaults `2025-12` (the demo
  rows' `FeeYm` month), `0401180014`, `11`, `1`, all 醫令 (`validationResultDemoData.js:95-101`).
  Rulings (owner, 2026-10-20, at signing by default): `HOSP_ID` is exact, `ORDER_CODE` defaults to 全部.
  `APPL_DATE` is a shown column and identity field, not a condition.
- Options: `demoHospDataTypes` are the thirteen values and labels of `mock/rulesData.js:1660-1680`,
  i.e. the kernel's `/api/v1/Options/PxxtCode/PBA/011|012|013` as the mock knows them (the mock-up's
  `23 住診其他醫事機構` is the designer's; the mock has `20` and `29`); `demoApplTypes` are the mock-up's
  eight 申報類別, for which no kernel source exists (`validationResultDemoData.js:107-148`). Shown as
  `代碼 · 名稱` by `formatCodedValue` (`claimResult.js:63-71`) in the chips, the list and the drawer.
- Result mode: a radio group 全部 → 失敗 → 正確 over `OrderCodeResult` (`All`/`Fail`/`Pass`,
  `claimResult.js:7-18`). Default 全部 — ruling (owner, 2026-10-19, confirmed 2026-10-20): the buttons
  stay as they are although the mock-up orders 失敗 first and selects it.
- Statistics, computed on the applied scope regardless of mode (`ValidationResult.vue:570-585`):
  批次進度 shows 檢核中 = `Pending + Processing` and 已完成 = `Done` only (inferred from the mock-up's
  demo counts; 工作失敗 / 已放棄 are the worker's retry states, `:186-205`); `JOB_STATUS_ITEMS` keeps all
  five in `ValidationJobStatusEnum` order (`claimResult.js:22-34`). 醫令檢核結果: 通過 Pass, 不通過 Fail,
  通過率 | 核減率 over Pass + Fail (`claimResult.js:98-108`), and an exception line
  例外狀況另列、不計入核減率：NoRule n · 醫令 Skipped n (`ValidationResult.vue:230-236`). The job counts
  are demo constants, zeroed when the scope holds no rows (`validationResultDemoData.js:67-73`); a
  banner 統計暫列 says the figures may move while jobs run, hidden at zero jobs (`:240-247`).
- List: an `el-table` of the scoped rows filtered by mode and sorted by `SeqNo` (toggle), page sizes
  2 and 10; columns 檢核結果, `ORDER_CODE`, 不通過模組／RuleCode (`201 限制申報科別` per failed code),
  核減代碼／中文名稱 (`CD9 支付標準限制申報科別` per failed code; 待補模組對照 when the code has no entry;
  — otherwise), then the identity columns with `HOSP_DATA_TYPE` and `APPL_TYPE` as `代碼 · 名稱`
  (`ValidationResult.vue:299-385`); clicking a row opens the detail, the same row again closes it, a
  mode that excludes the selected row closes it. 匯出核減案件 JSON downloads the scoped `Fail` rows
  whatever the mode as `DeductionClaims_filtered_demo.json` (`:702-706`).
- Detail: a page-local `<el-drawer>` (44%, `result-drawer`) titled 醫令判定明細 with 複製 ClaimResult and
  下載單筆 (`ClaimResult_<SeqNo>_<OrderSeqNo>.json`) in its header (`:453-488`), body
  `views/validationResult/ResultDetailPanel.vue`, props `item`, `ruleCodeNames`, `deduction` (the
  first failed code's mapping or null), `optionLabels` (`ResultDetailPanel.vue:180-200`): 申報識別
  (nine fields, `claimResult.js:131-141`); 核減原因 — a card `CD9 · 201 限制申報科別`
  with the name and a 二代核減對照示意 label (the one 示意 word kept), or 無適用規則 / 待補模組對照 /
  此筆醫令未核減 with one sentence each (`:35-61`, `:213-232`); 申報欄位比對 — 比對欄位 / 院所申報值 /
  規則要求, one empty row otherwise (`:63-91`); 規則判定路徑 — one card per `Code`, failed codes first,
  only the first expanded, groups as 群組名稱 / 結果 / 略過 / 主設定 (`:93-142`, `:237-244`); 判定依據
  (`LogicExpression`, 規則生效日, `Schema`, `Translator`, 未記錄 when null, `claimResult.js:143-148`);
  the raw JSON (`:162-167`). The drawer is deliberately not the frame's: the comment at
  `ValidationResult.vue:451-452` keeps page-only state in the page (rea-ui › Layout has the owner's
  matching ruling).
- Helpers: `helpers/file.js` — `downloadJson` and `copyText`, domain-free;
  `views/validationResult/ResultOutcomeTag.vue` renders a result as a coloured tag (`bi` icons);
  colours are a scoped `@mixin result-tokens` in `views/validationResult/resultTheme.scss`.
- Tests: `tests/unit/views/validationResult/{ValidationResult,ResultDetailPanel}.test.js`,
  `tests/unit/utils/validationResult/claimResult.test.js`, `tests/unit/helpers/file.test.js` — mode
  order and default, the four-key defaults and refusal, exact match, formatters, statistics, paging,
  drawer rules, the 核減 mapping, first-card expansion, export (55 files / 1174 pass at `8bd3b9f`).

## The shape it assumes, against the kernel
- The demo rows are the kernel's `ClaimResult` field for field, PascalCase kept on purpose
  (`validationResultDemoData.js:1-30`): `Id` `{JobId}_{SeqNo}_{OrderSeqNo}`, `JobId`, `CreatedAt`,
  `HospId`, `HospDataType`, `FeeYm`, `ApplType`, `ApplDate`, `CaseType`, `SeqNo`, `OrderSeqNo`,
  `OrderCode`, `Result` (`POCO/V1/Jobs/ClaimResult.cs:7-74`); `Result` = `ClaimResultDetail` —
  `OrderCodeResult`, `LogicExpression` (e.g. `401&&201`, null on NoRule), `VersionEffectiveDate`,
  `SchemaVersion`, `TranslatorVersion`, `Codes[]` (`:76-109`); a code — `Code`, `Result`, `Groups[]`
  (`:114-131`); a group — `GroupName`, `Result` (`Skipped` when skipped), `Skipped`, `MainResult`
  (null when skipped) (`:136-159`). Results are the strings `Pass` / `Fail` / `NoRule` / `Skipped`
  (`POCO/V1/Enums/ResultEnum.cs:8-30`, string-serialised).
- The 核減 mapping is not the kernel's. `ClaimResult` has no `ErrorCode` and no field evidence
  (`ClaimResult.cs:76-159`); `demoDeductionByCode` holds one entry, 201 → `CD9` 支付標準限制申報科別 with
  the mock-up's sample field 醫令段科別（OrderFuncType） `99` against `DeptCodes：11`
  (`validationResultDemoData.js:83-93`). The code is the kernel's own word — `Rule_201_Main` false →
  Violated → CD9 (`REA_kernel@2704043 docs/codes/201-translator.md:56`); the name and the field are the
  designer's. `buildDeductions` maps every failed code to its entry or to `{ ruleCode }` alone
  (`claimResult.js:127-129`).
- Code names on the cards and in the list are the kernel's labels: 201 限制申報科別, 401 門住診限制
  (`demoRuleCodeNames`, `validationResultDemoData.js:76-80`; `Specification/V1/Codes/V1.0/_201.cs:11`,
  `_401.cs:11`). A real screen would take them from the schema (rule-codes).
- Dates: the demo's `FeeYm` is `2025-12-01` and `ApplDate` `2026-01-13`, shown as `YYYY/MM` and the
  first ten characters (`claimResult.js:57-60`); the kernel's are `DateTime` (`ClaimResult.cs:38,48`),
  so a real response's `T00:00:00` suffix would pass through those two formatters unchanged.
- When a real endpoint exists the ui's axios boundary will camelCase the response (rea-ui › Folders),
  and the demo header says the field access in `utils/validationResult/` changes with it
  (`validationResultDemoData.js:3`).

## Not wired
- No controller returns `ClaimResult` rows (validation-job-api › Read); the tab reads
  `demoClaimResults` only. 核減代碼／中文名稱 and 申報欄位比對 are a requirement sketch awaiting a result
  contract; `ClaimResult` gives 醫令 / Code / Group verdicts only. Since `9266a4b` the screen no longer
  says so itself: this document and the demo data's comments are where that is recorded.
- 醫事類別 options are a constant; a real screen loads `PBA/011|012|013` through the rule editor's
  `fetchOptionsByApi` (`stores/ruleEditor.js:167`). 申報類別 has no option endpoint at all.

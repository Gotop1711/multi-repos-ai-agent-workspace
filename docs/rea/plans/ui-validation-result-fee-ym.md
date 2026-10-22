# rea — ui-validation-result-fee-ym: the 檢核結果 month filter is 費用年月 FEE_YM again

Status: shipped
Writes: REA_UI (develop)
Signed: gotop1711 — 2026-10-22
Shipped: 2026-10-22 — REA_UI@3cb65b7

## Goal
Owner's instruction, 2026-10-22: the required month filter of the 檢核結果 tab, 申報年月 `APPL_DATE`
since `REA_UI@8bd3b9f` (validation-result › Scope form), becomes 費用年月 `FEE_YM`: a month picker
matched against the claim's `FeeYm` year-month, labelled 費用年月 (not the mock-up's 申報年月／費用年月).
`APPL_DATE` stays a shown column and identity field. Everything else on the screen is unchanged.
Cited at `REA_UI@9540926` (`develop` = `origin/develop`).

## Writes
`REA_UI (develop)`. One commit.

## Steps
1. `feat(validation-result): the month filter is 費用年月 FEE_YM` —
   `validationResultDemoData.js:93-101`: `DEFAULT_SCOPE.applYm` → `feeYm: '2025-12'` (the demo rows'
   `FeeYm` month), comment to match. `claimResult.js:72-88`: `filterByScope` reads `scope.feeYm` and
   matches `item.FeeYm.slice(0, 7)`. `ValidationResult.vue`: the field (`:36-48`) is `id="fee-month"`,
   label 費用年月 `FEE_YM`, placeholder 選擇費用年月, `v-model="draft.feeYm"`; `EMPTY_SCOPE` and
   `REQUIRED_FIELDS` (`:530-536`) use `feeYm` / 費用年月; the chip (`:612-614`) reads 費用年月 FEE_YM.
   The drawer's meta line (費用年月) and the identity labels (`FEE_YM`, `APPL_DATE`) already fit.
   Tests: `ValidationResult.test.js` (defaults, chip `費用年月 FEE_YM　2025/12`, 清除 chip `FEE_YM　全部`,
   refusal label), `claimResult.test.js` (`{ feeYm: '2025-12' }` → 4, `'2025-11'` → 0).
2. `npx vitest run`, `npm run lint`; `Shipped:` line.

## Done when
`npm run dev` with `VITE_USE_MOCK=true`: the second field reads 費用年月 FEE_YM with 2025-12, the chip
reads 費用年月 FEE_YM　2025/12, the four demo rows still show; a month of 2026-01 shows none. Tests
pass, lint clean.

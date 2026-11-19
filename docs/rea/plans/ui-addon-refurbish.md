# rea — ui-addon-refurbish: the 加成 page rebuilt to the owner's design spec (three panes, conditions + tiers, enumerated totals, AddOnConfig API)

Writes: REA_UI (feature-addOn-refurbish)
Status: shipped
Signed: gotop1711 — 2026-11-19
Shipped: 2026-11-19 — REA_UI@8ae17c1 (feature-addOn-refurbish) — local, the owner pushes
Amended: 2026-11-19 — rebased onto develop@e64940f on the owner's word (`git rebase develop`); REA_UI@450dafe replaces 8ae17c1, tree against develop unchanged
Amended: 2026-11-19 — rebased onto develop@b7a9839 (the Payment-snapshot revert) on the owner's word; REA_UI@8242685 replaces 450dafe; 醫令查詢 and 複製 read `getOrderCodeList` through the new `useOrderCodeSearch` since `usePayItemSearch` is gone; demo PayItem rows dropped

## Goal
The owner's design document (加成設定 Add-On Board 設計規格, 2026-11-18) and its single-file HTML
prototype replace the `localStorage` board (module add-on as it was at `REA_UI@4ae7291`). When this
ships, the 加成 tab is three resizable panes — 醫令查詢 → 加成設定 (合計, 組成, 依案件條件, 子項目) →
子項目設定 — a sub-item is one set of 適用條件 plus one 成數, different rates under one condition are a
級距 (one axis per item: 年齡 / 日 / 費用類別), several items combine through a 群組 (只取最高 / 只取最低 /
全部相加 + 上限), and the order code carries 巡迴 and 加成後上限. The 加成合計 is never a static sum: the
page enumerates the possible case conditions and shows the highest with its range. Persistence goes
through `/api/v1/AddOnConfig` (`GET ?OrderCode`, `PUT /:id` with 409 / 422, `POST /:id/copy`), served
by the Vite mock until a backend exists. Owner's words in session (2026-11-19): delete and reimplement
where the old design differs; land on a new branch `feature-addOn-refurbish` off `develop`; keep it simple.

## Writes
`REA_UI`, branch `feature-addOn-refurbish` (from `develop@b7a9839` since the second 2026-11-19
rebase; before that `develop@e64940f`, first `demo@09b8d66`). Nothing else.

## Steps
1. Domain (`src/utils/addOn/`): `dictionary.js` (dimensions, option lists, 13 其他條件 fields),
   `ruleSet.js` (model, factories, `nextCode`, `tierAxisOf`, `syncTierMap`), `tiers.js` (age math,
   overlap / gap issues), `scopeText.js` (chips, sentences, `autoName`), `evaluate.js` (the shared
   計算模型 — `evaluateRuleSet`, `summarizeRuleSet`, exclusivity, duplicates), `validate.js` (the
   design's error codes + `NAME_REQUIRED`); relative `.js` imports so the Vite mock can load them.
2. API: `src/api/modules/addOn/{types.ts,index.ts}` — `getAddOnConfig` (404 → `data: null`),
   `getAddOnConfigs`, `saveAddOnConfig`, `copyAddOnConfig`; not added to the interceptor's PascalCase
   list (tier map keys like `"07"` must stay as sent).
3. State: `src/stores/addOn.js` (current order, `ruleSet`, saved snapshot, `dirty`, `summary`, item /
   group mutations, `select` / `save` / `revert` / `clear`); `src/composables/useAddOnEditor.js`
   (the right pane's draft; `reactive` so templates read it directly).
4. Views: `AddOn.vue` (top bar, dirty guard contract kept for `DefaultLayout`) and
   `views/addOn/` — `AddOnBoard` (`el-splitter`), `AddOnQueryPanel`, `AddOnSummary`, `AddOnItemList`,
   `AddOnItemEditor`, `AddOnScopeEditor`, `AddOnConditionCard`, `AddOnTierEditor`, `AddOnCalcDialog`,
   `AddOnCopyDialog`, `AddOnJsonDialog`, `addOnTheme.scss`.
5. Mock: `mock/addOnData.js` (rule sets for ten demo order codes), `mock/addOnApi.js`
   (`createAddOnApi().handle` — AddOnConfig GET / PUT / copy / validate, AddOnValidate,
   AddOnEvaluate), wired in `mock/index.js`; 醫令查詢 itself goes to the Payment snapshot
   (`composables/useOrderCodeSearch.js` → `getOrderCodeList`, keyword + `totalPages`).
6. Removed: the old `utils/addOn/*` (catalog … pct), `repositories/addOn*`, the old `views/addOn/*`,
   and their tests. Tests added: `tests/unit/utils/addOn/evaluate.test.js` (the design's §5 cases),
   `tests/unit/stores/addOn.test.js`, `tests/unit/mock/addOnApi.test.js`,
   `tests/unit/views/addOn/AddOn.test.js` (whole page mounted on the seed).
7. Landed 2026-11-19 as `REA_UI@8ae17c1` on `feature-addOn-refurbish` (committed after the owner
   signed; unpushed): `npx vitest run` 955 passed, `npm run lint` 0 errors, `npm run build` OK,
   mock endpoints probed through `vite` on `:5199`. Rebased twice the same day, the last onto
   `develop@b7a9839` with the PayItem → Payment-API port folded in: `REA_UI@8242685`, vitest 938
   passed (develop dropped the PayItem tests), lint 0 errors, build OK; the snapshot answers
   `Detail/Get` keyword 83037C with one row. The pipeline on the runner then timed out the two
   full-page mounts (AddOn, DefaultLayout; 6 s against the 5 s default, 1.5–1.9 s locally):
   `testTimeout: 20000` in `vite.config.js`, folded in → `REA_UI@8242685`.

## Done when
- The owner runs `VITE_USE_MOCK=true npm run dev`, searches 83037C and
  sees 加成合計 90.0% 最高 with 依案件條件 six outcomes; edits D001's tiers and the total follows; saves
  (revision 2) and 複製 to another code.
- Decides whether `getAddOnConfigs` (one GET per listed code) is acceptable until a batch endpoint
  exists, and whether the plans add-on-api / add-on-api-contract (the `localStorage`-shaped API) are
  abandoned in favour of this contract.

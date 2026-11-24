# rea / add-on

The 加成 (add-on) tab: for one order code, a rule set of surcharge sub-items — each one set of 適用條件
plus one 成數 — combined by groups into one total, persisted through `/api/v1/AddOnConfig`. Rebuilt
2026-11-19 to the owner's design document (plan ui-addon-refurbish, verified 2026-11-24, then removed); cited at `REA_UI@8242685`
(`feature-addOn-refurbish` over `develop@b7a9839`, merged as `develop@8a4c23e`; paths under `src/`; the order-code search re-pointed at `develop@bd068c8`). No kernel endpoint
exists yet (`REA_kernel@880ea6f`, `grep -ri addon` empty): outside `VITE_USE_MOCK=true` every call
404s and the page shows an empty rule set per code.

## The page
Three resizable panes (`views/addOn/AddOnBoard.vue`, `el-splitter`, Element Plus 2.11.2):
- **醫令查詢** (`AddOnQueryPanel.vue:95,109` at `@bd068c8`): keyword → `usePayItemSearch({ pageSize: 9 })`
  (the kernel's `GET /api/v1/PayItem`, payitem-api › The ui's reading; `AddOnCopyDialog.vue:136` the
  same at `pageSize` 10 — `useOrderCodeSearch` over the snapshot lasted `8242685`–`e244b5b`); each page then asks `getAddOnConfigs` for 「已設定 N 項」; a row click loads the code (dirty guard first).
- **加成設定** (`AddOnSummary.vue`, `AddOnItemList.vue`): 加成合計 = the highest of the enumerated case
  conditions with 「最高」 and the range, 巡迴 / 上限 inputs, 組成 (each group's value + ungrouped
  items), 依案件條件 (one chip per distinct total); below, group bands (計算方式, 條件擇一, 上限,
  設定 / 解散) and sub-item cards (code, name, rate or `60.0%／20.0%`, condition chips, a
  「設為只取最高」 hint for two items with identical conditions).
- **子項目設定** (`AddOnItemEditor.vue`): 名稱 (auto-named from the conditions until edited) →
  適用條件 (`AddOnScopeEditor.vue`, one card per used dimension, `AddOnConditionCard.vue` per 其他條件,
  one 「新增條件」 select) → 成數 (a number, or the read-only tier table when a tier axis exists).
  `AddOnTierEditor.vue` edits age tiers or the 日 / 費用 value→rate map. Tier ids are never shown.
- Dialogs: `AddOnCalcDialog` (group: name, op, cap, members), `AddOnCopyDialog` (clone / attach,
  覆蓋 / 併入 / 略過, suffix names; disabled until the rule set is saved), `AddOnJsonDialog`.
- `views/AddOn.vue` is the tab shell: top bar (診療項目, 規則生效, 已儲存 / 尚未儲存, 共用 N 個醫令,
  取消 / 清空 / 複製… / JSON / 儲存), creates the editor (`provide`) and, since `REA_UI@9e92dba`
  (`feature-layout-routing-refactor`, plan ui-layout-routing), guards leaving the page itself:
  `onBeforeRouteLeave(() => editor.confirmDiscard())` (`AddOn.vue:171`) — the `dirty-change` emit and
  the exposed `discardBoardChanges` the layout used until `bd068c8` are gone.

## State and domain
- `stores/addOn.js`: `order` (the `OrderCodeListItem` row), `ruleSet`, the saved snapshot (`dirty` is a JSON
  compare), `summary` (`summarizeRuleSet`), and the mutations — `upsertItem` assigns the code
  (`nextCode`: category letter + three digits) and `sortOrder`; `saveGroup` / `dissolveGroup` /
  `mergeAsMax`; `save` validates first, then `PUT`; 409 is returned as `{ conflict }` and the top bar
  offers a reload. `composables/useAddOnEditor.js` holds the draft (`reactive`), auto-naming,
  dimension / condition / tier edits, `apply` (name required, unique per code) and `confirmDiscard`.
- `utils/addOn/` is pure and shared with the mock: `dictionary.js` (CATEGORIES A–E, DAY / VISIT /
  FEE (= `PayItem.CureFeeType`) / SPECIALTY options, `DIMENSIONS`, the 13 `ADVANCED_FIELDS` with their
  option lists), `ruleSet.js` (factories, `CODE_PATTERN /^[A-E]\d{3}$/`, `clampPercent` 0–999 one
  decimal, `tierAxisOf`, `cloneRuleSetFor`), `tiers.js` (months, `ageTierText`, `ageTierIssues`
  overlap / gap), `scopeText.js` (`scopeChips`, `conditionSentence`, `autoName`), `validate.js`
  (`TIER_OVERLAP` error, `TIER_GAP` warning, `TIER_AXIS_CONFLICT`, `RATE_RANGE`, `RATE_PRECISION`,
  `CODE_FORMAT`, `CODE_CONFLICT`, `GROUP_OP_INVALID`, `GROUP_NOT_FOUND`, `NAME_REQUIRED`).
- **The 計算模型** (`evaluate.js`, the design's §5): every set dimension must match (empty = any;
  regions match `region` or `hospitalId`); a tiered item takes the first matching tier or does not
  apply; group members combine by `op` then `cap` (999 = none); ungrouped items add; `addOnTotal` =
  Σ groups; `final` = min(total + tour, capAfter > 0 ? capAfter : ∞). `summarizeRuleSet` enumerates
  one sample per set value plus 「none of them」 per field (≤ 360 combos) and reports max / min /
  outcomes / per-group maxima. Verified cases: 83037C 90 / 50 / 30, 81017C 30, 02013B 210, P8447C
  30 / 20 / 0, 92207B 30 → 20, 00218B 15 + 5 (`tests/unit/utils/addOn/evaluate.test.js`).

## The document (= the API payload, camelCase)
`{ id, orderCode, orderCodes[], effectiveFrom, effectiveEnd, revision, totalSetting { tourPercent,
capAfterPercent }, groups[{ id, name, op: max|min|sum, cap }], items[] }`; an item is `{ id, code,
category, name, groupId|null, sortOrder, percent, tierAxis: age|day|fee|null, scope { day[], time
{ from, to, crossDay }|null, regions[], visit[], fee[], spec[], adv[] }, dayTiers?, feeTiers? }`
(`api/modules/addOn/types.ts`). `dayTiers` / `feeTiers` are `{ value: percent }` maps — values not
listed do not apply; an age condition in `adv` carries `tiers[{ tierId, opMin, min, opMax, max,
unit, percent }]`. The AddOn paths are deliberately outside `interceptors.js`'s PascalCase list, so
the body is sent as is; the response camelize pass is the identity on these keys.

## API and mock
`GET /api/v1/AddOnConfig?OrderCode=` (404 → `getAddOnConfig` returns `data: null`), `PUT
/api/v1/AddOnConfig/:id` (id = the stored id or, for a new set, the order code; stale `revision` →
409, `validateRuleSet` failure → 422 with `errors`; success bumps `revision`), `POST
/api/v1/AddOnConfig/:id/copy` `{ targetOrderCodes, mode: clone|attach, options { handling,
suffixNames } }` → `{ copied, skipped }`; the mock also answers `POST /api/v1/AddOnValidate` and
`/api/v1/AddOnEvaluate` `{ orderCode, case }` (`mock/addOnApi.js`, `createAddOnApi`, in-memory,
seeded by `mock/addOnData.js` — rule sets for ten real order codes, `mock/index.js`). The seeds'
rates are illustrative, marked 示範值 in their notes. The mock does not serve 醫令查詢: under
`VITE_USE_MOCK=true` too, `/api/v1/Payment/` goes through the vite proxy to the snapshot, which has
the seed codes (83037C checked 2026-11-19).

## Known limits
`getAddOnConfigs` issues one GET per listed code (9 per query page, 10 per copy page) — a batch
route is a backend decision. The 其他條件 option lists are compiled-in copies, not the kernel's
`options` endpoints, and three of the four table-backed ones are short of the kernel's lists
(`REA_UI@f07ae93 src/utils/addOn/dictionary.js` against `REA_kernel@623250f docs/codes/101.md`, no
extra code anywhere): 就醫科別 34 of 50 (`:85-93` / `L660-714`, the kernel's own source being
`PXXT_CODE` `PXX/997`, `…/Codes/V1.0/_101.cs:855-858`) — 內分泌科 `AG`, 感染科 `AH`, 胸腔暨重症加護 `AJ`,
老人醫學科 `AK`, 脊椎骨科 `HA` and eleven more cannot be picked there; `REA_UI@d6c9f9c`
(`feature-addOn-extra`, not yet on `develop`) has all 50, same labels and order (`dictionary.js:86-100`),
held to the rule editor's list by `tests/unit/utils/addOn/dictionary.test.js` (plan
ui-addon-department-options);
醫令類別 16 of 22 (`:72-79` / `L160`; `E`, `F`, `G`, `H`, `Y`, `Z` absent); 處方調劑方式 9 of 15 (`:80-84` /
`L207`; `A`–`F` absent, `6`, `8`, `G` with shortened labels); 層級別 4 of 4 (`:49` / `L97`).
The evaluator, and so 加成小計 and its case list, reads of the 其他條件 only 年齡 and 就醫科別
(`evaluate.js:69-86` at `@f07ae93`): a 層級別, 案件分類 or other condition never restricts a case, so two
sub-items that differ only by 層級別 both count — a colleague's 00105B rule set reads 加成小計 87.0%
最高, A001 17 (醫學中心／區域醫院) + A003 40 (地區醫院) + D001 20 + E001 10, where no case passes 70
(`rea-ui/sources/2026-11-24-addon-00105b-rule-set.png.p1.jpg@1153ab78b298`, reproduced by
`summarizeRuleSet`; plan ui-addon-level-evaluation). The summary's case list is cut, not widened, past
360 combinations: later fields lose samples (`:263-269`). And `canCoexist` compares two 就醫科別 lists without
their `op` (`:379-390`), so an 包含 list and a 不包含 list of the same 科別 read as able to co-exist
and two disjoint ones as exclusive. Ruling (owner, 2026-11-20): the old plans add-on-api and add-on-api-contract,
written for the retired `localStorage` document, are abandoned; a backend for 加成 starts from the
contract above (`git log` keeps both plans).

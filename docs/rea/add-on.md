# rea / add-on

The 加成 (add-on) tab: for one order code, a rule set of surcharge sub-items — each one set of 適用條件
plus one 成數 — combined by groups into one total, persisted through `/api/v1/AddOnConfig`. Rebuilt
2026-11-19 to the owner's design document (plan ui-addon-refurbish, verified 2026-11-24, then removed); cited at `REA_UI@8242685`
(`feature-addOn-refurbish` over `develop@b7a9839`, merged as `develop@8a4c23e`; paths under `src/`; the order-code search re-pointed at `develop@bd068c8`). No kernel endpoint
exists yet on any branch (`REA_kernel` fetched 2026-11-25 — `demo@623250f`, `develop@200cb47`, the
`demo-*` branches; `git log --all -- '*AddOn*'` empty): outside `VITE_USE_MOCK=true` every call 404s
and the page shows an empty rule set per code. The architect's contract for one: › The kernel contract.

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
At `REA_UI@2843adf` (`develop`; `api/modules/addOn/types.ts:4-93`, last changed `5e23e52`):
`{ id, orderCode, orderCodes[], effectiveFrom, effectiveEnd, revision, totalSetting { tourPercent,
capAfterPercent, subtotalPercent }, groups[{ id, name, op: max|min|sum, cap }], items[] }`; an item
is `{ id, code, category, name, groupId|null, standalone?, sortOrder, percent, tierAxis:
age|day|fee|null, qualifiers[{ id, scope }], scope?, dayTiers?, feeTiers? }`, a scope `{ day[], time
{ from, to, crossDay }|null, regions[], visit[], fee[], spec[], bed[], adv[] }`. A scope's dimensions
all apply; an item applies when any of its qualifiers does; a lone `scope` is older data, read as one
qualifier (`utils/addOn/ruleSet.js:43-56`); `standalone` counts a grouped item once more on its own;
`subtotalPercent` multiplies the combined total, 100 = none (`types.ts:56-90`). `dayTiers` /
`feeTiers` are `{ value: percent }` maps — values not listed do not apply; an age condition in `adv`
carries `tiers[{ tierId, opMin, min, opMax, max, unit, percent }]`. The AddOn paths are deliberately
outside `interceptors.js`'s PascalCase list (`:14-15`), so the body is sent as is; the response
camelize pass is the identity on these keys (plan ui-addon-kernel-api changes both).

## API and mock
At `REA_UI@11ce8e0` (`feature-addOn-extra`, plan ui-addon-kernel-api, 2026-11-25) the page speaks the
architect's contract (› The kernel contract): `GET /api/v1/AddOnConfig/{OrderCode}/Current` (404 →
`getAddOnConfig` returns `data: null`, `api/modules/addOn/index.ts:13-25`), `POST /api/v1/AddOnConfig`
with `[ruleSet]`, the answer's first element becoming the store's rule set (`index.ts:37-43`; stale
`revision` → 409, failed check → 400). The kernel's `ApiErrorResponse` has no `message`, so
`formatErrorResponseV1` falls back to `errors[0].message`, then `title` (`api/request.js:98-106`; for
every endpoint, a framework `ProblemDetails` now shows its `title`). `AddOnConfig` is a kernel path for
the PascalCase pass (`api/interceptors.js:14-16`) with one exception: the keys of `dayTiers` go verbatim
(`:19-21,26`; `caseTransform.js:39-60,78-79`; the ruling, › The kernel contract). The 複製… button is
hidden (`views/AddOn.vue:62,111`, `copyEnabled = false`: no `/copy` this phase); `copyAddOnConfig`
(`index.ts:45-50`) and `AddOnCopyDialog` stay, unreachable. `AddOnRuleSet` carries the server's
`createdAt` / `updatedAt` (`types.ts:83-85`). After a save the end date reads 「… 至 -」: no
`effectiveEnd` comes back (F7, next phase).

The mock (`mock/addOnApi.js`, `createAddOnApi`, in-memory, seeded by `mock/addOnData.js` — rule sets
for ten real order codes, rates illustrative, marked 示範值) answers the same: `/Current` (`:72-75`); the
batch `POST` (`:77-106`: an empty or invalid batch → 400 「加成設定未通過檢查」 with `{ code, path,
message }` errors, a stale `revision` → 409 「加成設定版本衝突」, success stores `id ?? orderCode`,
`revision + 1`, `createdAt` / `updatedAt`, drops `effectiveEnd`, answers the array in order); errors as
`{ traceId, status, title, errors }` (`:9-11`). `mock/index.js:233-236` camelizes the body first, as the
RuleSet route does. It keeps `POST …/{id}/copy`, `…/{id}/validate`, `/api/v1/AddOnValidate` and
`/api/v1/AddOnEvaluate` `{ orderCode, case }`. 醫令查詢 under the mock reads `mock/payItemData.js`
(rea-ui › Run / test).

## The kernel contract (specified 2026-11-25, not built)
The system architect's three pages (owner, 2026-11-25): `sources/2026-11-25-addon-config-spec.md.md@6bd4e8c34496`
(O), `sources/2026-11-25-addon-config-backend-api-spec.md.md@3730a0ecfd9c` (B),
`sources/2026-11-25-addon-config-frontend-spec.md.md@6af96dc9d563` (F); a
reference until the kernel's code exists, which goes on the kernel's `demo` (owner, 2026-11-25).
Five endpoints, bare PascalCase JSON, nulls not output, `DateOnly` dates, timestamps +08:00, no auth
(B L15-27):
- `POST /api/v1/AddOnConfig` — an array of sets (≤ 100, all or nothing; the ui sends one); `Id` null
  and `Revision` 0 for a new set; answers the saved current versions in request order: `Id` (=
  `OrderCode` when new), `Revision + 1`, `CreatedAt`, `UpdatedAt`, no `EffectiveEnd` (B L33-109).
  An unknown key at any depth → 400; `EffectiveEnd` / `CreatedAt` / `UpdatedAt` are taken and
  ignored (B L53-55). The ui's keys and the ten mock sets' keys all appear in B's types (L215-232).
- `GET …/{OrderCode}/Current` — the editor's load, any shared code, 404 = not set;
  `GET …/{OrderCode}/Effective?EffectiveDate=` — point-in-time, for later evaluation; `GET
  /api/v1/AddOnConfig` — OData over every version ($top 50 by default, ≤ 200); `GET …/{Id}/Revisions`
  — one snapshot per successful save, newest first, `[]` when none (B L140-213).
- Versions keyed `{Id, EffectiveFrom}`: the same start date overwrites (keeps `CreatedAt`), a later one
  closes the current version the day before, an earlier one → 400; a stale `Revision` → 409; an order
  code already in another current set → 400 (B L124-132, O L70-84). The ui never edits the start date
  (O L41), so each save overwrites.
- Errors 400 / 404 / 409 are `ApiErrorResponse { TraceId, Status, Title, Errors[{ Code, Name, Path,
  Message }] }`; a body the JSON layer rejects stays a `ValidationProblemDetails` (B L255-274). Not
  this phase: copy, validate, evaluate, restore, who saved (O L36-44).
- Storage as B writes it: `add_on_configs` and `add_on_config_revisions` in one transaction through
  `ClaimValidatorDbContext`, 「比照 RuleSet」 (B L278-301, L326). The two kernel branches store RuleSet
  differently: `demo@623250f` through EF, `Logic` a JSON string
  (`src/Model/NHI.Model.ClaimValidator/Context/ClaimValidatorDbContext.cs:40-46`); `develop@200cb47`,
  since `1041c01` (merged `ee82c8f`, 2026-11-20), through the MongoDB driver —
  `Context/ClaimValidatorMongoDb.cs`, `Logic` a BSON document, `DateOnly` an ISO string, a driver
  transaction; its EF context keeps `ValidationJobs` / `ClaimResults` only (`ClaimValidatorDbContext.cs:13-14`;
  `README.md:122-147`).
- On the wire, once the ui's pass covers the path: every key's first letter upper-cased, `params` keys
  (`levelOptions` → `LevelOptions`) included, and `field` values (`level` → `Level`, as B L81); other
  values untouched (`api/caseTransform.js:38-54`). Lossless back (ten of ten mock sets identical, script
  check 2026-11-25). Ruling (owner, 2026-11-25): the keys of `dayTiers` go verbatim (`weekend`, the
  `Day` value they price; B L13 stores keys as received), the ui's one exception, so a kernel 試算
  looking a day up by exact key finds it. The exception goes once that 試算 exists and compares ignoring
  case: plan ui-addon-daytiers-case. Shipped 2026-11-25, `REA_UI@9c880c7` (› API and mock).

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

# rea — ui-payitem-api: the ui reads 支付標準 from the kernel's `GET /api/v1/PayItem`

Status: verified
Writes: REA_UI (develop)
Signed: gotop1711 — 2026-11-05
Shipped: 2026-11-05 — REA_UI@0749173, c6b60b6, a208dca, 73104a0, 5b288a7, 8bab437, 6503895 (`develop`, pushed by the owner the same day; one commit per step 1–7, the old client deleted in step 5 with its last reader)
Verified: gotop1711 — 2026-11-13

## Goal
`REA_UI` answers every 支付標準 need — the order-code dropdown, 查詢 on the Payment and 加成 tabs, 進階查詢,
複製規則 and 詳細資料 — from the kernel's `GET /api/v1/PayItem` (payitem-api; `REA_kernel@a7500b8`,
`demo`, MR !54 of 2026-11-04) and carries no Payment route of its own. Why: the ui still sends
`POST /api/v1/Payment/Item/Get` and `/Detail/Get` (`REA_UI@4ae7291 src/api/modules/payment/index.ts:19,29`),
the stopped Azure host's contract, which no kernel answers; the frozen snapshot that stands in for it
(`frontend.conf:13-21`, `vite.config.js:39-45`, `.env.development:5-6`) is a stop-gap the owner
replaced in principle by plan nhia-vm-ui-routing. The kernel endpoint is a bare array of PascalCase
`PayItem` rows, 50 by default, `$top` ≤ 200, `$count` refused, no rule dates (payitem-api › gaps),
so three things in the ui cannot be adapted and are rebuilt: the preload of all 8,686 codes
(`src/stores/payment.js:48-80`) with local filtering (`src/components/common/OrderCodes.vue:66-69,103-110`);
the page envelope `totalRecords` → pagination (`Payment.vue:813`, `AddOn.vue:624`,
`payment/AdvancedSearchDialog.vue:450`, `payment/CopyRuleDialog.vue:454`); and the rule-date columns and
history sub-rows (`Payment.vue:217-235,800-812`, `AddOn.vue:611-623`), whose facts are now `RuleSet` rows.

One kernel request rides along, as text, not work (the kernel is read-only): allow `$count=true` on
`PayItem` so pages can be numbered again — which means registering an EDM model, since without one
`$count` cannot carry a total (payitem-api › The endpoint). Rule dates are ruling A: the row has none
(`PayItem.cs:3-99`), and the kernel team's spec records why they chose not to join them
(`docs/rea/rea-kernel/sources/2026-11-05-payitem-api-spec.md.md@b32cc0ed6145` L42, L301 — a reference,
not a law; the source governs). Plan payment-local (a compiled-in data set) was abandoned on 2026-11-05 as
superseded by this plan.

**Served where:** the customer's intranet demo site only (owner's swagger, 2026-11-04); the dev host
`210.59.250.145:8080` is `develop` and answers `404`. The ui work therefore runs on the dev mock, and
the live checks of Done-when are the owner's, on that site.

## Writes
`REA_UI (develop)` only. Nothing in `REA_kernel` (read-only; the two asks above are requests) and nothing
in `REA_PROTO_PAYMENT_SNAPSHOT` (it stays the reference of what the old host answered).

## Rulings — the owner, 2026-11-05, in session
- **A — rule dates on the two tables: from `RuleSet`, one call per page.** The 規則生效起日 / 訖日
  columns and the history sub-rows (`Payment.vue:217-235`, `AddOn.vue:226-237`) have no source in
  `PayItem` (`PayItem.cs:3-99`): `PayStartDate` / `PayEndDate` are the old `startDate` / `endDate`,
  the 支付標準 item's own period shown in 詳細資料 as 診療項實施日期起訖 (`DetailDialog.vue:19-25`;
  `REA_PROTO_BE@ba161ff Services/PaymentService.cs:217-218` vs `:231-232`) — checked at the owner's
  request, not the same thing. After each page of `PayItem` rows, one `getRuleSetList({ filter:
  "OrderCode in ('…')", orderBy: 'OrderCode,RuleStartDate desc' })` for the page's codes
  (`src/api/modules/rules/index.ts:160-188`; `RuleSet` has no page size, so every version of every
  listed code comes back — payitem-api › The row), folded into `ruleStartDate` / `ruleEndDate` /
  `ruleDateHistory` per code, newest first, blank when none. Two visible changes: a code without a
  rule shows `-` in both columns (the old `0001-01-01` → `00/01/01`), and a current rule, whose
  `RuleEndDate` the kernel omits, shows `-` as 訖日 (the old `9999-12-31` → `999/12/31`);
  `formatRuleDate` (`src/helpers/date.js:42-53`) already does both and is left alone. Declined: drop
  the columns; ask the kernel team for rule dates on `PayItem` (another store, another lifetime; their
  spec records why they did not join them, L42).
- **B — total count: prev/next on `hasNext`.** Request `$top = pageSize + 1`, keep the extra row as
  `hasNext`, show prev/next paging (Element Plus pagination without `:total`); the `$count` request
  in the Goal (an EDM, not a flag) is the way back to numbered pages. Declined: counting by a second
  `$select=OrderCode` page-through (up to 44 calls for an empty filter); waiting for `$count`.
- **C — one composable** `usePayItemSearch` for the four views (Style below). Declined: four thin
  call sites over the same utils.
- **Smoke test: replace the probe, accept red.** `GET …/api/v1/PayItem?$top=1` expecting `200`; red
  until the kernel's `develop` serves it (step 6). Declined: remove the probe; keep the old `POST`.
- **Plan payment-local: abandoned 2026-11-05** — superseded by this plan; `plan done` on the owner's word.

## Steps
1. **Shared OData helper, one commit.** `src/api/odata.ts`: `escapeODataString` (double `'`),
   `buildODataQuery({ filter, orderBy, top, skip, select })` → the `$`-keyed record, `unwrapOData`
   — extracted from `src/api/modules/rules/index.ts:45-59,160-188` and
   `src/api/modules/validationJob/index.ts:38-60`, both rewritten to call it; behaviour unchanged,
   `tests/unit/api/modules/rules.test.js` and `validationJob.test.js` stay green;
   `tests/unit/api/odata.test.js` covers the helper.
2. **The client, one commit.** `src/api/modules/payItem/index.ts` — `getPayItems(params)` →
   `request.Get('/api/v1/PayItem', buildODataQuery(params))`, returning `ApiResponse<PayItem[]>` through
   `unwrapOData` (a bare array is already `{ result: true, data }`, `src/api/request.js:52-78,113-120`);
   `types.ts` — `PayItem` as the ui sees it after `camelizeResponse` (`orderCode`, `payStartDate`,
   `payEndDate`, `nameZh_tw`, `nameEn_us`, `note`, `payPrice?`, `payPriceOld?`, `documentNo?`,
   `annType?`, `annTypeLabel?`, `chapterCode?`, `treatType?`, `treatTypeLabel?`, `cureFeeType?`,
   `cureFeeTypeLabel?`, `cntType?`, `cntTypeLabel?`, `isInspPartExcluded`), every optional key `?`
   because the kernel omits nulls. `src/api/modules/payment/` is deleted with its test.
   `KERNEL_API_PATTERN` (`src/api/interceptors.js:14`) gains `PayItem` so the comment stays true (a
   `GET` has no body to pascalize). `tests/unit/api/modules/payItem.test.js`: the URL, the `$` keys,
   escaping, unwrap, `showGlobalLoading: false` for the dropdown call.
3. **Pure domain code, one commit.** `src/utils/payment/payItemQuery.js` —
   `buildDropdownFilter(keyword)` → `contains(OrderCode,'k') or contains(NameZh_tw,'k')`;
   `buildSearchFilter({ itemCodes, keyword, nameZh, nameEn, note })` → `OrderCode in ('a','b')` (the
   kernel team's documented form, payitem-api › The endpoint),
   `keyword` as `contains` over `OrderCode`, `NameZh_tw`, `NameEn_us`, `Note`, the three named fields as
   `contains` on their own, joined with `and`, empty parts dropped (payitem-api › gaps 3–4).
   `src/utils/payment/payItemRow.js` — `toPaymentRow(payItem)` → the field names the templates already
   read: `itemCode ← orderCode`, `startDate ← payStartDate`, `endDate ← payEndDate`, `nameZh ← nameZh_tw`,
   `nameEn ← nameEn_us`, `note`, `chapter ← chapterCode`, `itemCategory ← treatTypeLabel`,
   `itemFeeCategory ← cureFeeTypeLabel`, `itemLevel ← cntTypeLabel`, `feePoint ← payPrice`,
   `originalFeePoint ← payPriceOld`, `documentCode ← documentNo`, `announceType ← annTypeLabel`,
   `isCheckFeeExcluded ← isInspPartExcluded`, `''` / `0` / `false` for an omitted key, and
   `id ← orderCode` — the two tables key rows by `id` and nest history rows under them
   (`Payment.vue:178-181`, `AddOn.vue:180-183` `row-key="id"`, `:tree-props`), and the row has no
   `Id` (`PayItem.cs:3-99`; intended, spec L300). `foldRuleSets(rows, ruleSets)` (ruling A) → `ruleStartDate`,
   `ruleEndDate`, `ruleDateHistory`, each history row keyed `${orderCode}-${n}` as the old host
   keyed them (`REA_PROTO_BE@ba161ff Services/PaymentService.cs:260-266`).
   Tests `tests/unit/utils/payment/payItemQuery.test.js`, `payItemRow.test.js` (escaping, empty
   criteria, omitted keys, the fold).
4. **The dropdown, one commit.** `src/stores/payment.js` loses `preloadAllOrderCodeItems`,
   `orderCodeItemsAllLoaded`, `orderCodeFullLoadFailed`, `orderCodeAllItemsPromise`,
   `orderCodeOptions`; `fetchOrderCodeItems({ keyword })` calls `getPayItems({ filter:
   buildDropdownFilter(keyword), select: 'OrderCode,NameZh_tw', orderBy: 'OrderCode', top: 50 })` and
   maps to `{ id, text: '${orderCode}-${nameZh_tw}' }`. If nothing else then reads the store, it goes
   and the component calls the api module. `OrderCodes.vue` keeps the 300 ms debounce, the two-character
   minimum and the stale-request guard (`:80-81,119-131`), drops `isAllOptionsLoaded`,
   `applyLocalFilter`, the `options` watch and the `onMounted` preload (`:66-72,103-110,137-144,193-207`).
   Its test, if any, follows.
5. **Paged search, one commit (ruling C).** `src/composables/usePayItemSearch.js` —
   `{ rows, hasNext, currentPage, pageSize, loading, search(criteria), goTo(page) }`: builds the
   filter, calls `getPayItems({ filter, orderBy: 'OrderCode', top: pageSize + 1, skip })`, maps rows,
   folds `RuleSet` dates (ruling A), sets `hasNext`; failure → empty rows and the view's existing
   `ElMessage`. `Payment.vue:786-823` and `AddOn.vue:597-634` (`fetchOrderCodeListData`),
   `AdvancedSearchDialog.vue:410-457` and `CopyRuleDialog.vue:416-467` (`fetchSearchResults`) become
   calls into it; their templates' `el-pagination` drop `:total` for prev/next on `hasNext`
   (ruling B); `DetailDialog.vue` is untouched (the row adapter feeds it). The history sub-row
   normalisation (`Payment.vue:800-812` ≡ `AddOn.vue:611-623`) moves into `foldRuleSets`.
   `tests/unit/composables/usePayItemSearch.test.js` with the api modules mocked, as
   `tests/unit/api/modules/*.test.js` mock `request` today.
6. **Routing and CI, one commit.** Delete the `/api/v1/Payment/` location (`frontend.conf:7-21`), the
   Vite proxy entry (`vite.config.js:39-45`) and `VITE_DEV_PAYMENT_PROXY_TARGET` (`.env.development:5-6`)
   — `/api/v1/PayItem` already falls under the generic `/api/` routes (`frontend.conf:25-30`,
   `vite.config.js:46-50`). `.gitlab-ci.yml:136-144`: the smoke test's `POST …/Payment/Item/Get = 200`
   becomes `GET …/api/v1/PayItem?$top=1` expecting `200` — **404, so red, until `develop` serves it**
   (owner's ruling above). ui-deployment and bff follow after shipping.
7. **Dev mock, one commit.** `mock/index.js` gains `GET /api/v1/PayItem` over a 60-row fixture
   (`mock/payItemData.js`, the kernel test factory's shape) honouring `$filter` `contains` / `in` /
   `and` / `or` on the five string fields, `$orderby OrderCode [desc]`, `$top` (≤ 200), `$skip`,
   `$select`, 50 rows by default — enough for `npm run dev` with `VITE_USE_MOCK=true` before the kernel
   reaches the dev host. `tests/unit/mock/payItem.test.js`.
8. After shipping, the docs: rea-ui (Run / test, Entry points, Deployment, Folders), ui-deployment
   (routes, pipeline), bff (the four endpoints list), add-on (the selected Payment row), payitem-api
   (the ui's reading); `plan done rea payment-local` on the owner's word.

## Style — the owner's standing instruction (2026-11-04)
The implementation conforms to `REA_UI`'s own structure and reads like the code beside it; it is as
simple as the contract allows; DRY, YAGNI and single responsibility decide every split.
- **Structure** (rea-ui › Folders, Entry points): transport only in `src/api/modules/<name>/index.ts`
  + `types.ts`, returning `ApiResponse<T>` through `request.Get` as `rules/index.ts:160-188` does; pure
  domain code in `src/utils/payment/` — no Vue, no axios; paging state in a composable, layout and
  events in the views; tests mirror the source path under `tests/unit/`; `npm run lint` (`eslint ./src`,
  `max-len` 100) clean; comments in the codebase's Chinese register, never naming the prototype
  (ruling of 2026-10-20, rea-ui › Integration); no new dependency.
- **DRY**: one OData helper for three modules (step 1); one filter builder and one row adapter for
  every caller (step 3); the four near-identical fetch functions become one composable (step 5).
- **YAGNI**: only the query options the ui sends; no generic OData client, no cache, no feature flag
  (the snapshot route is deleted, not switched); the preload / local-filter machinery is removed, not
  adapted; no field the templates do not read is mapped; store state nobody reads goes.
- **Single responsibility**: api module = the HTTP shape of one endpoint; `payItemQuery.js` = filter
  text from form values; `payItemRow.js` = kernel row → table row; composable = paging; views = UI.

## Done when
On the dev mock (`npm run dev`, `VITE_USE_MOCK=true`) and, by the owner, on the intranet demo site:
the dropdown shows matches after two typed characters and no request for the whole list is made; 查詢
with chosen codes lists them with rule dates per ruling A; 詳細資料 shows chapter, dates, names, note,
the three labels, points, 公文文號, 公告類別 and the exclusion flag from the row; 進階查詢 and 複製規則
search by keyword / name / note and page prev/next; the 加成 tab selects a row. No request leaves for
`ondigitalocean.app`; `git grep -n 'Payment/' -- src mock frontend.conf vite.config.js .env.development
.gitlab-ci.yml` finds nothing; `git grep -c "contains(" src` hits only `payItemQuery.js`; the diff
touches no file outside the Payment feature except the two OData extractions of step 1. `npm run lint`,
`npx vitest run`, `npm run build` green. Checked here before `Shipped:`: `buildSearchFilter` for the
captured request (`…detail-get-request-payload.json.md@8ab75bf25fb2`) is `OrderCode in ('01116B')`, and
`toPaymentRow` of a hand-made `PayItem` for `01116B` equals the captured row's non-rule fields
(`…detail-get-response.json.md@ad02e1bca5e4`).

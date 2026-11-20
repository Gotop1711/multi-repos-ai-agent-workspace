# rea / payitem-api

The kernel's 支付標準 lookup: `GET /api/v1/PayItem`, one read-only OData endpoint over Oracle
`MHCT_PAYITEMS` left-joined to `MHCT_PAYMENT`. Cited at `REA_kernel@a7500b8` (`demo`), paths under
`src/`. Landed on `demo` by MR !54 on 2026-11-04 from `origin/demo-feature-PayItemQueryAPI` — three
commits, `53a4a58` (the API), `41d6247` (Oracle 19c), `93b55ca` (UTC+8 for Linux containers); the
squash `ecda604` silently kept the Windows time-zone id and `a7895fd` (MR, merge `1c7892d`) restored
the fix, so compare blobs, not messages — the branch tip `d8c162c` and `demo` hold identical PayItem
files. **Not on `develop`** (no PayItem file there). It is not what the ui calls: the ui's
`POST /api/v1/Payment/Item/Get` and `/Detail/Get` (the stopped Azure host's contract, rea-proto-be;
frozen in rea-proto-payment-snapshot) have no kernel counterpart; the swap shipped as plan
ui-payitem-api on 2026-11-05 (› The ui's reading).
**The source is the authority; the kernel team's specification is a reference** (owner's ruling,
2026-11-05). The spec — its System Analyst's Notion page, status needs-triage of 2026-11-02, handed on
by the owner on 2026-11-05: `docs/rea/rea-kernel/sources/2026-11-05-payitem-api-spec.md.md@b32cc0ed6145` —
says why the code is as it is; the code at `a7500b8` says what it does, and governs where the two
differ (none found). It is cited below as "spec L<n>", always after the source. Its repo copy
`.scratch/payitem-api/spec.md` (L33) is not in the tree, nor are `CONTEXT.md`, `docs/Features.md`
and `docs/agents/notion-sync.md` that its documentation items name (L255): of those only the
`CLAUDE.md` line exists at `a7500b8`.

## The endpoint
- `API/NHI.API.ClaimValidator/Controllers/V1/PayItemApiController.cs:8-23`: `[Route("api/v1/PayItem")]`,
  one `[HttpGet]` returning `IQueryable<PayItem>` under `[EnableQuery(PageSize = 50, MaxTop = 200,
  AllowedQueryOptions = Filter | OrderBy | Top | Skip | Select)]`. Swagger declares no parameters
  (「No parameters」, `docs/rea/rea-kernel/sources/2026-11-04-swagger-payitem-get.png.md@451a8fcc5344`,
  its picture `….p1.jpg@faeacd3c16ed`);
  the options go in the query string.
- The answer: `200`, a **bare JSON array** of `PayItem`, PascalCase keys (`Program.cs:10`,
  `PropertyNamingPolicy = null`), **null-valued keys omitted** (`:11`, `WhenWritingNull`), media type
  `application/json;odata.metadata=minimal;odata.streaming=true` (picture `@faeacd3c16ed`; the example
  value, all nineteen keys in source order, 
  `docs/rea/rea-kernel/sources/2026-11-04-swagger-payitem-example.png.md@12de473b3bc7`, picture
  `….p1.jpg@d844610fdf46`). No
  envelope, no `@odata.count`, no `nextLink`.
- Limits (`test/NHI.Test.ClaimValidator/PayItemApiControllerTests.cs`): no `$top` → 50 rows (`:55-62`);
  `$top=500`, `$expand=…`, `$count=true` → `400` (`:64-73`). **No total count is obtainable.** Tested
  forms: `$filter=contains(NameZh_tw,'診察')` (`:28-35`), `$select=OrderCode,NameZh_tw&$top=1` (`:37-45`),
  `$orderby=OrderCode desc` (`:47-53`). The kernel team's own usage examples (handed on by the owner
  in session, 2026-11-04; not in the repository) add the `in` operator and the dropdown projection:
  ```
  /api/v1/PayItem?$top=10
  /api/v1/PayItem?$filter=contains(NameZh_tw,'診察')&$top=10
  /api/v1/PayItem?$select=OrderCode,NameZh_tw&$orderby=OrderCode&$top=5
  /api/v1/PayItem?$filter=OrderCode in ('09001C','09002C')
  ```
  `or`, `and`, `startswith` are untested but standard `$filter` over an `IQueryable`. Property names in
  the options are the CLR names, case-sensitive (ruleset-api).
- Swagger's generic `.AddOData(… .Count() …)` (`Program.cs:13-14`) is overridden per action by the
  attribute above, which is why `$count` is refused here and on `RuleSet` (`RuleSetApiController.cs:24`).
  No EDM model exists in the source (no `IEdmModel`, `GetEdmModel` or `AddRouteComponents` under
  `src/` at `a7500b8`), so `$count` could not carry a total even if allowed — the spec gives that as
  the reason (L54); a kernel request for `$count` is therefore a request for an EDM, not a flag.
- The spec's own query forms (L60-64) are the plan's: dropdown `$select=OrderCode,NameZh_tw&$filter=
  contains(OrderCode,'{kw}') or contains(NameZh_tw,'{kw}')&$orderby=OrderCode`; detail page
  `$filter=…&$orderby=OrderCode&$top={PageSize}&$skip={(PageNumber-1)*PageSize}`; codes
  `OrderCode in ('09001C','09002C')`. `contains` is case-sensitive in Oracle, as the old host was (L164).

## The row — `Service/NHI.Service.DTO.ClaimValidator/Specification/V1/PayItem.cs:3-99`
| key | type | source | the old `Detail/Get` field it replaces |
|---|---|---|---|
| `OrderCode` | string, required | `MHCT_PAYITEMS.TREAT_CODE` = `RuleSet.OrderCode` | `itemCode` |
| `PayStartDate` | `yyyy-MM-dd` | `PAY_S_DATE` 本版實施日期 | `startDate` |
| `PayEndDate` | `yyyy-MM-dd` | `PAY_E_DATE` 本版停止日期 | `endDate` |
| `NameZh_tw` | string? | `CURE_CNAME` | `nameZh` |
| `NameEn_us` | string? | `CURE_ENAME` | `nameEn` |
| `Note` | string? | `CURE_MEMO` | `note` |
| `PayPrice` | int? | `PAY_PRICE` | `feePoint` |
| `PayPriceOld` | int? | `PAY_PRICE_OLD` | `originalFeePoint` |
| `DocumentNo` | string? | `NO` 公文文號 | `documentCode` |
| `AnnType` | string? | `ANN_TYPE` | — (the code behind `announceType`) |
| `AnnTypeLabel` | string? | `1` 新增, `2` 修訂, else the code | `announceType` |
| `ChapterCode` | string? | `MHCT_PAYMENT.TREAT_CHAP_CODE` | `chapter` |
| `TreatType` | string? | `TREAT_TYPE` | — |
| `TreatTypeLabel` | string? | `1` 西牙醫, `2` 預防保健, `3` 中醫, `4` 其他, else the code | `itemCategory` |
| `CureFeeType` | string? | `CURE_FEE_TYPE` | — |
| `CureFeeTypeLabel` | string? | `01-診查費` … `16-注射技術費`, 14 codes, else the code | `itemFeeCategory` |
| `CntType` | string? | `CNT_TYPE` | — |
| `CntTypeLabel` | string? | `1` 醫學中心, `2` 區域醫院, `3` 地區醫院, `4` 診所, else the code | `itemLevel` |
| `IsInspPartExcluded` | bool | `EXCLD_INSP_PART = 'Y'`; `false` without a `MHCT_PAYMENT` row | `isCheckFeeExcluded` |

- The label maps are in the projection, `Implementation/V1/PayItemSL.cs:48-83`, tested at
  `PayItemSLTests.cs:103-167`; they are the Azure host's four maps (`REA_PROTO_BE@ba161ff
  Services/PaymentService.cs:350-419`), so labels equal the captured answers
  (`docs/rea/rea-proto-be/sources/2026-09-30-post-payment-detail-get-response.json.md@ad02e1bca5e4`).
- The POCOs: `Model/NHI.Model.ClaimValidator/POCO/V1/MhctPayitem.cs:6-57` (`TreatCode`, `PaySDate`
  required, `PayEDate`, five optional strings, two `int?`), `MhctPayment.cs:6-37` (`TreatCode` and
  five optional strings). `null` keys vanish on the wire, so a row may lack `NameEn_us`, `Note`,
  `PayPrice`, every `MHCT_PAYMENT` field — a reader defaults them.
- The old row's `id` (page offset), `ruleStartDate`, `ruleEndDate`, `ruleDateHistory` have no column
  here (`PayItem.cs:3-99`). The spec records the intent: `Id` "not needed for OData paging" (L300),
  the rule-date history "not merged — Oracle and MongoDB cannot join in one `IQueryable`; the
  frontend queries `GET /api/v1/RuleSet`" (L42, L301). Those facts came from the prototype's MongoDB
  `rule` collection (declare-verify › Payment data;
  `PaymentService.cs:243-268`); in the kernel they are `RuleSet` rows per `OrderCode` (ruleset-api),
  whose `RuleEndDate` is absent while the rule is current, and `RuleSet` has no page size
  (`RuleSetApiController.cs:24`, `Program.cs:14` `SetMaxTop(null)`), so one `$filter=OrderCode in (…)`
  returns every version of every listed code.
- `PayPrice` / `PayPriceOld` are `int?` (`PayItem.cs`), so `null` where the old host answered `0`
  (spec L78); no empty string stands in for missing text (`Program.cs:11`; L92). The old third
  endpoint `POST /api/v1/Payment/ExecutionScope/Item/Get` has no counterpart (no `ExecutionScope` in
  `src/` at `a7500b8`); the spec points to `GET /api/v1/Options/PxxtCode/PBA/{DataType}` (L41). The ui
  never called it.

## Which version of a code is served
- `PayItemSL.cs:20-34` (DTO): today is the UTC+8 calendar date (`:23`; `TimeZoneInfo` with a Windows
  id threw on Linux — `a7895fd`). Per `TreatCode` the row whose `PaySDate` is the greatest among
  versions with `PaySDate ≤ today ≤ PayEDate`; when none is current, the greatest `PaySDate` of all
  (`:28-32`; tested `PayItemSLTests.cs:30-70`: past/current/future → current, only future → latest,
  all expired → latest). This is what the code does today; the spec calls the rule provisional,
  "pending business confirmation (Q1)" (spec L155), so a later build may serve another version. Then a left join to
  `MHCT_PAYMENT` (`:35-36`; the old `Detail/Get` inner-joined and `Item/Get` did not join, L166) and
  `OrderBy(OrderCode)` (`:85`). The chain must stay `IQueryable` so Oracle runs it as one SQL (`:17-18`;
  `PayItemToQueryStringTests.cs` writes that SQL to the test output for MR review).
- Oracle mapping `Model/NHI.Model.ClaimValidator/Context/OracleDbContext.cs:508-538`: `MHCT_PAYITEMS`
  key (`TREAT_CODE`, `PAY_S_DATE`), the two `DATE` columns through a `DateOnly` converter;
  `IsUnicode(false)` on `ANN_TYPE`, `TREAT_TYPE`, `CURE_FEE_TYPE`, `CNT_TYPE` (ORA-12704, `41d6247`);
  `UseOracleSQLCompatibility(DatabaseVersion19)` for the API and the ETL
  (`API/NHI.API.ClaimValidator/Extensions/ServiceCollectionExtensions.cs:58`; ORA-00904 on
  `THEN True`). How many codes Oracle holds is not known; the Azure seed had 8,686.

## Layers, mock, tests
- DAO `Service/NHI.Service.DAO.ClaimValidator/Interface/V1/IPayItemSL.cs` (`GetPayitems()`,
  `GetPayments()` as `IQueryable`), `Implementation/V1/PayItemSL.cs:21,27` (`AsNoTracking`),
  `MockPayItemSL.cs:8-32` (two lists, `Insert`, empty by default); DTO `…DTO…/Interface/V1/IPayItemSL.cs`
  (`Get()`); DI `ServiceCollectionExtensions.cs:27-33,66,75` — `MockData:Enabled` (false,
  `appsettings.json:9-11`) swaps in the empty mock, which answers `[]`.
- Tests: `PayItemSLTests.cs` (versioning, the join, every label), `PayItemApiControllerTests.cs`
  (the five query forms and the three `400`s) on a factory seeding `T001`…`T060`, all current,
  `T001` 門診診察費 (`test/NHI.Test.ClaimValidator/WebApplicationFactory.cs:55-69`).
- `CLAUDE.md` (kernel) gained the one-line entry: OData, read-only, default 50, `$top` ≤ 200.

## Where it is served
- **The customer's intranet demo site** runs this build: the owner's swagger capture of 2026-11-04
  (the two pictures above) shows `PayItemApi` with the Chinese summary 「查詢診療項目，支援 OData
  $filter / $orderby / $top / $skip / $select」. That site is not reachable from the workstation;
  the pictures are the evidence. It is the project's main host (owner, 2026-11-16): the kernel's
  `demo` branch with the ui built from `develop`, no longer calling the Payment snapshot; the ui's
  PayItem reading was verified there on 2026-11-13 (plan ui-payitem-api, done).
- **Not the dev host.** `http://210.59.250.145:8080/api/v1/PayItem?$top=1` → `404` (probed
  read-only on 2026-11-04 and 2026-11-16, `develop@352088c`; on 2026-11-19 `:8080` is a gateway:
  `/dev/api/v1/PayItem?$top=1` 404, `/demo/api/v1/PayItem?$top=1` **500** `application/problem+json`
  系統處理失敗 — narrowed on 2026-11-19 evening: `/demo/` serves the `demo` tip (its swagger lists
  `ClaimResult`, MR !80 `623250f`); the PayItem files, the `MHCT_PAY*` mapping, packages and Dockerfile are
  byte-identical to `a7895fd` (`git diff a7895fd 623250f`), the one build the intranet site verified; the
  controller builds (`$top=500`, `$filter=Foo eq 1`, `$count=true` → OData 400) and `Options/PxxtCode`
  reads Oracle through the same `OracleDbContext` (200, 4 s cold), so the exception is at SQL execution or
  row materialization; on 2026-11-20 a zero-row `$filter=OrderCode eq 'ZZZZZZ'` (with and without
  `$select=OrderCode`) was 500 too, so Oracle rejects the statement itself and row contents (NULL dates)
  are out. Most likely that host's Oracle lacks `MHCT_PAYITEMS` / `MHCT_PAYMENT`, their columns or a
  grant — the mapping names bare tables, no `HasDefaultSchema` (`OracleDbContext.cs:527,547` at
  `623250f`); else an Oracle below 12c refusing `FETCH FIRST` (PayItem is the API's only paged Oracle
  query). The ORA code is in the container log (`GlobalExceptionHandler.cs:15` logs the exception);
  the write-up handed to the kernel team is in the 2026-11-19 payitem-500 session log; rea-kernel › Pipeline) and the `develop` swagger lists Options,
  RuleSchema, RuleSet, ValidationJob only: that host is deployed from `develop` — `deploy` runs for
  `$CI_COMMIT_BRANCH == "develop"` only (`.gitlab-ci.yml:119-136`), `build-demo` only builds
  (`:106-117`), and since `03eb6da` (MR !52) the registry login, push and pull are commented out, the
  image names hard-coded by `ac90132` (MR !53). The ui on that host (`:8081`) is still a build from
  before the swap: its `POST /api/v1/Payment/Item/Get` answers 200 from the snapshot (2026-11-16,
  ui-deployment › The pipeline). Until `develop` carries the endpoint, `VITE_DEV_PROXY_TARGET` and
  the ui pipeline's smoke test cannot see it.

## What the old contract had and this one lacks — the ui's gaps (closed by › The ui's reading)
1. **Rule dates.** No `ruleStartDate` / `ruleEndDate` / `ruleDateHistory`; they are `RuleSet` rows.
   `PayStartDate` / `PayEndDate` are not them: they are the old `startDate` / `endDate`, the item's own
   period (`PaymentService.cs:217-218` vs `:231-232`; both pairs in one captured row, `@ad02e1bca5e4`).
   The old sentinels `0001-01-01` / `9999-12-31` for "no rule" do not exist here.
2. **Total count and the page envelope.** The old `{ data, pageNumber, pageSize, totalRecords,
   totalPages, hasPreviousPage, hasNextPage }` becomes a bare array; `$count` is `400`, so only
   "is there a next page" (`$top = pageSize + 1`) can be known without a kernel change.
3. **The whole list.** The old `Item/Get` with `keyword ""` returned every code (8,686 rows in one
   answer, `…item-get-response.json.md@82b9f9adcd5c`); here `$top` ≤ 200, so a dropdown searches
   remotely: `$filter=contains(OrderCode,'k') or contains(NameZh_tw,'k')&$select=OrderCode,NameZh_tw`
   reproduces `Item/Get`'s `treatCode`-or-`cureCname` rule (`PaymentService.cs:46-64`).
4. **The detail search.** `itemCodes` → `OrderCode in ('a','b')` (the kernel team's example); `keyword` → `contains` over
   `OrderCode`, `NameZh_tw`, `NameEn_us`, `Note` (the old four, `PaymentService.cs:109-142`);
   `nameZh` / `nameEn` / `note` → `contains` on their own field; `$top` / `$skip` for the page. The old
   "null `itemCodes` and all blank → empty page" rule is gone: an empty `$filter` is the first 50
   rows (`PayItemApiControllerTests.cs:55-62`; intended, spec L285).
5. **Case and nulls.** The ui's boundary camelizes the keys (`orderCode`, `nameZh_tw`, `nameEn_us`,
   `isInspPartExcluded`, …; rea-ui › Folders) and must default the omitted ones.

## The ui's reading — `REA_UI@6503895` (plan ui-payitem-api, 2026-11-05; unchanged at `develop@298d56c`)
This is `develop`'s reading again at `bd068c8` (2026-11-20, local). It was interrupted once:
`develop@b7a9839` (2026-11-19 evening, plan ui-payitem-snapshot-fallback) re-applied the
2026-11-17 revert `6f42060` so 支付標準 read the Payment snapshot while the `demo` kernel's
PayItem returned 500 from Oracle; with that access fixed the owner had `b7a9839` reverted.
`bd068c8` also ports the rebuilt add-on page's order-code search back from the snapshot to
`usePayItemSearch` (add-on › The page); the kernel paths in `src/api/interceptors.js:15` now
include `ClaimResult` beside `PayItem`.
- Client `src/api/modules/payItem/index.ts:12-27`: `getPayItems(params, option)` → `GET /api/v1/PayItem`
  with the options built by `src/api/odata.ts:21-44` (`$filter`, `$orderby`, `$top`, `$skip`,
  `$select`, only those set) and the bare array unwrapped (`:46-50`); the row type is `types.ts`
  (camelized keys, nullable ones optional). PayItem is a kernel path for the case interceptor
  (`src/api/interceptors.js:14-15`).
- Filters `src/utils/payment/payItemQuery.js`: the dropdown's `contains(OrderCode,'k') or
  contains(NameZh_tw,'k')` with `$select=OrderCode,NameZh_tw` (`:19-21`); `OrderCode in ('a','b')`
  (`:24-28`, reused for `RuleSet`); the search's codes, keyword over the old four fields, name and
  note joined with `and`, empty when nothing is set (`:31-47`). Row mapping
  `src/utils/payment/payItemRow.js:3-23` to the old field names the templates read (`id` =
  `orderCode` for `row-key`), `foldRuleSets` (`:29-49`) for gap 1.
- Dropdown `src/components/common/OrderCodes.vue:95-120`: remote-only, two characters, 300 ms,
  `$top` 50 (`:38-39`); no preload — gap 3.
- Paged search `src/composables/usePayItemSearch.js:9-84` for `Payment.vue:492`, `AddOn.vue:449`,
  `AdvancedSearchDialog.vue:385`, `CopyRuleDialog.vue:390`: `$top = pageSize + 1` → `hasNext`, the
  pagination shows `pageCount` (`:17`; `Payment.vue:252`) — gap 2; for the two tabs one
  `GET /api/v1/RuleSet?$filter=OrderCode in (…)&$orderby=OrderCode,RuleStartDate desc` per page
  (`:19-27`), folded into the rule-date columns and history rows — gap 1, ruling A.
- Routing: no `/api/v1/Payment/` location, proxy entry or variable (`frontend.conf:9-14`,
  `vite.config.js:58`, `.env.development:4`); the smoke test probed `GET /api/v1/PayItem?$top=1`
  (`.gitlab-ci.yml:136-144`) until `9f38f76` (2026-11-17) dropped the probe. Dev mock
  `mock/payItemData.js:50-120` (60 PascalCase rows, `queryPayItems`: `contains` / `in` / `and` /
  `or`, `$orderby`, `$top` ≤ 200, `$skip`, `$select`; `$count` / `$expand` → 400) routed at
  `mock/index.js:158-162`; the `RuleSet` mock accepts `OrderCode in (…)` (`:18-21,83-85`).
- Checked here on 2026-11-05: 1,183 unit tests, lint and build green; the mock answers the five
  query forms above by curl. The browser flow on the intranet demo site is the owner's check.

## Not examined
Performance of the versioning sub-query on the real table; whether swagger can be made to declare
the OData options; the ETL side (`ETL/…/Program.cs` only gained the compatibility flag).

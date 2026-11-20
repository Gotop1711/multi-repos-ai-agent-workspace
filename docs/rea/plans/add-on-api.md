# rea — add-on-api: the 加成 board saves through a REST API instead of `localStorage`

Status: abandoned
Abandoned: 2026-11-20 — the owner's ruling: superseded by plan ui-addon-refurbish; the add-on document these endpoints carried (ui schema-5, `localStorage`) is gone at REA_UI@8242685, the contract the page now speaks is module add-on › API and mock

## Goal
The add-on board (module add-on) is the one `REA_UI` feature with no backend, and its browser store
already behaves like a server: a global name registry, server-assigned codes, an optimistic token,
validation before every write. This plan carries the API design the owner and the SA are drafting
(session 2026-11-02). Kernel at `REA_kernel@e1a33b9`, ui at `REA_UI@4ae7291`. The kernel is
read-only here — its part is a request to its owners; the ui's part is executable once signed.

## Design
- **Home: the kernel, beside `RuleSet`.** The configuration is keyed by the natural key the kernel
  gives a rule version, `(OrderCode, RuleStartDate)`
  (`Model/…/Context/ClaimValidatorDbContext.cs:37-38`), is edited by the same users, and will one
  day be translated like a rule. The BFF holds no data (bff › 附件五), a third service is a deployment
  for nothing (YAGNI). Not a field on `RuleSet`: the two are edited on different tabs with their own
  save buttons and dirty states, so one row would let each save overwrite the other and drag the
  add-on through the rule validators and version-closing (SRP).
- **Two resources, one responsibility each.** `AddOnDefinition`, the registry: `{ Id, Code,
  SubcategoryId, DisplayName, NormalizedName, CreatedAt }` — immutable, never deleted, unique on
  `Code` and on `NormalizedName` (indexes as `EnsureRuleSetIndexes`,
  `API/…/Extensions/ServiceCollectionExtensions.cs:93-119`). `AddOnConfiguration`, the per-version
  document: `{ OrderCode, RuleStartDate, Revision, TotalSetting, Selections[], OperationNodes[],
  OperationExpression[], CreatedAt, UpdatedAt }` — the ui's schema-5 document without
  `schemaVersion` (the API path is the version), stored whole as JSON like `Logic`
  (`ClaimValidatorDbContext.cs:44`).
- **Three endpoints**, in the kernel's style — `api/v1/{Resource}`, PascalCase, nulls omitted
  (`CLAUDE.md:115`, `API/…/Program.cs:10-11`). Every body, field by field: plan add-on-api-contract.
  1. `GET /api/v1/AddOnConfiguration` — OData, `$filter=OrderCode eq '…' and RuleStartDate eq …`, as
     `RuleSet` (`Controllers/V1/RuleSetApiController.cs:23-25`); `[]` means none and the board opens
     empty, as today (`database.js:232-239`). The ui reuses its filter builder
     (`api/modules/rules/index.ts:54-61`).
  2. `PUT /api/v1/AddOnConfiguration/{OrderCode}/{RuleStartDate}` — the whole document, `Revision`
     as loaded (`0` for a new one). The server validates (the rules of `validateAddOnConfiguration`,
     `configuration.js:468-600`, in C#), resolves each selection's name against the registry — reuse
     in the same subcategory, refuse across subcategories, else create a definition with the
     category's lowest free code (`database.js:197-215`, `:333-356`) — fills `DefinitionId` and
     `Code`, sets `Revision + 1`, writes both collections in one transaction
     (`DAO/…/RuleSetSL.cs:33`), answers `200` with the saved document. `400` is the kernel's `[{
     Code, Name, Path, Message }]` (`RuleSetApiController.cs:36`) carrying the ui's `ADDON_*` codes
     — one vocabulary at both ends (DRY). `409` on a `Revision` mismatch or a unique-index race.
  3. `GET /api/v1/AddOnDefinition` — OData, the whole registry (≤ 495 rows by construction,
     `code.js:3-12`). The board loads it once and runs `checkName` locally as now; the `PUT` is the
     gate. No check endpoint and no definition `POST` / `PUT` / `DELETE` until a management screen
     exists.
- **Not built (YAGNI).** `DELETE` — 清空 is a `PUT` of an empty document. Batch. ETag headers — the
  axios wrapper returns `res.data` only (`api/request.js:113-116`), and an integer in the body is
  what the ui does today. A catalog endpoint — yet the taxonomy must exist server-side to validate
  `SubcategoryId` and allocate codes, so it becomes a static registry in the kernel like
  `RuleSchemaRegistry`, `catalog.js:13-65` copied once and served only when it starts to change.
  「複製自其他診療項目」 is a client `GET` + `PUT`.
- **Open for the SA.** An empty `RuleStartDate`: the ui allows it (`database.js:57-67`), the key
  cannot — either the board requires a rule version or the row always carries one. No foreign key
  to `RuleSet` is proposed, though since `REA_UI@6503895` the ui's `ruleStartDate` is the newest
  `RuleSet` row's for the code (payitem-api › The ui's reading), no longer a Payment field. 伍 四 (一) 8 (`R L2801–2864`: POST for queries, verb-suffixed actions, plural nouns) is for
  the BFF's routes; the kernel keeps its own style, as `RuleSet` already answers `GET`.

## Writes
`REA_UI (develop)` — new `src/api/modules/addOn/index.ts` (its `types.ts` and the mock fixture are
plan add-on-api-contract's); `src/api/interceptors.js:14`
(`AddOnConfiguration|AddOnDefinition` join the kernel pattern);
`src/repositories/addOnRepository.js` becomes the API adapter with the same `load` / `checkName` /
`save`; `addOnLocalStorageAdapter.js`, `utils/addOn/database.js`, `migrations.js`, their tests,
`resetForDevelopment`, `subscribe` and the board's reset button go; the toast at
`AddOnBoard.vue:2319`. `REA_kernel` — a request: two collections, a controller, DTO and
DAO `AddOnSL`, validators, indexes, `docs/AddOn.md`.

## Steps
1. The kernel request agreed with the SA (this design and plan add-on-api-contract, or amended
   there); the kernel ships it and the host serves it.
2. ui: the api module on plan add-on-api-contract's types, the interceptor pattern, the repository
   rewrite; `checkName` reads the loaded registry; `409` sets `isStale`.
3. ui: the local store, migrations and reset removed; tests follow the adapter; `npx vitest run`,
   `npm run lint`.

## Done when
A configuration saved in one browser loads in another; two tabs saving the same version get one
`409`; the same name in two subcategories is refused by the server; `rea:addOn` is gone from `src/`;
module add-on cites the shipped shas.

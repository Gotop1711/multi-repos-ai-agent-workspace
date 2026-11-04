# rea / add-on

The 加成 (add-on) tab: for one order code and rule version, a board of surcharge items grouped by a
fixed taxonomy, each with rates and an optional 檢核範圍, combined by operation groups (互斥 / 取最大值 /
取最小值) and an expression into one total. It is the one `REA_UI` feature with no backend — everything
persists in the browser's `localStorage`. Cited at `REA_UI@4ae7291` (`develop`, 2026-10-28), paths
under `src/`; `REA_kernel@e1a33b9` has no add-on type, route or collection (`grep -ri addon src` is
empty). The API that is to replace the local store is plan add-on-api.

## Where it lives
- Views: `views/AddOn.vue` — the tab: order-code search (rows from the kernel's `GET /api/v1/PayItem`
  through `usePayItemSearch`, rule dates folded in from `RuleSet`, since `REA_UI@6503895`), the
  selected Payment row, and the board's context `{ orderCode: itemCode, ruleStartDate }` taken from
  that row (`:348-356`);
  `views/addOn/AddOnBoard.vue` (3,477 lines) — the board, the item editor's host, load / save /
  cancel / clear (`:2244-2345`); beside it `AddOnCategoryTree`, `AddOnItemInlineEditor`,
  `AddOnItemRateControl`, `AddOnOperationGroupCard`, `AddOnSummaryPanel`.
- Domain, pure and unit-tested (`tests/unit/utils/addOn/`, eight files): `utils/addOn/catalog.js`
  (taxonomy, name templates), `configuration.js` (the document, its validation, the summary),
  `code.js`, `name.js`, `pct.js`, `expression.js`, `condition.js`, `database.js` (the store's
  transitions), `migrations.js`, `errors.js`, `id.js`.
- Persistence port: `repositories/addOnRepository.js` — `load(context)`, `checkName(subcategoryId,
  displayName)`, `save(configuration, expectedRevision)`, `resetForDevelopment()`,
  `subscribe(listener)` (`:84-111`; singleton `:183`). Its one adapter,
  `addOnLocalStorageAdapter.js`, reads and writes the key `rea:addOn:v2` (`:7`); `rea:addOn:v1` is
  refused as legacy (`:8`, `addOnRepository.js:37-46`). The board calls the port only
  (`AddOnBoard.vue:1242`, `:2258`, `:2312`, `:2399`) and already awaits it through
  `Promise.resolve`, so an asynchronous adapter needs no view change. Split out at `c611134`
  (2026-08-18 「separate persistence boundaries」).

## The stored document
One JSON document for the whole browser (`database.js:48-55`): `schemaVersion` 2, `catalogVersion`
(`'2.3.0'`, `catalog.js:80`), one global `revision`, a dead `nextCodeSequence` (`:211-215`),
`nameRegistry[]`, and `configurations{}` keyed `<orderCode>::<ruleStartDate>`, URL-encoded
(`:69-74`). Five migrations run on every read (`migrations.js:273-279`).
- **A configuration** (`configuration.js:16`, `:55-70`; its own `schemaVersion` 5): `orderCode`,
  `ruleStartDate` (may be empty — only `orderCode` is required, `database.js:57-67`), `revision`,
  `totalSetting { source: allAddOns | medicalUnderserviceTour, medicalUnderserviceTourPercent }`,
  `selections[]`, `operationNodes[]`, `operationExpression[]`.
- **A selection** (one add-on item): `id` (uuid), `definitionId`, `code`, `subcategoryId`,
  `nameSpec` — `{ mode: 'custom', text }` or `{ mode: 'composed', catalogVersion, templateId,
  slotValues }` rendered by `name.js:128-217` — `displayName` (the rendered snapshot; a mismatch is
  an error, `configuration.js:220`), `rates[] { id, label, percent }` with `selectedRateId` (0–100,
  three decimals, `pct.js`), `condition` (`null`, or `{ scopeMode: include | exclude, scopeCondition
  }` — the rule editor's 檢核範圍 output, stored opaque, `condition.js:5`, `:20-52`), `sortOrder`
  (unique per subcategory).
- **Operations**: `operationNodes[]` of `{ type: 'item', selectionId }` or `{ type: 'group', id,
  name, operator: exclusive | max | min, memberSelectionIds[≥ 2], countedSelectionId }` (the last
  for `exclusive` only); every selection appears exactly once (`configuration.js:580`).
  `operationExpression[]` is a token list — `groupRef`, `itemRef`, `operator` (`and` | `or`),
  `parens` — evaluated by `expression.js:385-472`; empty means "sum everything"
  (`AddOnBoard.vue:2233-2241`).
- **The taxonomy** (`catalog.js:13-65`), a compiled-in constant: five categories — 院所 `facility`, 人員
  `personnel`, 案件 `case`, 年齡 `age`, 時間 `time` — and twenty subcategories; the name templates
  (`:84-342`) are an allow-list of composable names per subcategory.

## Rules the browser enforces today
Business rules a server must own once the data is shared (伍 七: back-end validation mirrors the front
end's, nhia-regulation).
- **The name registry is global**, across order codes: a normalised name (NFKC, trimmed, spaces
  collapsed, lower-cased; `name.js:19-29`) maps to one definition `{ id, code, subcategoryId,
  displayName, normalizedName }`. The same name in the same subcategory reuses the definition and
  its code; in another subcategory it is refused, `ADDON_NAME_CATEGORY_CONFLICT`
  (`database.js:263-306`, `:332-347`). Definitions are never deleted and codes never recycled
  (`tests/unit/repositories/addOnRepository.test.js:337`).
- **Codes** are `<category ordinal><two-digit sequence>` — 1xx 院所, 2xx 人員, 3xx 案件, 4xx 年齡, 5xx 時間 —
  99 per category, the lowest free one (`code.js:3-12`, `database.js:197-215`); the registry is
  therefore bounded at 495 rows.
- **Concurrency**: the root `revision` is one optimistic token for every context; any save bumps it,
  and a save with a stale value fails `ADDON_REVISION_CONFLICT` (`database.js:232-239`, `:309-320`,
  `:358`); the `storage` event marks other tabs stale (`AddOnBoard.vue:2382-2399`).
- **Validation** runs before every save and yields `{ code, path, message, details }` rows with
  `ADDON_*` codes (`configuration.js:468-600`, `errors.js`).
- **Assignment on save**: `definitionId` and `code` are filled by the store, never by the editor
  (`database.js:333-356`).

## What is not there
No endpoint, no kernel type, no translator, no evaluation of add-ons against claims. 「複製自其他診療項目」 and
「複製本設定至其他診療項目」 are stubs (`AddOn.vue:420-425`). The save toast says where the data went:
「加成設定已儲存於此瀏覽器」 (`AddOnBoard.vue:2319`). The condition dictionary for a selection's 檢核範圍 is
`RuleSchema`'s, through the rule-editor store (`:2402`; rule-editor › the add-on board).

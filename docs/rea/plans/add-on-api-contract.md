# rea — add-on-api-contract: the wire shapes of the three add-on endpoints

Status: abandoned
Abandoned: 2026-11-20 — the owner's ruling: superseded by plan ui-addon-refurbish; the add-on document these endpoints carried (ui schema-5, `localStorage`) is gone at REA_UI@8242685, the contract the page now speaks is module add-on › API and mock

## Goal
Plan add-on-api decides where the add-on data lives and which endpoints exist. This plan fixes what
travels over each one: every request and response body, field by field, with a full example. Each
endpoint section stands on its own, so shared types are written out again wherever they appear.
The shapes come from the ui's schema-5 document at `REA_UI@4ae7291`
(`src/utils/addOn/configuration.js:55-70`, validated at `:468-600`) and the kernel's conventions at
`REA_kernel@e1a33b9`.

## Conventions on the wire
- Base path `/api/v1/<Resource>`, JSON, PascalCase keys like every kernel resource
  (`API/NHI.API.ClaimValidator/Program.cs:10`). Once `AddOnConfiguration` and `AddOnDefinition` join
  the ui's kernel pattern (`src/api/interceptors.js:14`), the interceptor flips the first letter of
  every key both ways (`src/api/caseTransform.js`). Dictionary keys flip too, and round-trip:
  the `SlotValues` keys (`area`, `context`, `encounter`, `level`, `provider`, `scope`, `service`)
  and the `Params` keys.
- Enum values stay as the ui writes them: `allAddOns`, `exclusive`, `groupRef`, `and`, `include`,
  `composed`. The interceptor never touches values. The one exception is the kernel's own
  `Condition.Op`: `And`, `Or`, `Not` (`POCO/V1/Enums/RuleNodeOpEnum.cs`).
- The kernel leaves every `null` key out of a response (`Program.cs:11`), so absent and `null` mean
  the same. The ui validator wants an explicit `null` for `MedicalUnderserviceTourPercent`
  (`configuration.js:104`); the ui adapter puts it back on read.
- The ui's `schemaVersion: 5` is not on the wire, because `/v1` is the version. The adapter adds it
  on read and drops it on write.
- Dates are `YYYY-MM-DD` (`DateOnly`, as `RuleSet.RuleStartDate`); timestamps ISO-8601 UTC.
  `Percent` is a C# `decimal` with at most three decimals; `Revision` and `SortOrder` are integers.
- Ids are opaque strings the board makes: selections, groups, operators and parentheses get a UUID
  (`src/views/addOn/AddOnBoard.vue:1355`, `:1491`; `src/utils/addOn/expression.js:26-41`), rates
  `rate-<UUID>` (`src/views/addOn/AddOnItemInlineEditor.vue:290-291`, `:327-331`). The server checks
  only that each is non-blank and unique. Examples shorten them to `sel-1`, `rate-1`, `grp-1`.
- One story runs through every example: order code `33116B`, rule version `2026-01-01`, and three
  add-ons. 離島住診案件加成 is a 院所 add-on. 夜間 ER 加成 and 假日加成 are 時間 add-ons, grouped 互斥.

## 1. `GET /api/v1/AddOnDefinition` — list the name registry
The board loads the registry once and checks a typed name against it locally, as `checkName` does
today (`src/views/addOn/AddOnBoard.vue:1242`). Rows are only ever added by endpoint 3.

**Request.** No body. Optional OData query options, as `RuleSet`
(`Controllers/V1/RuleSetApiController.cs:23-25`):

| Option | Example | Effect |
|---|---|---|
| `$filter` | `SubcategoryId eq 'timeNight'` | narrow the list; the board sends none |
| `$orderby` | `Code` | sort |
| `$top`, `$skip` | `50`, `0` | page; unneeded, the list is at most 495 rows |

**Response `200`.** A JSON array of `AddOnDefinition`, possibly empty.
```ts
interface AddOnDefinition {
  Id: string             // UUID, server-generated, never changes
  Code: string           // ^[1-5]\d{2}$: category ordinal + sequence 01–99, never recycled
  SubcategoryId: string  // a taxonomy key, e.g. "timeNight" (catalog.js:13-65)
  DisplayName: string    // 1–200 characters, the name as first saved; immutable
  NormalizedName: string // NFKC, trimmed, whitespace collapsed, A–Z lower-cased; unique
  CreatedAt: string      // ISO-8601 UTC, server-set
}
```
```json
[
  { "Id": "def-1", "Code": "101", "SubcategoryId": "facilityRemote",
    "DisplayName": "離島住診案件加成", "NormalizedName": "離島住診案件加成",
    "CreatedAt": "2026-10-30T08:00:00Z" },
  { "Id": "def-2", "Code": "501", "SubcategoryId": "timeNight",
    "DisplayName": "夜間 ER 加成", "NormalizedName": "夜間 er 加成",
    "CreatedAt": "2026-10-30T08:00:00Z" },
  { "Id": "def-3", "Code": "502", "SubcategoryId": "timeHoliday",
    "DisplayName": "假日加成", "NormalizedName": "假日加成",
    "CreatedAt": "2026-11-02T03:12:45Z" }
]
```
**Errors.** ASP.NET OData itself answers a query option that is not allowed, as for `RuleSet`. An
unhandled failure is `500` `ProblemDetails` (`ExceptionHandling/GlobalExceptionHandler.cs`).

## 2. `GET /api/v1/AddOnConfiguration` — load one configuration
Called whenever the board's order code or rule version changes (`AddOnBoard.vue:2244-2282`).

**Request.** No body. OData query options; the board always sends `$filter` with both keys, built
like `RuleSet`'s (`src/api/modules/rules/index.ts:54-61`):

| Option | Example | Effect |
|---|---|---|
| `$filter` | `OrderCode eq '33116B' and RuleStartDate eq 2026-01-01` | select one rule version |
| `$orderby`, `$top`, `$skip` | `RuleStartDate desc`, `1`, `0` | for listing one code's versions |

**Response `200`.** A JSON array of `AddOnConfiguration`. With both keys filtered it holds zero or
one element. `[]` means nothing is saved yet: the board starts an empty document with `Revision 0`.
```ts
interface AddOnConfiguration {
  OrderCode: string                  // key, part 1: 醫令代碼
  RuleStartDate: string              // key, part 2: YYYY-MM-DD
  Revision: number                   // integer ≥ 1; the next PUT must send this value back
  TotalSetting: {
    Source: 'allAddOns' | 'medicalUnderserviceTour'
    MedicalUnderserviceTourPercent?: number  // present only for medicalUnderserviceTour; ≥ 0
  }
  Selections: Array<{                // one add-on item each
    Id: string                       // UUID
    DefinitionId: string             // AddOnDefinition.Id: always present in a response
    Code: string                     // AddOnDefinition.Code: always present in a response
    SubcategoryId: string            // taxonomy key; Code's first digit is its category
    NameSpec:
      | { Mode: 'custom', Text: string }
      | { Mode: 'composed', CatalogVersion: string, TemplateId: string,
          SlotValues: Record<string, string | string[]> }
    DisplayName: string              // the rendered name, 1–200 characters
    Rates: Array<{ Id: string, Label: string, Percent: number }>  // ≥ 1; 0–100, ≤ 3 decimals
    SelectedRateId: string           // one of Rates[].Id
    Condition?: {                    // absent: the add-on applies to every claim
      ScopeMode: 'include' | 'exclude'
      ScopeCondition?: Condition     // the kernel's RuleSet Condition tree, unchanged
    }
    SortOrder: number                // integer ≥ 0, unique within one SubcategoryId
  }>
  OperationNodes: Array<             // every selection appears in exactly one node
    | { Type: 'item', SelectionId: string }
    | { Type: 'group', Id: string, Name: string, Operator: 'exclusive' | 'max' | 'min',
        MemberSelectionIds: string[],   // ≥ 2
        CountedSelectionId?: string }   // exclusive only: the member that counts
  >
  OperationExpression: Array<        // [] = add everything; else every group exactly once
    | { Type: 'groupRef', GroupId: string }
    | { Type: 'itemRef', SelectionId: string }      // only a selection held by an item node
    | { Type: 'operator', Id: string, Value: 'and' | 'or' }  // never mixed on one level
    | { Type: 'parens', Id: string, Items: Array<groupRef | itemRef | operator> }  // one level
  >
  CreatedAt: string                  // ISO-8601 UTC, server-set
  UpdatedAt: string                  // ISO-8601 UTC, server-set
}
// Condition, as REA_kernel POCO/V1/Rules/RuleSet.cs:146-174:
//   branch { Op: 'And' | 'Or' | 'Not', Left: Condition, Right?: Condition }
//   leaf   { Field: string, Params: Record<string, string | number | string[]> }
```
```json
[
  {
    "OrderCode": "33116B", "RuleStartDate": "2026-01-01", "Revision": 3,
    "TotalSetting": { "Source": "allAddOns" },
    "Selections": [
      { "Id": "sel-1", "DefinitionId": "def-1", "Code": "101", "SubcategoryId": "facilityRemote",
        "NameSpec": { "Mode": "composed", "CatalogVersion": "2.3.0",
          "TemplateId": "facilityRemote.offshoreEncounter.v1",
          "SlotValues": { "Area": "offshore", "Encounter": "inpatient" } },
        "DisplayName": "離島住診案件加成",
        "Rates": [ { "Id": "rate-1", "Label": "一般成數", "Percent": 20 } ],
        "SelectedRateId": "rate-1",
        "Condition": { "ScopeMode": "include", "ScopeCondition": { "Field": "CaseType",
          "Params": { "Operator": "In", "Category": "101", "CaseTypeOptions": ["0"] } } },
        "SortOrder": 0 },
      { "Id": "sel-2", "DefinitionId": "def-2", "Code": "501", "SubcategoryId": "timeNight",
        "NameSpec": { "Mode": "custom", "Text": "夜間 ER 加成" }, "DisplayName": "夜間 ER 加成",
        "Rates": [ { "Id": "rate-2", "Label": "一般成數", "Percent": 10 },
                   { "Id": "rate-3", "Label": "深夜", "Percent": 15.5 } ],
        "SelectedRateId": "rate-2", "SortOrder": 0 },
      { "Id": "sel-3", "DefinitionId": "def-3", "Code": "502", "SubcategoryId": "timeHoliday",
        "NameSpec": { "Mode": "custom", "Text": "假日加成" }, "DisplayName": "假日加成",
        "Rates": [ { "Id": "rate-4", "Label": "一般成數", "Percent": 20 } ],
        "SelectedRateId": "rate-4", "SortOrder": 0 }
    ],
    "OperationNodes": [
      { "Type": "item", "SelectionId": "sel-1" },
      { "Type": "group", "Id": "grp-1", "Name": "夜間假日擇一", "Operator": "exclusive",
        "MemberSelectionIds": ["sel-2", "sel-3"], "CountedSelectionId": "sel-3" }
    ],
    "OperationExpression": [
      { "Type": "groupRef", "GroupId": "grp-1" },
      { "Type": "operator", "Id": "op-1", "Value": "and" },
      { "Type": "parens", "Id": "par-1",
        "Items": [ { "Type": "itemRef", "SelectionId": "sel-1" } ] }
    ],
    "CreatedAt": "2026-10-30T08:00:00Z", "UpdatedAt": "2026-11-02T03:12:45Z"
  }
]
```
**Errors.** As endpoint 1: OData's own answer to a disallowed option; `500` `ProblemDetails`.

## 3. `PUT /api/v1/AddOnConfiguration/{OrderCode}/{RuleStartDate}` — save one configuration
Replaces the whole document of one rule version; creates it when none exists. Called by the board's
儲存 (`AddOnBoard.vue:2284-2328`); 清空 then 儲存 sends empty lists.

**Path.** `OrderCode`: the 醫令代碼, URL-encoded. `RuleStartDate`: `YYYY-MM-DD`.

**Request body.** One `AddOnConfiguration` as the board holds it. It differs from the response only
where the comments say so.
```ts
interface AddOnConfigurationPutBody {
  OrderCode: string                  // required; must equal the path's {OrderCode}
  RuleStartDate: string              // required; must equal the path's {RuleStartDate}
  Revision: number                   // the Revision loaded; 0 when endpoint 2 returned []
  TotalSetting: {
    Source: 'allAddOns' | 'medicalUnderserviceTour'
    MedicalUnderserviceTourPercent: number | null  // null for allAddOns; ≥ 0, ≤ 3 decimals
  }
  Selections: Array<{
    Id: string                       // UUID chosen by the board; unique in the document
    DefinitionId?: string            // optional and ignored: the server resolves it
    Code?: string                    // optional and ignored: the server resolves it
    SubcategoryId: string            // a taxonomy key
    NameSpec:
      | { Mode: 'custom', Text: string }
      | { Mode: 'composed', CatalogVersion: string, TemplateId: string,
          SlotValues: Record<string, string | string[]> }   // stored as sent
    DisplayName: string              // 1–200 characters; unique (normalised) in the document
    Rates: Array<{ Id: string, Label: string, Percent: number }>  // ≥ 1; Id and Label unique
    SelectedRateId: string           // one of Rates[].Id
    Condition: null | {
      ScopeMode: 'include' | 'exclude'
      ScopeCondition: Condition | null  // checked by the kernel's condition validators
    }
    SortOrder: number                // integer ≥ 0, unique within one SubcategoryId
  }>
  OperationNodes: Array<             // every selection appears in exactly one node
    | { Type: 'item', SelectionId: string }
    | { Type: 'group', Id: string, Name: string, Operator: 'exclusive' | 'max' | 'min',
        MemberSelectionIds: string[],   // ≥ 2, no nested nodes
        CountedSelectionId?: string }   // required for exclusive, forbidden for max / min
  >
  OperationExpression: Array<        // [] = add everything; else every group exactly once
    | { Type: 'groupRef', GroupId: string }
    | { Type: 'itemRef', SelectionId: string }      // only a selection held by an item node
    | { Type: 'operator', Id: string, Value: 'and' | 'or' }  // between operands, never mixed
    | { Type: 'parens', Id: string, Items: Array<groupRef | itemRef | operator> }  // non-empty
  >
  // CreatedAt, UpdatedAt: not sent; ignored if present
}
// Condition, as REA_kernel POCO/V1/Rules/RuleSet.cs:146-174:
//   branch { Op: 'And' | 'Or' | 'Not', Left: Condition, Right?: Condition }
//   leaf   { Field: string, Params: Record<string, string | number | string[]> }
```
Example: the board saves Revision 2 after adding 假日加成 and grouping it with 夜間 ER 加成. `sel-3`
is new, so it carries no `DefinitionId` or `Code`.
```json
{
  "OrderCode": "33116B", "RuleStartDate": "2026-01-01", "Revision": 2,
  "TotalSetting": { "Source": "allAddOns", "MedicalUnderserviceTourPercent": null },
  "Selections": [
    { "Id": "sel-1", "DefinitionId": "def-1", "Code": "101", "SubcategoryId": "facilityRemote",
      "NameSpec": { "Mode": "composed", "CatalogVersion": "2.3.0",
        "TemplateId": "facilityRemote.offshoreEncounter.v1",
        "SlotValues": { "Area": "offshore", "Encounter": "inpatient" } },
      "DisplayName": "離島住診案件加成",
      "Rates": [ { "Id": "rate-1", "Label": "一般成數", "Percent": 20 } ],
      "SelectedRateId": "rate-1",
      "Condition": { "ScopeMode": "include", "ScopeCondition": { "Field": "CaseType",
        "Params": { "Operator": "In", "Category": "101", "CaseTypeOptions": ["0"] } } },
      "SortOrder": 0 },
    { "Id": "sel-2", "DefinitionId": "def-2", "Code": "501", "SubcategoryId": "timeNight",
      "NameSpec": { "Mode": "custom", "Text": "夜間 ER 加成" }, "DisplayName": "夜間 ER 加成",
      "Rates": [ { "Id": "rate-2", "Label": "一般成數", "Percent": 10 },
                 { "Id": "rate-3", "Label": "深夜", "Percent": 15.5 } ],
      "SelectedRateId": "rate-2", "Condition": null, "SortOrder": 0 },
    { "Id": "sel-3", "SubcategoryId": "timeHoliday",
      "NameSpec": { "Mode": "custom", "Text": "假日加成" }, "DisplayName": "假日加成",
      "Rates": [ { "Id": "rate-4", "Label": "一般成數", "Percent": 20 } ],
      "SelectedRateId": "rate-4", "Condition": null, "SortOrder": 0 }
  ],
  "OperationNodes": [
    { "Type": "item", "SelectionId": "sel-1" },
    { "Type": "group", "Id": "grp-1", "Name": "夜間假日擇一", "Operator": "exclusive",
      "MemberSelectionIds": ["sel-2", "sel-3"], "CountedSelectionId": "sel-3" }
  ],
  "OperationExpression": [
    { "Type": "groupRef", "GroupId": "grp-1" },
    { "Type": "operator", "Id": "op-1", "Value": "and" },
    { "Type": "parens", "Id": "par-1",
      "Items": [ { "Type": "itemRef", "SelectionId": "sel-1" } ] }
  ]
}
```
**What the server does, in order.** Any failure answers at once and writes nothing.
1. Path and body keys differ: `400` `ADDON_CONTEXT_MISMATCH` (a new code).
2. The body breaks a rule in the schema above: `400` with every error found, codes as the ui's
   validator names them (`configuration.js:468-600`, `expression.js:338-383`, `condition.js:20-52`).
   `NameSpec` is checked for `Mode` only; rendering it is the ui's.
3. `Revision` is not the stored value, or not `0` for a new document: `409`
   `ADDON_REVISION_CONFLICT`.
4. For each selection, in order: normalise `DisplayName`; a registry row with that
   `NormalizedName` in the same `SubcategoryId` supplies `DefinitionId` and `Code`; one in another
   subcategory is `400` `ADDON_NAME_CATEGORY_CONFLICT`; none creates a row with the category's
   lowest free code, or `400` `ADDON_CODE_SEQUENCE_EXHAUSTED` when its 99 are used
   (`database.js:197-215`, `:326-356`).
5. New definitions and the document are written in one transaction, `Revision + 1`, timestamps set.
   A unique-index clash with a concurrent save is `409` `ADDON_REGISTRY_CONFLICT` (a new code).

**Response `200`.** The document as stored, the same shape endpoint 2 returns as an element.
```ts
interface AddOnConfiguration {
  OrderCode: string                  // key, part 1: 醫令代碼
  RuleStartDate: string              // key, part 2: YYYY-MM-DD
  Revision: number                   // the sent Revision + 1
  TotalSetting: {
    Source: 'allAddOns' | 'medicalUnderserviceTour'
    MedicalUnderserviceTourPercent?: number  // present only for medicalUnderserviceTour; ≥ 0
  }
  Selections: Array<{
    Id: string                       // as sent
    DefinitionId: string             // filled by the server from the registry
    Code: string                     // filled by the server from the registry
    SubcategoryId: string
    NameSpec:
      | { Mode: 'custom', Text: string }
      | { Mode: 'composed', CatalogVersion: string, TemplateId: string,
          SlotValues: Record<string, string | string[]> }
    DisplayName: string              // trimmed
    Rates: Array<{ Id: string, Label: string, Percent: number }>  // Label trimmed
    SelectedRateId: string
    Condition?: { ScopeMode: 'include' | 'exclude', ScopeCondition?: Condition }  // absent if null
    SortOrder: number
  }>
  OperationNodes: Array<
    | { Type: 'item', SelectionId: string }
    | { Type: 'group', Id: string, Name: string, Operator: 'exclusive' | 'max' | 'min',
        MemberSelectionIds: string[], CountedSelectionId?: string }  // Name trimmed
  >
  OperationExpression: Array<
    | { Type: 'groupRef', GroupId: string }
    | { Type: 'itemRef', SelectionId: string }
    | { Type: 'operator', Id: string, Value: 'and' | 'or' }
    | { Type: 'parens', Id: string, Items: Array<groupRef | itemRef | operator> }
  >
  CreatedAt: string                  // first save of this rule version
  UpdatedAt: string                  // this save
}
// Condition, as REA_kernel POCO/V1/Rules/RuleSet.cs:146-174:
//   branch { Op: 'And' | 'Or' | 'Not', Left: Condition, Right?: Condition }
//   leaf   { Field: string, Params: Record<string, string | number | string[]> }
```
```json
{
  "OrderCode": "33116B", "RuleStartDate": "2026-01-01", "Revision": 3,
  "TotalSetting": { "Source": "allAddOns" },
  "Selections": [
    { "Id": "sel-1", "DefinitionId": "def-1", "Code": "101", "SubcategoryId": "facilityRemote",
      "NameSpec": { "Mode": "composed", "CatalogVersion": "2.3.0",
        "TemplateId": "facilityRemote.offshoreEncounter.v1",
        "SlotValues": { "Area": "offshore", "Encounter": "inpatient" } },
      "DisplayName": "離島住診案件加成",
      "Rates": [ { "Id": "rate-1", "Label": "一般成數", "Percent": 20 } ],
      "SelectedRateId": "rate-1",
      "Condition": { "ScopeMode": "include", "ScopeCondition": { "Field": "CaseType",
        "Params": { "Operator": "In", "Category": "101", "CaseTypeOptions": ["0"] } } },
      "SortOrder": 0 },
    { "Id": "sel-2", "DefinitionId": "def-2", "Code": "501", "SubcategoryId": "timeNight",
      "NameSpec": { "Mode": "custom", "Text": "夜間 ER 加成" }, "DisplayName": "夜間 ER 加成",
      "Rates": [ { "Id": "rate-2", "Label": "一般成數", "Percent": 10 },
                 { "Id": "rate-3", "Label": "深夜", "Percent": 15.5 } ],
      "SelectedRateId": "rate-2", "SortOrder": 0 },
    { "Id": "sel-3", "DefinitionId": "def-3", "Code": "502", "SubcategoryId": "timeHoliday",
      "NameSpec": { "Mode": "custom", "Text": "假日加成" }, "DisplayName": "假日加成",
      "Rates": [ { "Id": "rate-4", "Label": "一般成數", "Percent": 20 } ],
      "SelectedRateId": "rate-4", "SortOrder": 0 }
  ],
  "OperationNodes": [
    { "Type": "item", "SelectionId": "sel-1" },
    { "Type": "group", "Id": "grp-1", "Name": "夜間假日擇一", "Operator": "exclusive",
      "MemberSelectionIds": ["sel-2", "sel-3"], "CountedSelectionId": "sel-3" }
  ],
  "OperationExpression": [
    { "Type": "groupRef", "GroupId": "grp-1" },
    { "Type": "operator", "Id": "op-1", "Value": "and" },
    { "Type": "parens", "Id": "par-1",
      "Items": [ { "Type": "itemRef", "SelectionId": "sel-1" } ] }
  ],
  "CreatedAt": "2026-10-30T08:00:00Z", "UpdatedAt": "2026-11-02T03:12:45Z"
}
```
**Response `400`.** A JSON array of error rows, the kernel's `RuleSetErrorResult` shape
(`Specification/V1/RuleSetErrorResult.cs`) with `Name` omitted.
```ts
type AddOnErrorRows = Array<{
  Code: string     // an ADDON_* code
  Path: string     // the wire path, PascalCase: "Selections[1].Rates[0].Percent"; "" = document
  Message: string  // zh-TW, shown as is
}>
```
Example: the board sent `150` as 深夜's percent and typed 夜間 ER 加成 as the holiday item's name.
```json
[
  { "Code": "ADDON_RATE_PERCENT_INVALID", "Path": "Selections[1].Rates[1].Percent",
    "Message": "成數必須為 0 至 100，且最多三位小數" },
  { "Code": "ADDON_NAME_CATEGORY_CONFLICT", "Path": "Selections[2].DisplayName",
    "Message": "「夜間 ER 加成」已使用於其他分類" }
]
```
**Response `409`.** The same array shape with one row. The board marks itself stale and offers a
reload. Example: a second tab still holding Revision 2 saves after the first tab's save.
```ts
type AddOnConflictRows = Array<{
  Code: 'ADDON_REVISION_CONFLICT' | 'ADDON_REGISTRY_CONFLICT'
  Path: string     // "Revision" or the selection's "Selections[i].DisplayName"
  Message: string
}>
```
```json
[
  { "Code": "ADDON_REVISION_CONFLICT", "Path": "Revision",
    "Message": "加成設定已由其他使用者更新，請重新載入" }
]
```
A body that does not bind at all (a string where an array belongs) gets ASP.NET's own `400`
`ProblemDetails` before step 1, as `RuleSet` does; `500` is `ProblemDetails`.

## Open points for the SA
- **The error row.** In `RuleSetErrorResult`, `Code` is a rule code such as `302`. Here it is an
  error code. Reuse the class, or add an `AddOnErrorResult { Code, Path, Message }`; the wire is the
  same either way.
- **Stale by status.** Today any error code containing `CONFLICT` marks the board stale, including
  `ADDON_NAME_CATEGORY_CONFLICT` (`AddOnBoard.vue:2322`). The adapter should decide by `409`.
- **`ScopeMode` is derivable.** For `exclude`, the rule editor already wraps the tree in `Op: Not`
  (`src/utils/rule/ruleNodeUtils.js:119-133`), and its reader derives the mode back (`:513`).
  The key only remembers a mode chosen before any condition exists. Keep it, or drop it.
- **An empty `RuleStartDate`.** The ui allows it (`database.js:57-67`); the path cannot carry it.

## Writes
`REA_UI (develop)`: `src/api/modules/addOn/types.ts` (the three schemas above, camelCase as the
board sees them) and `mock/index.js` with an add-on fixture (the three endpoints, the examples above
as data), so the board can be built against `VITE_USE_MOCK` before the kernel serves the API.
`REA_kernel` — a request: this contract as `docs/AddOn.md`.

## Steps
1. The owner and the SA review; changes land here as `Amended:` lines before `Signed:`.
2. ui: `types.ts` and the mock fixture, with a unit test that round-trips each example through the
   interceptor's case transform and the board's validator.
3. Hand this contract to the kernel's owners with plan add-on-api's request.

## Done when
`types.ts` matches this contract, the mock answers all three endpoints with these examples, the test
proves each example passes `validateAddOnConfiguration` after the transform; `npx vitest run` and
`npm run lint` pass.

# rea — ui-addon-kernel-api: the 加成 tab loads from and saves to the kernel's AddOnConfig

Status: shipped
Writes: REA_UI (feature-addOn-extra)
Signed: gotop1711 — 2026-11-25
Shipped: 2026-11-25 — REA_UI@9c880c7, REA_UI@11ce8e0 (feature-addOn-extra, over 9180866; not pushed)

## Goal
The system architect's contract for the 加成 backend (owner, 2026-11-25; three pages, ingested:
`docs/rea/sources/2026-11-25-addon-config-spec.md.md@6bd4e8c34496` = O,
`docs/rea/sources/2026-11-25-addon-config-backend-api-spec.md.md@3730a0ecfd9c` = B,
`docs/rea/sources/2026-11-25-addon-config-frontend-spec.md.md@6af96dc9d563` = F). This phase the ui changes its API
wiring only (F L15): F1 the PascalCase pass covers `AddOnConfig`, F2 loading reads
`GET /api/v1/AddOnConfig/{OrderCode}/Current`, F4 saving is `POST /api/v1/AddOnConfig` with a
one-element array, F5 an `ApiErrorResponse` message reaches the screen, F9 the 複製… button is hidden
(no `/copy` this phase, O L38), and the mock speaks the same contract (F L60). F3 (one OData query),
F7 (迄日 「持續有效」) and F8 (編輯紀錄) are the next phase's (F L52-56), not this plan's.

No kernel endpoint exists to test against: every branch fetched 2026-11-25 (`REA_kernel` `demo@623250f`,
`develop@200cb47`, the `demo-*` branches) has no AddOn code (`git log --all -- '*AddOn*'` empty). So the
ui is built and tested against the rewritten mock; the spec is the reference until the kernel's code
exists, and then that code at a cited sha governs — what differs becomes an `Amended:` line.

What the code does today, checked against F at `REA_UI@2843adf` (`develop` = `origin/develop`):
- F1 holds: `KERNEL_API_PATTERN` (`src/api/interceptors.js:14-15`) lists RuleSchema, RuleSet, options,
  ValidationJob, ClaimResult, PayItem — not AddOnConfig, so the body leaves camelCase; and the
  response's `Field` **values** (`"Level"`, B L81) would stay PascalCase, since only kernel paths
  convert `field` values back (`:30-33`).
- F2 holds: `getAddOnConfig` sends `GET ?OrderCode=` (`src/api/modules/addOn/index.ts:18`); its 404 →
  `data: null` test (`:19-21`) works on the new route, `rtnCode` being the HTTP status for an
  unwrapped error (`src/api/request.js:99-104`).
- F4 holds: `saveAddOnConfig` is a `PUT` of one object (`index.ts:35-39`); the store takes `data` as
  the new rule set (`src/stores/addOn.js:58-64`), so unwrapping `data[0]` in the module leaves the
  store as it is. Its `errors?` type was never reachable: an error comes back as `data: ''`
  (`request.js:86,101`); the store checks `validateRuleSet` before sending (`stores/addOn.js:53-56`).
- F5 holds: `formatErrorResponseV1` reads `payload.message` only (`request.js:102`); the 409 dialog
  and the save error both show `outcome.message` (`src/views/AddOn.vue:148-166`).
- F9: the button is `AddOn.vue:61-68`.
- The payload fits the spec's types (B L215-232): every key of `types.ts` (`@5e23e52`) is in B's
  table, and so is every key of the ten mock rule sets (`mock/addOnData.js`, script check below).
  A new set's `effectiveFrom` / `effectiveEnd` are the PayItem's `PayStartDate` / `PayEndDate`
  (`stores/addOn.js:37-39`, `src/utils/payment/payItemRow.js:6-7`), non-null `DateOnly`s
  (`REA_kernel@623250f …/Specification/V1/PayItem.cs:13,18`), so they parse; B ignores the latter (L53).

What F leaves out, found in the same code:
1. The mock breaks under F1. `mock/index.js:231-238` hands the add-on mock the raw body, which after
   F1 arrives PascalCase; the RuleSet route camelizes first (`:137`, `deepCamelizeKeys(…, ['field'])`).
   Unchanged, the mock would validate an empty set and store PascalCase keys.
2. F5's `errors[0]` must test for an array. A body the framework rejects (B L274) is a
   `ValidationProblemDetails`, whose `errors` is an object keyed by JSON path; its `title` is English
   (「One or more validation errors occurred.」). The RuleSet 400 (`RuleSetResponse { ErrorResults }`,
   `REA_kernel@623250f …/Attributes/RuleSetValidationFilter.cs:35-57`) has neither key, so the rule
   editor's messages do not change; a framework `ProblemDetails` from any endpoint now shows its
   `title` instead of axios's 「Request failed with status code …」.
3. The wire form of the dictionaries. The pass upper-cases each key's first letter: `dayTiers`
   `{ weekend: 20 }` is sent `{ "Weekend": 20 }` while `scope.day` keeps the value `weekend`; `params`
   `levelOptions` → `LevelOptions`, `field` `level` → `Level` (B L81 shows the latter two). It is
   lossless for the ui (ten of ten mock sets come back identical; no key the ui writes starts upper
   case), but a kernel-side evaluator reading the stored document must match `DayTiers` keys to
   `Day` values case-insensitively. A question for the owner, below.

## Writes
`REA_UI (feature-addOn-extra)` — the owner's choice (2026-11-25): the branch of plan
ui-addon-department-options, already merged (`66aaf3b`), whose tip is `9180866` = `develop` =
`origin/develop` (over `2843adf` it removes `docs/` and `exports/` only: `src`, `tests` and `mock` are
identical, so the `@2843adf` citations above hold). Two commits on it. Nothing in `REA_kernel`
(read-only).

## Style
Conform to what is there: the API module stays a thin wrapper over `request.js`, the fallback sits in
`formatErrorResponseV1` and nowhere else, the mock stays a pure in-memory `handle` reusing
`validateRuleSet`, tests mirror source paths (`tests/unit/api/modules/addOn.test.js` new, shaped like
`validationJob.test.js:1-8`), 100-column lines. No new module, no shared error type, no null stripping
in the mock, the seeds' `rs-…` ids kept, the copy / validate / evaluate mock routes kept (YAGNI: the
copy dialog stays in the code, unreachable).

## Steps
1. `feat(add-on): 加成設定改接 kernel AddOnConfig（/Current、POST 陣列、ApiErrorResponse）`
   - `src/api/interceptors.js:8` adds `AddOnConfig` to the comment's list; `:14-15` becomes
     `/^\/api\/v1\/(RuleSchema|RuleSet|[Oo]ptions|ValidationJob|ClaimResult|PayItem|AddOnConfig)(\/|\?|$)/`.
   - Ruling 3 (below): `src/api/caseTransform.js:38-54` `deepTransformKeys` takes a fourth argument
     `verbatimKeys`; when `verbatimKeys` names `lcFirst(key)` and the value is a plain object, the
     result gets `{ ...value }` instead of the recursion; `deepPascalizeKeys(input, valueKeys = null,
     verbatimKeys = null)` passes it through (`deepCamelizeKeys` unchanged: `lcFirst` leaves a
     lower-case code as it is, so there is nothing to undo on the way back); the header comment (`:4-8`)
     gains 「verbatimKeys 指定的 key，其物件值的 key 原樣保留（dict key 本身是代碼值時）」. In
     `interceptors.js`, after `FIELD_VALUE_KEYS` (`:17`):
     ```js
     // dayTiers 的 key 是日別代碼，須與 scope.day 的值同形（weekend），送出時不轉大小寫；
     // 待 kernel 的 AddOnEvaluate 試算以忽略大小寫比對 DayTiers 時，連同 verbatimKeys 一併移除。
     const VERBATIM_KEYS = ['dayTiers'];
     ```
     and `:22` becomes `deepPascalizeKeys(config.data, FIELD_VALUE_KEYS, VERBATIM_KEYS)`. Only
     `dayTiers`: `feeTiers` keys are digits the pass never touches, and `params` keys are field names,
     PascalCase by the kernel's convention (B L81).
   - `src/api/modules/addOn/index.ts`: `getAddOnConfig` asks
     `` `${ADD_ON_CONFIG_URL}/${encodeURIComponent(orderCode)}/Current` `` with `{}` params, comment
     「取醫令的現行設定（共用醫令任一個皆可）；查無（404）不是錯誤，回 data null」; `saveAddOnConfig`
     becomes
     ```ts
     // 批次 upsert（目前一次一筆）：body 為陣列、回應與請求同序；revision 不符 409、檢查失敗 400
     export const saveAddOnConfig = async (
       ruleSet: AddOnRuleSet
     ): Promise<ApiResponse<AddOnRuleSet>> => {
       const response = await request.Post(ADD_ON_CONFIG_URL, [ruleSet]);
       return response.result ? { ...response, data: response.data[0] } : response;
     };
     ```
     and `AddOnValidationError` leaves its import. `types.ts` `AddOnRuleSet` gains
     `createdAt?: string` and `updatedAt?: string` under 「伺服器管理；存檔原樣送回，後端忽略」 (B L53).
   - `src/api/request.js:98-104`:
     ```js
     // 舊版錯誤: 以一般 message/status 為主；kernel 的 ApiErrorResponse 沒有 message，改讀 errors[0]、title
     const formatErrorResponseV1 = (payload, err) => ({
       result: false,
       data: '',
       message: payload?.message ||
         (Array.isArray(payload?.errors) ? payload.errors[0]?.message : '') ||
         payload?.title || err.message || '請求失敗',
       rtnCode: err.response?.status
     });
     ```
   - `mock/index.js:233`: the body is `deepCamelizeKeys(await readBody(req), ['field'])`.
   - `mock/addOnApi.js`: `CONFIG_PATH` (`:7`) takes `Current` as an action; the `error` helper (`:9`)
     becomes `apiError(status, title, errors = [])` → `{ traceId: 'mock', status, title, errors }`,
     used by every route; `GET ?OrderCode=` (`:68-72`) is replaced by `GET …/{code}/Current` (404
     「查無加成設定」) and `PUT …/{id}` (`:73-85`) by `POST /api/v1/AddOnConfig`: an empty or
     non-array body, or any `validateRuleSet` error, → 400 「加成設定未通過檢查」 with the error-severity
     entries as `{ code, path, message }`; a `revision` different from the stored one (0 when none) →
     409 「加成設定版本衝突」, `errors: [{ message: '設定已被更新，請重新載入' }]` (O L60); otherwise each
     set is stored with `id = id ?? orderCode`, `revision + 1`, `createdAt` kept or now, `updatedAt` now,
     no `effectiveEnd`, and the array is returned in request order.
   - Tests: `tests/unit/api/interceptors.test.js` after `:46-50`, an AddOnConfig case (array body,
     `params` keys and `field` values PascalCased, `dayTiers: { weekend: 20 }` sent as
     `DayTiers: { weekend: 20 }`); `tests/unit/api/caseTransform.test.js` after `:142-156`, a
     `verbatimKeys` case (the named key's object keeps its keys, its siblings convert, a non-object
     value under the name is untouched); `tests/unit/api/modules/request.test.js` after
     `:181-201`, an `ApiErrorResponse` case (→ `errors[0].message`) and a `ValidationProblemDetails`
     case (→ `title`); new `tests/unit/api/modules/addOn.test.js` — the `/Current` URL, 404 → `data: null`,
     `POST` of `[ruleSet]` returning `data[0]`, a 409 passed through; `tests/unit/mock/addOnApi.test.js`
     `:7-27` rewritten for `/Current` and `POST` (409, 400 with `errors`, `revision + 1`, no `effectiveEnd`).
2. `feat(add-on): 本期 kernel 無複製 API，隱藏「複製…」按鈕` — `AddOn.vue:61` gains
   `v-if="copyEnabled"` with `const copyEnabled = false; // kernel 本期無 /copy（加成設定規格「不做」）`;
   `tests/unit/views/addOn/AddOn.test.js` asserts the button is absent.
3. `npx vitest run`, `npm run lint`, against the counts taken before step 1; `Shipped:`; add-on › The
   kernel contract and › API and mock re-cited.

## Done when
- The tests and lint pass as in step 3.
- Owner, `npm run dev` (mock): select 00105B, add a sub-item, save, reload the page — the same set
  comes back, 規則生效 reads 「… 至 -」; save the same set from two tabs — the second shows 版本衝突 with
  「設定已被更新，請重新載入」; no 複製… button.
- When a kernel build serves AddOnConfig: F's 本期 acceptance list (F L66-73) on the page against it,
  after its code is read and this plan amended where it differs. `Verified:` waits for that.

## Rulings and the open question
1. Ruling (owner, 2026-11-25): AddOnConfig goes on the kernel's `demo`, the branch the ui already
   follows (ruling 2026-11-19, index). So B's EF form of `RuleSet` (B L278-300, L326) is the one its
   target branch has (`demo@623250f ClaimValidatorDbContext.cs:40-46`).
2. The owner relays to the architect that `develop` stores RuleSet through the MongoDB driver since
   2026-11-20 (add-on › The kernel contract), so 「比照 RuleSet」 changes meaning once `demo` takes it.
3. Ruling (owner, 2026-11-25) — the `DayTiers` key case (gap 3). Unchanged, one `item` of the mock's
   P8447C (`mock/addOnData.js:157-158`) leaves the ui as `Day: ["weekend", "holiday", "disaster"]`
   with `DayTiers: { "Weekend": 20, "Holiday": 20, "Disaster": 30 }` and is stored so (B L13: keys
   stored as received); the ui's own evaluator looks a case's day up in `dayTiers` by exact key
   (`evaluate.js:59-61,66`), and a kernel 試算 doing the same would find nothing. Nothing this phase
   reads it: the kernel's structure check copies `validate.js` (B L228-241), which never compares `day`
   values with `dayTiers` keys, and 試算 is 「不做」 (O L31). Decided: the ui sends `dayTiers` keys
   verbatim (step 1, `VERBATIM_KEYS`), so the stored key equals the value and the kernel's future 試算
   has nothing to remember. The exception is temporary by design: once that 試算 exists and compares
   ignoring case, plan ui-addon-daytiers-case removes it; the code comment says so. `feeTiers` keys are
   digits and `params` keys are names (`LevelOptions`, B L81), so `dayTiers` is the only entry.

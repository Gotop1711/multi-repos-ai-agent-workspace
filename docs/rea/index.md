# rea

REA (三代健保 rule engine): a schema-driven rule editor (`REA_UI`) renders rule dialogs from the kernel's `GET /api/v1/RuleSchema` (`REA_kernel`, .NET, a static versioned registry of rule codes) and saves `RuleNode`s back; the retired prototype UI (`REA_PROTO`) is the reference the project manager wants the editor to match, code by code — its forms, that is: where the two define the same thing differently the kernel's meaning is primary (terms). Fleet: `catalog/repos.yaml`; cite with `./workspace.sh cite`.

**Where it runs (owner, 2026-11-16; probed again 2026-11-19).** The customer's intranet demo site
is the project's main host: the kernel's `demo` branch (`GET /api/v1/PayItem`) and the hand-built
ui image (the PayItem reading); it does not call the Payment snapshot. `210.59.250.145` is the
only host outside the intranet: its `:8080` is an nginx gateway, `/dev/api/…` from the `develop`
kernel (no PayItem), `/demo/api/…` from `demo` (PayItem 500 there; rea-kernel › Pipeline); `:8081`
is the ui pipeline's build of `develop@e64940f` (pipeline #9273) proxying to the `demo` kernel.
Ruling (owner, 2026-11-19): the ui follows the kernel's `demo` only — one branch, `develop`, its
`/api` upstream the `demo` kernel's container (plan ui-api-upstream). Late that evening the owner had 支付標準 temporarily read from the Payment snapshot again
(`develop@b7a9839`, pushed); on 2026-11-20, the kernel's PayItem Oracle access fixed,
`REA_UI@bd068c8` (local) reverts it — the PayItem reading stands, the snapshot has no ui consumer
(plan ui-payitem-snapshot-fallback, abandoned as decided).

## Modules
- [rule-editor](rule-editor.md) — how a served schema becomes a form (the UI map, sub-group overrides) which stored `RuleSet` fields it reads, and how the form becomes the saved `Main`
- [rule-codes](rule-codes.md) — codes with a UI-map entry (202, 205/206, 303-306); 105 unmapped
- [terms](terms.md) — vocabulary rulings: the prototype's blank-style labels, the 類別 option order
- [field-map](field-map.md) — every dialog field enumerated, kernel name against ui name, and the names with no counterpart
- [ruleset-api](ruleset-api.md) — the `RuleSet` round trip: the row `GET` returns, what the ui reads of it and never reads, the dev store's provenance and quirks 
- [rule-schema-api](rule-schema-api.md) — the `GET /api/v1/RuleSchema` contract itself: the envelope, every object and key, how to read the swagger page and its example, what the kernel fills in and what the ui ignores
- [nhia-frontend-standard](nhia-frontend-standard.md) — the NHIA front-end rule the ui must meet: BFF-only API, Element Plus, Module Federation, the validate module, colours and layout
- [scope-conditions](scope-conditions.md) — 檢核範圍: each of the thirteen conditions as first level → helper menus → end level, and which layer is hard-coded, from `PXXT_CODE`, or typed
- [bff](bff.md) — the BFF the regulation requires and the ui lacks: the rules, today's direct nginx proxying to two backends, the target, open questions
- [nhia-ui-design](nhia-ui-design.md) — 附件二 介面設計規範, item by item: frame, colours, buttons, ROC date inputs, dialogs, paging
- [ui-deployment](ui-deployment.md) — the ui's Docker image, nginx routes, build modes and GitLab pipeline, and the manual image check 
- [nhia-regulation](nhia-regulation.md) — the NHIA regulation as a whole: the chapters that bind the ui and the BFF, figures that contradict the text, how the source and its pictures are held
- [declare-verify](declare-verify.md) — the prototype's back end, end to end: authoring endpoints, how a saved rule compiles to a RulesEngine tree (15 rule kinds, 10 scope conditions), the validation job, what surprises
- [validation-job-api](validation-job-api.md) — the kernel's `POST`/`GET /api/v1/ValidationJob`: the `ClaimBatchKey` body, the `[{ id }]` answer, the OData read and its 500 on jobs written before 2026-11-12 (`demo`, open); `ClaimResult`; the serial worker and the recovered-`Pending` job
- [validation-result](validation-result.md) — the 檢核結果 tab: what it shows of a kernel `ClaimResult`, that it runs on four demo rows, and what no endpoint serves yet
- [translator](translator.md) — the kernel's translator: which codes (201, 203, 204, 301) and conditions (twelve of thirteen) translate, what the ETL needs filled, what an untranslated row does
- [add-on](add-on.md) — the 加成 tab: panes, tiers, groups; `AddOnConfig` spec, mock only
- [payitem-api](payitem-api.md) — the kernel's `GET /api/v1/PayItem` (`demo`, 2026-11-04): a bare array of `PayItem`, 50 by default, `$top` ≤ 200, no `$count`, no rule dates; key by key against the old `Detail/Get` row and the kernel team's spec; served on the intranet demo site only
- [ui-lint](ui-lint.md) — the ui's lint and format against the regulation: ESLint, Prettier 3.6.2

## Repositories
- [rea-ui](rea-ui/index.md) — `REA_UI`: run, test, entry points; the owner's `debug-ui` branch
- [rea-kernel](rea-kernel/index.md) — `REA_kernel` (read-only): where the schema and each code live, the validators, the store, the pipeline
- [rea-proto](rea-proto/index.md) — `REA_PROTO` (read-only): the template defining the desired forms
- [rea-proto-be](rea-proto-be/index.md) — `REA_PROTO_BE` (read-only, no upstream): `NhiDeclareVerify` — run, what each mode needs, entry points, storage, who calls it
- [rea-proto-data-creator](rea-proto-data-creator/index.md) — `REA_PROTO_DATA_CREATOR` (write, no upstream): Node.js; 15 採集規則 → one body file per rule kind, kernel or prototype
- [rea-proto-payment-snapshot](rea-proto-payment-snapshot/index.md) — the frozen Payment service on App Platform; no consumer since 2026-11-18 (ui-deployment › The pipeline)

## Plans
- [translated-rule-names](plans/translated-rule-names.md) — draft: a named leaf's engine rule names no longer match the kernel's own result parser (a request) 
- [ruleset-unread-fields](plans/ruleset-unread-fields.md) — draft: five top-level fields and the leaf `Name` go unread; leave, `$select`, or drop `TranslatedRules` (a kernel request) 
- [bff](plans/bff.md) — draft: a separate BFF project between the ui and its two backends; the owner names the repository and the stack first
- [ui-design-conformance](plans/ui-design-conformance.md) — draft: assess, then fix, the ui's screens against 附件二; after the BFF
- [federation-remote](plans/federation-remote.md) — draft: the ui becomes a Federation remote and drops its own frame; the shell's team must answer first
- [rea-proto-data-creator-setup](plans/rea-proto-data-creator-setup.md) — shipped `REA_PROTO_DATA_CREATOR@bb32f77`: the new project that turns Oracle table exports into `Rule/Save` bodies the prototype back end compiles and checks; awaits the owner's post and check
- [rea-proto-data-creator-acceptance](plans/rea-proto-data-creator-acceptance.md) — draft: the owner's list — the acceptance run on the Azure host that ends in the setup plan's `Verified:`, the remote, 205/206 on every 醫令 (recorded), and the six rule kinds without rules (303–307, 401)
- [reference-groups](plans/reference-groups.md) — shipped `REA_UI@82908a2`, `@7bfff25`: the 2026-09-29 `Reference` shape round-trips, 203's `Disabled` dates unpickable
- [rea-proto-data-creator-kernel](plans/rea-proto-data-creator-kernel.md) — shipped `REA_PROTO_DATA_CREATOR@b059b56`: `--target kernel`; awaits the owner's post of `r203.json`
- [ui-layout-routing](plans/ui-layout-routing.md) — shipped `REA_UI@9e92dba` on `feature-layout-routing-refactor`: the five tabs are child routes of `/` under a real layout, the 加成 guard a route guard; awaits the owner's check and merge
- [hospital-data-upload](plans/hospital-data-upload.md) — shipped `REA_UI@652f853`…`@bdd28ec`, re-wired at `@442ef39`: CSV rows → `POST /api/v1/ValidationJob`
- [ui-scope-option-flags](plans/ui-scope-option-flags.md) — draft: 檢核範圍 dropdowns ignore the kernel's option `Disabled` (類別 04 群組 saves untranslatable); mock still the 2026-09-17 shape 
- [ui-202-employment-type](plans/ui-202-employment-type.md) — draft: 202 專兼任 + 專任查核對象
- [ui-no-prototype-references](plans/ui-no-prototype-references.md) — draft: no prototype mentions
- [ui-validation-result-fee-ym](plans/ui-validation-result-fee-ym.md) — shipped `3cb65b7`
- [ui-api-upstream](plans/ui-api-upstream.md) — shipped, deployed: `/api` upstream a run-time value, `:8081` → `demo` kernel
- [ui-upload-drawer-payment-only](plans/ui-upload-drawer-payment-only.md) — shipped `REA_UI@147c44d` on `feature-upload-drawer-payment-only`: the 申報資料上傳 button and drawer are on the 支付標準 page only, before 查詢條件 (owner, 2026-11-20/23); awaits the owner's dev check, merge and `Verified:`
- [ui-addon-department-options](plans/ui-addon-department-options.md) — shipped `REA_UI@d6c9f9c`: 加成's 就醫科別 has all 50 kernel codes
- [ui-addon-level-evaluation](plans/ui-addon-level-evaluation.md) — draft: 加成小計 ignores 層級別 (a 00105B rule set reads 87.0% where no case passes 70)
- [ui-addon-kernel-api](plans/ui-addon-kernel-api.md) — shipped `11ce8e0`: 加成 on `AddOnConfig`
- [ui-addon-daytiers-case](plans/ui-addon-daytiers-case.md) — blocked: the `dayTiers` exception
- [ui-main-setting-205-306](plans/ui-main-setting-205-306.md) — shipped `5bad34c`, `83707f6`: 205/206/305/306
- [ui-lint-conformance](plans/ui-lint-conformance.md) — shipped `b73cf2f` (local): eslint pin, Prettier
- [ui-210000-oth-modules](plans/ui-210000-oth-modules.md) — shipped `REA_UI@81e8b8d` (local): 同模組群組 且／或 (merge or read-only at load), 群組核減代碼, the 101/103/203/305 entries, 主設定 inline rows; the kernel half is in no branch; awaits the owner's look in a browser

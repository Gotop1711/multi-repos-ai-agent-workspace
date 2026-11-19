# rea / rea-ui

Repository `REA_UI` (`projects/ui`, access `write`) — Vue 3 schema-driven rule editor for 三代健保 REA: rule dialogs render from `GET /api/v1/RuleSchema`, the edited rule becomes a `RuleNode`. Cited at `REA_UI@442ef39` (`develop`; layout facts below at `04016d3` where marked; 支付標準 and routing lines at `@6503895`, unchanged at `develop@298d56c`); deployment lines at `@2d2c40e`, now on `develop`.

- **Branches (2026-11-19).** `feature-addOn-refurbish` = `be853ff`, the 加成 rebuild over
  `develop@b7a9839` (plan ui-addon-refurbish, shipped, unpushed). `develop` = `b7a9839` (local;
  plan ui-payitem-snapshot-fallback: the revert `6f42060` of `develop_revert-old-payment`
  re-applied, 支付標準 from the snapshot again, temporary) over `origin/develop` = `e64940f`
  (pushed, pipeline #9273 green), four over `298d56c`: `4ab29b0`, `25a9aec`, `09b8d66` (tip of the
  `demo` branch, deleted local and remote on 2026-11-19), `e64940f` (plan ui-api-upstream,
  ui-deployment). `298d56c` merges `debug-cicd@9f38f76` (registry-free CI, smoke test without the
  PayItem probe) and `feature-ui-rule-101-308` (309, inline labels, condition trees) over
  `6503895` (plan ui-payitem-api) over `4ae7291` over `442ef39`: `git log` has the chain. Rulings
  of 2026-11-19 (owner): no develop/demo split, no two-flavour build — one branch, the ui follows
  the kernel's `demo` only. `feature-nhi-deployment` and its `_bak` copies were deleted on
  2026-11-05 on the owner's word (ui-deployment › NHIA VM handoff); `git branch -r` lists the
  debug and colleagues' branches, a second remote `gotop1711` (gitlab.com) holds
  `develop@bdd28ec`.
- **Layout.** `src/layouts/DefaultLayout.vue` is a page, not a layout: the route component of `/` (`src/router/index.js:4-8`), with no `<router-view>`, embedding `Payment.vue`, `AddOn.vue` and `ValidationResult.vue` in three of five `el-tab-pane`s (`DefaultLayout.vue:17,38-41,48`; the fifth, 檢核結果, since `ae5a379` — validation-result); the 加成 dirty guard is the tabs' `:before-leave` (`:8`). `/payment` renders `Payment.vue` bare, outside the frame (`index.js:9-13`), and nothing in `src/` navigates to it. `src/router/subSystemRouter.js` is a second, unused route table. All three are the scaffold (`f7a2f0f`); the fix is plan ui-layout-routing (nhia-frontend-standard › Architecture). The right aside holds an `Upload` button and the layout's own `<el-drawer>` (申報資料上傳, `rtl`, 40%, `destroy-on-close`, a local `isRightDrawerVisible` ref) around `src/components/HospitalDataUploadPanel.vue` (`DefaultLayout.vue:53-69,84`, `@442ef39`). Ruling, the owner's by revert (2026-10-16/19, plan ui-right-drawer abandoned): no app-wide drawer — the module-scoped composable `useRightDrawer.js` and host `RightDrawer.vue` shipped at `7d13a95`/`b7e7073` are gone since `4c70cb7`/`a33fcbf`; a drawer belongs to the page that owns its state, as `ValidationResult.vue:379-380` also does. The panel (`@180231a`; host-agnostic, it only emits `close`; the owner's style `@69266f1`): a 院所資料 CSV parsed by `src/utils/hospitalData/csv.js` into `ClaimBatchKey` rows, posted through `src/api/modules/validationJob/` (validation-job-api).
- **Deployment.** The image (plan nhia-vm-ui-routing, verified 2026-11-16 and done) is for the
  closed NHIA VM: compose publishes `8082:80`, and the image proxies every `/api/*` to
  `API_UPSTREAM`, default `nhi-claimvalidator:8080` (plan ui-api-upstream; `deploy` sets the
  `demo` kernel's container for `:8081`). From `8bab437` (plan ui-payitem-api) to `e64940f` the ui
  read 支付標準 from the kernel's `GET /api/v1/PayItem` (payitem-api › The ui's reading) — 404
  from the `develop` kernel, 500 from `demo` on the dev host. **Since `b7a9839` (local)** the
  snapshot location, proxy entry and variable are back — `templates/default.conf.template:13-21`,
  `vite.config.js:60-64`, `.env.development:7` — and the 支付標準 views call `POST
  /api/v1/Payment/Item/Get` / `Detail/Get` (`src/api/modules/payment/index.ts:19,29`) through
  `src/stores/payment.js`. The smoke test stops after 首頁 and the `/api` proxy (`9f38f76`).
  Image, routes, pipeline and handoff: ui-deployment.
- **Run / test.** `npm run dev` (`:5173`; `VITE_USE_MOCK=true` serves `mock/rulesData.js` (the PayItem mock `mock/payItemData.js` of `6503895` is gone at `b7a9839`; `/api/v1/Payment/` goes to `VITE_DEV_PAYMENT_PROXY_TARGET`); otherwise every `/api` path goes to `VITE_DEV_PROXY_TARGET`, `.env.development:4-6`, `vite.config.js:55-63` at `@6503895`); `npx vitest run`; `npm run lint` (`eslint ./src`, `max-len` 100).
- **Entry points.** `src/views/rules/RuleEditorDialog.vue` (save), `src/views/rules/MainSetting.vue` (the form and its dynamic rows), `src/utils/rule/ruleUIConfig.ts` (the UI map, `SubGroupInput`), `src/utils/rule/ruleSchemaUtils.js` (schema → form, `collectMainPayloadFields`), `src/utils/rule/ruleNodeUtils.js` (`RuleNode`), `src/api/modules/rules/index.ts` (API client, field-id lowering), `src/api/modules/validationJob/index.ts` (jobs), `src/api/modules/payment/index.ts` (支付標準, the snapshot's two POSTs) with `src/stores/payment.js` (`@b7a9839`; the PayItem modules of `6503895`–`e64940f` are in `git log`), `src/views/rules/RuleShows.vue` (read view), `src/views/ValidationResult.vue` (the 檢核結果 tab on demo rows) with `src/utils/validationResult/claimResult.js` (its pure filters, counts, labels and the demo 核減 mapping).
- **Folders.** The regulation defines `helpers/` and `utils/` identically (nhia-frontend-standard › Project
  layout); the repo's own split is dependency direction: `src/helpers/` holds domain-free leaf modules
  (`date.js`, `validation.js`, the generic `csv.js` since `@652f853`, and `file.js` — JSON download,
  clipboard — since `@ae5a379`) imported by views and by
  `src/utils/*` (`rule/inputTypeConfig.js:1`, `rule/ruleNodeUtils.js:4`, `hospitalData/csv.js:9`), never the reverse; `src/utils/` is domain code by feature (`rule/`, `payment/`,
  `addOn/`, `hospitalData/`, `validationResult/`) plus `common.js` (`toArray`, `generateUniqueId`); a drawer panel is an ordinary component, placed by the owner (`components/` root, 2026-10-07); a view's own sub-components, theme and demo data sit beside it in `src/views/<view>/` (`views/validationResult/`, binghan60's placement at `@ae5a379`, as `views/payment/` before it). `src/api/caseTransform.js` is the axios
  boundary's PascalCase↔camelCase pass, imported only by `api/request.js:2`, `api/interceptors.js:5`,
  `api/modules/rules/index.ts:3` and `mock/index.js:6`; its request pass covers only the kernel paths named in
  `api/interceptors.js:14-15` (RuleSchema, RuleSet, options, ValidationJob since `@7827302`; PayItem and the shared `src/api/odata.ts` helper only from `@c6b60b6` to `e64940f`); under the BFF rule that
  reshaping leaves the ui (bff › what a BFF would own), so it stays in `api/`. (`REA_UI@442ef39`)
- **Integration.** Consumes the kernel's schema (rea-kernel) and follows the prototype's layouts (rea-proto); see rule-editor and rule-codes.
  Ruling (owner, 2026-10-20, in session): `REA_PROTO` is legacy, and the ui's codebase never names it,
  neither as "proto" nor as "prototype"; a comment states what the ui took from it as the kernel's or
  the ui's own fact. At `@4909dc7` seventeen comment and test-name lines still do (`src/utils/rule/
  ruleUIConfig.ts`, `tests/unit/utils/rule/ruleSchemaUtils.test.js`, two add-on lines); plan
  ui-no-prototype-references.

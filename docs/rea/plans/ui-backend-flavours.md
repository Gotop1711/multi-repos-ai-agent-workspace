# rea — ui-backend-flavours: one ui, a build-time 支付標準 source, two pipeline processes

Status: abandoned
Abandoned: 2026-11-19 — decided: no build-time 支付標準 source switch and no second pipeline process; withdrawn by the owner the day it was drafted (in session)

## Goal
Owner's instruction, 2026-11-19, in session: the kernel runs as two versions — its `develop` on the
dev host `210.59.250.145` and its `demo` on the customer's intranet demo site — and `REA_UI` is to
handle both through two kinds of build and CI/CD process, not two lines of code. For the ui the two
kernels differ in one thing: `demo` serves `GET /api/v1/PayItem` and `develop` does not (payitem-api
› Where it is served; `210.59.250.145:8081/api/v1/PayItem?$top=1` → 404 through the ui's proxy on
2026-11-19). RuleSchema, RuleSet, Options and ValidationJob are on both. So a **flavour** is where
支付標準 comes from: `kernel` — the PayItem reading of `REA_UI@298d56c` — or `snapshot` — the two
`POST /api/v1/Payment/*` lookups of `REA_PROTO_PAYMENT_SNAPSHOT` on App Platform, as the ui read
them at `4ae7291` (rea-proto-payment-snapshot; `/healthz` 200 on 2026-11-19). After this plan one
codebase builds either flavour from one build argument, and the pipeline runs two processes keyed
by branch as the kernel's does (`REA_kernel@c0c70a5 .gitlab-ci.yml:93-137`): `develop` → the
snapshot flavour onto the dev host; `demo` → the kernel flavour as the intranet handoff archive and,
beside the kernel's own `demo` container, a demo deployment on the runner host.

It supersedes plan ui-demo-develop-split (two diverging branches). What landed of it: `9f38f76` (no
PayItem probe) and the merge `f04d281` are on `origin/develop` since the owner's push of `298d56c`
(2026-11-18, with the 309 rule work); the revert `6f42060` is **not** — it sits on the local branch
`develop_revert-old-payment` only, and `demo` (`f04d281`) is local and behind. So the dev host's
pipeline deployed a PayItem ui on `:8081` (app-env production; `/api/v1/RuleSchema` 200,
`/api/v1/PayItem?$top=1` 404, `POST /api/v1/Payment/Item/Get` 404 — read-only probes, 2026-11-19):
its 支付標準 screens fail there today. That plan awaits the owner's `Abandoned:` line (decided: one
codebase, two flavours — this plan); the module facts it changed are refreshed by this session.

## Writes
`REA_UI (develop)` — then `demo` is fast-forwarded to `develop` by the owner (`git merge --ff-only`),
so the two branches never differ in code; the branch name only selects the pipeline process. Files:
`Dockerfile`, `frontend.conf` → `frontend.conf.template`, `nginx/payitem-source.kernel.conf` and
`nginx/payitem-source.snapshot.conf` (new), `vite.config.js`, `.env.development`, `.gitlab-ci.yml`,
`README.md`; `src/api/modules/payItem/{index.ts,kernel.ts,snapshot.ts,types.ts}`,
`src/composables/usePayItemSearch.js`, `src/components/common/OrderCodes.vue`; `mock/index.js`,
`mock/payItemData.js`; tests under `tests/unit/api/modules/payItem/`, `tests/unit/composables/`,
`tests/unit/components/common/`, `tests/unit/mock/`. No push (the owner pushes); nothing in the
kernel or the snapshot.

## Design
### The switch
`VITE_PAYITEM_SOURCE` = `kernel` (default) | `snapshot`. Vite inlines `import.meta.env.VITE_*` at
build time, so one comparison in `src/api/modules/payItem/index.ts` decides which module's two
functions are exported, and the other branch is dead code in the bundle. The value arrives three
ways: `Dockerfile` `ARG PAYITEM_SOURCE=kernel` + `ENV VITE_PAYITEM_SOURCE=$PAYITEM_SOURCE` in the
build stage (`Dockerfile:1-7`; the default keeps `docker build .` = the intranet image, ui-deployment
› NHIA VM handoff); `.env.development` sets `snapshot` for `npm run dev`, because its proxy target
is the dev host's kernel (`.env.development:4`); a shell `VITE_PAYITEM_SOURCE=kernel npm run dev`
overrides the file (Vite: process env wins over `.env.*`).

### nginx
The kernel flavour needs no route but `/api/` → the kernel (`frontend.conf:9-14`); the snapshot
flavour needs the `location /api/v1/Payment/` block of `4ae7291 frontend.conf:13-21` in front of it
(longest prefix wins; `proxy_ssl_server_name on` for App Platform). So the runtime stage copies
`nginx/payitem-source.${PAYITEM_SOURCE}.conf` to `conf.d/payitem-source.conf` (the `ARG` re-declared
in that stage) and the server block gains `include conf.d/payitem-source.conf;` before `location
/api/`; the kernel file holds one comment line. The dev server mirrors it: `vite.config.js:55-63`
regains the `'/api/v1/Payment/'` entry → `VITE_DEV_PAYMENT_PROXY_TARGET` of `4ae7291
vite.config.js:60-64`, `.env.development:6` — added only when the source is `snapshot`, so the
kernel dev server has no Payment route.

The upstream name becomes a run-time setting: `frontend.conf` is renamed `frontend.conf.template`,
`set $backend_upstream http://nhi-claimvalidator:8080` reads `${API_UPSTREAM}`, the file is copied to
`/etc/nginx/templates/default.conf.template` (rendered to `conf.d/default.conf`, the file the
Dockerfile overwrites today, `Dockerfile:11`), and the Dockerfile sets `ENV
API_UPSTREAM=http://nhi-claimvalidator:8080`. The nginx image's entrypoint renders
`templates/*.template` with `envsubst` for the variables present in the environment only, so
nginx's own `$uri` / `$backend_upstream` are untouched and every deployment that names the kernel
`nhi-claimvalidator` (the VM compose, the dev host) runs unchanged; the demo deployment below passes
`-e API_UPSTREAM=http://nhi-claimvalidator-demo:8080`, the kernel's demo container
(`REA_kernel@c0c70a5 .gitlab-ci.yml:13,136`). Without this the demo flavour could not be deployed
beside the kernel's demo on the runner host at all.

### The API module
```
src/api/modules/payItem/
  index.ts     the switch — exports searchPayItems and suggestPayItems from kernel.ts or snapshot.ts
  kernel.ts    GET /api/v1/PayItem: today's getPayItems (index.ts:12-27) plus the OData filters,
               paging and row mapping that sit in the callers today
  snapshot.ts  POST /api/v1/Payment/Detail/Get and /Item/Get: the client of 4ae7291
               src/api/modules/payment/index.ts:16-33, plus the row and page mapping
  types.ts     PayItem (the kernel wire row, as is), PayItemCriteria, PaymentRow (the row the
               templates read — the OrderCodeListItem of 4ae7291 payment/types.ts), PaymentOption
               ({ itemCode, nameZh }), and the snapshot's request and response types
```
The contract both implement — the boundary is the search criteria and the table row, because the
snapshot takes a body, not an OData filter:
- `searchPayItems(criteria, page, size)` → `{ result, data: PaymentRow[], hasNext, message }`.
  kernel: `$filter = buildSearchFilter(criteria)`, `$orderby=OrderCode`, `$top = size + 1`,
  `$skip = (page − 1) · size`; rows `data.slice(0, size).map(toPaymentRow)`, `hasNext = data.length
  > size` — moved from `usePayItemSearch.js:29-53`. snapshot: body `{ itemCodes:
  ensureArray(criteria.itemCodes), keyword, nameZh, nameEn, note, pageNumber: page, pageSize: size }`
  (strings default `''`; `itemCodes` always an array, so an empty search lists every row paged, as
  the kernel's empty `$filter` does — the snapshot's empty-page rule fires on `null` only,
  `REA_PROTO_PAYMENT_SNAPSHOT@e22769a src/handlers.js:83-99`); rows are `data.data` with
  `ruleStartDate` / `ruleEndDate` set to `''` and `ruleDateHistory` to `[]` — the snapshot's
  `0001-01-01` / `9999-12-31` mean "no rule" (`handlers.js:27-28,67-68`) and the real dates come
  from `RuleSet` below; `hasNext = data.hasNextPage` (`handlers.js:72-79`).
- `suggestPayItems(keyword, top)` → `{ result, data: PaymentOption[], message }`. kernel:
  `$filter = buildDropdownFilter(keyword)`, `$select = DROPDOWN_SELECT`, `$orderby=OrderCode`, `$top
  = top`, mapped `{ orderCode, nameZh_tw }` → `{ itemCode, nameZh: nameZh_tw || '' }`
  (`OrderCodes.vue:95-117`). snapshot: `POST Item/Get { keyword }` with `showGlobalLoading: false`,
  `data.slice(0, top)` — `Item/Get` returns every match (`handlers.js:42-47`) and the `4ae7291`
  dropdown cut it to 50 locally.
- Callers. `usePayItemSearch.fetchPage` calls `searchPayItems(lastQuery.value, page, size)` and keeps
  `attachRuleDates` (`:19-27`): `RuleSet` is on both kernels, so both flavours show the kernel's rule
  dates and history — the `4ae7291` ui showed the snapshot's sentinels (`formatRuleDate`,
  `src/helpers/date.js:42-50`, still renders them should one slip through). `OrderCodes.vue` calls
  `suggestPayItems(keyword, MAX_RESULT_COUNT)` and maps `{ itemCode, nameZh }` → `{ id, text }`
  (`:90-93`). The two views and two dialogs on the composable (`Payment.vue:492`, `AddOn.vue:449`,
  `AdvancedSearchDialog.vue:385`, `CopyRuleDialog.vue:390`) do not change.
- `src/utils/payment/payItemQuery.js` and `payItemRow.js` stay where they are (pure; `foldRuleSets`
  and `buildOrderCodesFilter` are also the composable's, for `RuleSet`); `kernel.ts` imports the
  filters and `toPaymentRow` — the first `api/` → `utils/` import in the tree (none at `298d56c`),
  accepted because the alternative is the switch in two callers. The case interceptor's kernel
  pattern (`src/api/interceptors.js:14-15`) is unchanged: the snapshot speaks camelCase both ways.

### The dev mock
`mock/index.js` also answers `POST /api/v1/Payment/Item/Get` and `/Detail/Get` from the 60 rows of
`mock/payItemData.js`, in the snapshot's shapes (`handlers.js:42-47` → `[{ itemCode, nameZh }]`
filtered by keyword over `OrderCode` / `NameZh_tw`; `:50-79` → the page envelope of rows mapped to
the `PaymentRow` names), so `VITE_USE_MOCK=true npm run dev` works under either source and a
developer flips one variable, not two. Without it the mock would fail 支付標準 under the file's
`snapshot` default.

### The pipeline (`.gitlab-ci.yml`)
Two processes keyed by `$CI_COMMIT_BRANCH`, the kernel's shape (`REA_kernel@c0c70a5
.gitlab-ci.yml:93-137,156-179,211-`), written once as hidden templates `.build`, `.deploy`, `.smoke`,
`.notify` that the jobs `extends` with their `variables` — the owner's DRY rule for the ui; the
kernel duplicates its jobs.

| | **dev process** — `develop` | **demo process** — `demo` |
|---|---|---|
| build | `--build-arg PAYITEM_SOURCE=snapshot`; tags `vue-frontend:dev`, `:$CI_COMMIT_SHORT_SHA` (today's `build`, `:85-92`) | default `kernel`; tags `vue-frontend:demo`, `:demo-$CI_COMMIT_SHORT_SHA` |
| archive | — | `docker save vue-frontend:demo \| gzip > vue-frontend-demo-$CI_COMMIT_SHORT_SHA.tar.gz` + `sha256sum` → job artifacts, `expire_in: 2 weeks`: the intranet handoff of ui-deployment › NHIA VM handoff, built by the runner (`linux/amd64`) instead of by hand |
| deploy | `vue-frontend` on `$APP_HOST_PORT`, network `med3_cluster_network` (today's `deploy`, `:94-111`) | `vue-frontend-demo` on `$DEMO_HOST_PORT`, `-e API_UPSTREAM=http://nhi-claimvalidator-demo:8080`; environment `demo` |
| smoke | 首頁 200, `/api/v1/RuleSchema` < 500 (today's, `:113-142`), then `POST /api/v1/Payment/Item/Get` `{"keyword":"09001C"}` = 200 | 首頁, RuleSchema, then `GET /api/v1/PayItem?$top=1` = 200 |
| notify | today's, reading `smoke-test` (`:146-189`) | the same reading `smoke-test-demo`, `$DEMO_APP_URL` |

- The 支付標準 probe is keyed to the flavour: the probe the owner struck on 2026-11-17 was red because
  it asked the wrong kernel (job #27629); asked of the right one it is what proves the flavour.
  Strike the two probe lines if a 首頁-and-proxy check is all that is wanted.
- `unit-test` runs for merge requests into `develop` **or** `demo` (`:72-83`; as the kernel's since
  `82dda92`); `check-branch-name` lets `develop` → `demo` through beside `develop` ↔ `production`
  (`:24-70`). CI/CD variables to add in GitLab (environment scope All): `DEMO_HOST_PORT` (e.g. 8083),
  `DEMO_APP_URL`. Unknown from here: GitLab2's maximum artifact size (the gzipped image is tens of
  MB), and whether `nhi-claimvalidator-demo` runs on the runner host — the kernel's `deploy-demo`
  (`849aa88`, 2026-11-19) publishes it on 8082, which did not answer from outside on 2026-11-19; the
  ui demo container starts regardless and answers 502 on `/api` until it does (ui-deployment › nginx).

### Afterlife
The switch is scaffolding for as long as the two kernels differ. When `develop` serves PayItem too,
delete `snapshot.ts`, the snapshot nginx fragment, the mock POSTs, the dev proxy entry, the
variables and the build argument; `index.ts` folds into `kernel.ts`. `API_UPSTREAM` and the two
processes stay.

### Style
Transport in `src/api/modules/payItem/` (one file per source plus the switch), pure code in
`src/utils/payment/`, state in the composable and the component; tests mirror the source paths; the
`4ae7291` client is restored as it was, not rewritten; nothing is mapped the templates do not read;
no runtime flag, no bundle carrying both sources.

## Steps
1. `feat(payment): pick the 支付標準 source at build time` — the module split, `usePayItemSearch.js`
   and `OrderCodes.vue` rewired; tests: `tests/unit/api/modules/payItem.test.js` →
   `payItem/kernel.test.js` (today's three cases on `searchPayItems` / `suggestPayItems`),
   `payItem/snapshot.test.js` (body shape, `itemCodes` as array, sentinel blanking, `hasNext`,
   `slice(0, top)`), `payItem/index.test.js` (`vi.stubEnv('VITE_PAYITEM_SOURCE', …)` +
   `vi.resetModules()` picks the module); `usePayItemSearch.test.js` and `OrderCodes.test.js` mock
   the two new functions. `payItemQuery.test.js`, `payItemRow.test.js` unchanged.
2. `feat(mock): serve the snapshot's Payment/Item/Get and Detail/Get` — `mock/payItemData.js`
   (`queryPaymentItems`, `queryPaymentDetails`, `toDetailRow`), `mock/index.js` routes,
   `tests/unit/mock/payItem.test.js` cases.
3. `build(docker): PAYITEM_SOURCE build arg, nginx fragment per source, API_UPSTREAM at run time` —
   `Dockerfile`, `frontend.conf.template`, `nginx/`, `vite.config.js`, `.env.development`, a 建置
   paragraph in `README.md` (the two variables, the two `docker build` lines). Hand check:
   ui-deployment › Checking the image by hand, run for both flavours; for the snapshot image `curl -X
   POST localhost:18081/api/v1/Payment/Item/Get -H 'Content-Type: application/json' -d
   '{"keyword":"09001C"}'` → 200 from App Platform; for the kernel image `docker exec … nginx -T`
   shows no `/api/v1/Payment/`; `docker run -e API_UPSTREAM=http://x:8080 …` then `nginx -T` shows `x`.
4. `ci: two processes — develop builds the snapshot flavour for the dev host, demo the kernel
   flavour as archive and demo deployment` — `.gitlab-ci.yml`.
5. `npm run lint`, `npx vitest run`, `npm run build` and `VITE_PAYITEM_SOURCE=snapshot npm run build`
   after each commit. Then the owner pushes `develop` (the dev pipeline deploys the snapshot flavour
   on `:8081`), fast-forwards `demo` and pushes it (the archive and the demo deployment), sets the two
   variables, and deletes `develop_revert-old-payment` if nothing else needs it.

## Done when
`docker build .` and `docker build --build-arg PAYITEM_SOURCE=snapshot .` both pass the hand check
and differ exactly as › nginx says; the dev pipeline is green on `develop` and `210.59.250.145:8081`
lists codes in the 醫令代碼 dropdown and pages the 支付標準 table with rule dates from `RuleSet`; the
demo pipeline is green on `demo`, its artifact's `sha256sum -c` passes after download, and
`:$DEMO_HOST_PORT/api/v1/PayItem?$top=1` is 200 once the kernel's demo container is up; `npx vitest
run` and `npm run lint` are clean; `VITE_USE_MOCK=true npm run dev` shows 支付標準 under both values
of `VITE_PAYITEM_SOURCE`; ui-deployment, rea-ui › Deployment, payitem-api › The ui's reading and
rea-proto-payment-snapshot cite the shipped commits.

# rea / ui-deployment

How `REA_UI` is packaged, routed and deployed: the Docker image, its nginx, the build modes and the
GitLab pipeline, and the manual check of the image before a push. It is the deployment to a space
outside NHIA that the repository's files were written for (owner, 2026-09-22), not the NHIA
三代 deployment the regulation prescribes; that one is nhia-frontend-standard › Architecture and bff. Cited at `REA_UI@2d2c40e`; lines marked `@6503895` at `develop` of 2026-11-05, unchanged in these files at `develop@298d56c` (2026-11-18; rea-ui › Branches). This module replaces the repository's own `docs/deployment/docker.md`
(last edited `c96d4d1`, 2026-08-05), removed with the whole `docs/` in `REA_UI@a024004`; every
statement of that file was re-checked against the config at `5721638` and still holds; what it lacked
is added below. Its two neighbours, `research.md` and `research-essence.md`, were a general survey of
AI agents in infrastructure delivery with no fact about this repository, and are not carried over
(`git show 5721638:docs/deployment/research.md` re-reads them).

## The image
- Two stages. `node:22.19.0-alpine3.22` runs `npm ci` then `npm run build -- --mode ${VUE_ENV}`, with
  `ARG VUE_ENV=production` (`Dockerfile:1-7`); `build` is `vite build` (`package.json:11`). Then
  `nginx:1.29.3-alpine3.22` gets `dist` at `/dist`, `frontend.conf` as `conf.d/default.conf` and
  `nginx_header.cfg` beside it, exposing 80 (`Dockerfile:9-14`).
- `.dockerignore` keeps out `README.md`, `.git/`, `.gitignore`, `.gitlab-ci.yml`, `node_modules/`,
  `dist/`, `coverage/`, editor files and `tests/` (`REA_UI@a024004 .dockerignore:1-26`). Two things
  must stay in the context: `mock/`, because `vite.config.js:10` imports it unconditionally even though
  the plugin runs only under `serve` (`vite.config.js:27`); and `.env.*`, because the build reads
  `.env.production` (`a024004 .dockerignore:14`).
- **`develop@4ab29b0` (2026-11-19; plan ui-api-upstream):** `frontend.conf` is
  `nginx/default.conf.template` (`templates/default.conf.template` until the local `ed8bf0c`,
  2026-11-20, which moved it and `nginx_header.cfg` into `nginx/`; container paths unchanged), rendered to `conf.d/default.conf` at container start by the
  nginx image's envsubst, with `API_UPSTREAM` (`ENV` default `http://nhi-claimvalidator:8080`,
  `Dockerfile:10-14`); the `/api/` location is `set $backend_upstream ${API_UPSTREAM}; proxy_pass
  $backend_upstream$request_uri;`, so a value with a path prefix (`…:8080/demo`) works — verified
  against fake backends that day. `.env.development:5` → `…:8080/demo` (`09b8d66`, now on
  `develop`); `.gitignore` ignores `.env*.local`. Everything
  below describes the file at `298d56c`, unchanged in substance.

## nginx routing (`frontend.conf`)
- Every `/api/` path goes to `http://nhi-claimvalidator:8080`, the kernel container on the Docker
  network (`frontend.conf:7-14` at `2a7a7c9`; `:9-14` at `REA_UI@6503895`), path unstripped: the
  kernel routes `/api/*` itself. There is no external Payment upstream since `2a7a7c9` and no
  `/api/v1/Payment/` location at all since `8bab437` (plan ui-payitem-api): the ui reads 支付標準
  from `GET /api/v1/PayItem` through the same proxy. The `4ae7291` block — `location
  /api/v1/Payment/` → `https://rea-payment-snapshot-nw4ns.ondigitalocean.app` with
  `proxy_ssl_server_name on` (`4ae7291 frontend.conf:13-21`), mirrored in `vite.config.js:60-64` /
  `.env.development:6` (`VITE_DEV_PAYMENT_PROXY_TARGET`) — was history until `develop@b7a9839` (local,
  2026-11-19 late evening, plan ui-payitem-snapshot-fallback) re-applied the revert `6f42060`: the block
  is back in `nginx/default.conf.template:13-21` (`proxy_pass $payment_upstream`, SNI on), the
  proxy entry at `vite.config.js:60-64`, the variable at `.env.development:7`; `/api/` keeps
  `API_UPSTREAM`. Temporary: one commit to revert when PayItem works on the deployed host.
- The upstream variable is resolved by Docker's DNS, `resolver 127.0.0.11 valid=10s`
  (`frontend.conf:10-14`). So nginx starts without the backend, answers 502 while it is absent, and
  finds a redeployed backend within 10 s without a restart.
- `= /index.html` is served `Cache-Control: no-cache`, so a browser never keeps an old shell that
  loads removed hashed assets; because a location-level `add_header` cancels the inherited ones, it
  re-includes the CSP (`frontend.conf:17-23`). Everything else is `/dist` with the SPA fallback
  `try_files $uri $uri/ /index.html` (`frontend.conf:25-28`).
- CSP: `default-src 'self'; connect-src 'self'`, scripts `'self' 'unsafe-inline' 'unsafe-eval'`,
  images also `data:` and `blob:` (`nginx_header.cfg:4`). `connect-src 'self'` suffices only because
  the API is a same-origin proxy; a direct browser call to another host would be blocked.
- Request bodies up to 10 MB on the API route (`frontend.conf:10-14`).
- The dev server likewise sends every `/api` path to `VITE_DEV_PROXY_TARGET`, with `changeOrigin`
  and `secure: false` (`vite.config.js:55-63`; target at `.env.development:4`, value not copied here).
  With `VITE_USE_MOCK=false` the mock plugin is off and `/api` really goes out
  (`vite.config.js:27`, `.env.development:5-6`).

## Build modes
- The mode is visible in the page: `index.html:8` writes `<meta name="app-env"
  content="%VITE_APP_ENV%">`, which is `production` or `development` from `.env.<mode>:1`.
- `VITE_API_BASE_URL` is empty in production, so axios calls relative `/api` (`.env.production:2-3`).
- Any `vite build`, whatever its mode, drops `console.*` (`vite.config.js:65-67`; the commit subject
  of `b0cd679` says "only in production builds", the condition is `command === 'build'`). A production
  build also strips `data-test` attributes (`vite.config.js:12-20,31`).
- CI passes no `--build-arg` (`.gitlab-ci.yml:89`), so the dev environment runs a production-mode
  build. An attempt to build `develop` in development mode was made and reverted the same day
  (`1283821`, reverted by `56446f6`, 2026-08-05).

## The pipeline (`.gitlab-ci.yml`)
All jobs run on the runner tagged `med3-developer-runner`; stages test → build → deploy → smoke →
notify (`.gitlab-ci.yml:7-12`).
- `check-branch-name`, on every merge request: into `develop` the source must match
  `^[0-9]+-(feature|debug)` or `^(feature|debug)-`; into `production`, `hotfix-*` or
  `{n}-feature|debug|hotfix`; `develop` ↔ `production` always passes (`.gitlab-ci.yml:20-66`).
- `unit-test`, on a merge request into `develop`: `npm ci`, `npm run lint`, `npx vitest run`, a
  production build (`.gitlab-ci.yml:68-79`).
- On a push to `develop` only: `build` tags the image `vue-frontend:dev` and `:<short sha>` on the
  runner's own Docker — GitLab2 has no Container Registry, so since `c67be4b` (owner, 2026-11-17)
  there is no login, push or pull (`.gitlab-ci.yml:7-10,19,85-92`); `deploy` (GitLab environment
  `dev`) fails if that local image is missing, creates `med3_cluster_network` if missing and replaces
  the container `vue-frontend`, `--restart unless-stopped`, published on `$APP_HOST_PORT`
  (`.gitlab-ci.yml:94-111`); `smoke-test` waits 10 s, then up to three tries of
  `http://172.17.0.1:$APP_HOST_PORT/` for 200, then requires `/api/v1/RuleSchema` below 500 and
  passes (`.gitlab-ci.yml:113-142` at `9f38f76`, on `develop` since the merge `f04d281`). The third probe —
  `Payment/Item/Get` at 200 before `8bab437`, `GET /api/v1/PayItem?$top=1` at 200 from `8bab437`,
  red on the dev host ("PayItem: HTTP 404", job #27629) — is gone since `9f38f76`
  (2026-11-17); `notify` always runs and comments ✅ or ❌
  on every issue `#n` named in the description of the commit's merge request (`.gitlab-ci.yml:146-189`).
- **Where it stands on 2026-11-16** (owner's overview; probes read-only from the workstation). The
  pipeline's target is `210.59.250.145:8081`, the only host outside the intranet; it serves a build
  from **before** the PayItem swap: `POST /api/v1/Payment/Item/Get` answers 200 there (the snapshot
  location of `frontend.conf` before `8bab437`), `GET /api/v1/PayItem?$top=1` 404 (the kernel's
  `develop` behind `:8080`), `index.html` `app-env` production with `no-cache` and the CSP. Which
  commit it is cannot be read from here (GitLab unreachable); the 200 says it predates `8bab437`, the
  routing commit — inferred from the probe. `6503895` itself only adds the dev mock, which `npm run
  dev` alone reaches (owner, 2026-11-16). On 2026-11-17 the pipeline did land a PayItem build there:
  pipeline #9209 for `develop` (a GitLab merge of `debug-cicd`, `9ab8cba0`, not on `origin/develop`
  now) deployed and its smoke job #27629 failed on "PayItem: HTTP 404". **2026-11-19:** the owner
  pushed `develop@298d56c` (2026-11-18) without the 2026-11-17 revert `6f42060`, and `:8081`
  serves that PayItem build — app-env production, `/api/v1/RuleSchema` 200, `/api/v1/PayItem?$top=1`
  404, `POST /api/v1/Payment/Item/Get` 404 (read-only probes): 支付標準 fails on the dev host, and
  stayed so until `develop@e64940f` deployed that evening (pipeline #9273, all four jobs green;
  `/api/v1/PayItem?$top=1` on `:8081` now 500 problem+json from the `demo` kernel) — the owner abandoned a two-flavour (kernel vs
  snapshot) build on 2026-11-19, chose two diverging branches that afternoon and one branch again
  that evening, `:8081` proxying to the `demo` kernel (plan ui-api-upstream). The kernel's `:8080` stopped being its own port
  (`REA_kernel@880ea6f .gitlab-ci.yml:117`, 2026-11-19; the gateway below took it); the ui reaches
  `nhi-claimvalidator:8080` by name on the network. The intranet demo
  site, the project's main host, runs the hand-built ui image with the kernel's `demo` (› NHIA VM
  handoff; payitem-api › Where it is served).
- **2026-11-19, afternoon.** `:8080` on the dev host is an nginx (`Server: nginx/1.30.7`; in neither
  kernel branch's CI at `REA_kernel@880ea6f` / `demo@849aa88` — hand-set on the host, inferred)
  routing `/dev/` to the `develop` kernel and `/demo/` to the `demo` kernel: `/dev/api/v1/RuleSchema`
  and `/demo/api/v1/RuleSchema` 200, bare `/api/v1/RuleSchema` 404, `/demo/api/v1/PayItem?$top=1`
  500 `application/problem+json` (系統處理失敗), `/dev/…/PayItem` 404, `/` redirects to
  `/dev/swagger/index.html` (read-only probes). The owner's `1f70b6f` set
  `VITE_DEV_PROXY_TARGET=http://210.59.250.145:8080/demo` (`.env.development:4`) and was reset off
  `develop` and force-pushed away the same day: `origin/develop` is `298d56c` again, its target the
  bare `:8080`, which the gateway answers 404 — `npm run dev` with `VITE_USE_MOCK=false` gets no API
  until the value carries `/dev` or `/demo`. The value works as such: Vite's proxy prepends the
  target's path (`prependPath` true by default, vite 7.3.5
  `node_modules/vite/dist/node/chunks/config.js`). The image is a separate matter — it does not read
  `.env.development` — `.env.development` is read under `serve` only, `frontend.conf:12` names the
  `develop` container, `deploy` passes no variable (`.gitlab-ci.yml:111`) — hence plan
  ui-api-upstream: `API_UPSTREAM` rendered at container start, defaulting to the VM's name.
- **`develop@e64940f` (2026-11-19 evening, pushed, deployed by pipeline #9273; plan ui-api-upstream, amended):** the CI
  file is `298d56c`'s shape again — `DEV_IMAGE_TAG: dev`, `develop` alone triggers build, deploy,
  smoke and notify — plus `API_UPSTREAM: http://nhi-claimvalidator-demo:8080` under `variables:`,
  passed by `deploy` with `-e`: the `demo` kernel's container on the same network
  (`REA_kernel@623250f .gitlab-ci.yml:13,15,136`; the green smoke job and the kernel's own 500 on
  `:8081/api/v1/PayItem` confirm the name). The afternoon's two-branch pipeline (`25a9aec`: `rules:variables` per
  branch, `IMAGE_TAG: $CI_COMMIT_BRANCH`, `demo` admitted everywhere) is history; the `demo` branch
  that carried it was deleted, local and remote, on the owner's word (2026-11-19).
- CI/CD variables, set in GitLab and not in the repository: `APP_HOST_PORT` (e.g. 8081), `APP_URL`
  (e.g. the host in rea-ui › Deployment), `GITLAB_TOKEN` (a project access token, scope `api`, role
  Reporter, masked). Their environment scope must stay All, since `smoke-test` and `notify` declare no
  environment (`.gitlab-ci.yml:1-6`).
- There is no production deploy job; `production` appears only in the branch-name check.

## Checking the image by hand
Run from the repository root with a Docker daemon; each step tests one decision above.
1. `docker build -t vue-frontend:test .` — ends with Vite's `dist/` listing; a ~1 MB chunk warning is
   normal.
2. With no backend: `docker network create med3-test`, then `docker run -d --name vue-frontend-test
   --network med3-test -p 18081:80 vue-frontend:test`. `docker ps` shows Up, not Restarting; the log
   has no "host not found in upstream" — that error means a `proxy_pass` was hard-coded.
3. `curl -i localhost:18081/` gives 200 with the CSP and `no-cache`; `curl -sI
   localhost:18081/index.html` must show both headers (no CSP there means the re-include was lost);
   `/rules/edit/123` gives 200 (the fallback).
4. One `assets/…` path from the page gives 200 with a sensible content type.
5. `curl -s -o /dev/null -w "%{http_code} in %{time_total}s\n" localhost:18081/api/v1/RuleSchema`
   gives 502 well under a second; a hang means the proxy regressed.
6. Start a fake backend under the kernel's name: `docker run -d --name nhi-claimvalidator --network
   med3-test node:22.19.0-alpine3.22 node -e
   'require("http").createServer((q,s)=>s.end(JSON.stringify({ok:true,path:q.url}))).listen(8080)'`;
   wait 12 s (the 10 s TTL); the same curl returns `{"ok":true,"path":"/api/v1/RuleSchema"}` — the
   name is re-resolved and the prefix arrives unstripped. A `GET /api/v1/PayItem?$top=1` must
   reach the same fake backend with that path and query unstripped.
7. Optional: `localhost:18081` in a browser renders with no CSP violation in the console.
8. `docker rm -f vue-frontend-test nhi-claimvalidator; docker network rm med3-test; docker rmi
   vue-frontend:test`.

Not covered by these steps: the registry push, the `172.17.0.1` smoke URL and `notify`, which run
only on a push to `develop`.

## Testing the exported tar locally
For the `2d2c40e` handoff, verify SHA-256, `docker load` the tar, then inspect the loaded tag as
`linux/amd64`. On the owner's Apple Silicon Mac, pass `--platform linux/amd64` when running the UI;
Docker Desktop emulates the VM's target platform. Create an isolated network and run a disposable
HTTP echo server with network alias `nhi-claimvalidator` on port 8080 (the pinned Node image is a
convenient test server; Docker may pull it). Run `nhi-claimvalidator-frontend-dev:latest` there with
`127.0.0.1:8082:80`.

The acceptance probes are: `/` returns 200, production `app-env`, CSP and `Cache-Control: no-cache`;
an arbitrary SPA route returns 200; `GET /api/v1/RuleSchema` reaches the echo server with that path;
and `GET /api/v1/PayItem?$top=1` reaches the same server with path and query unchanged. `nginx
-t` inside the UI must pass. This proves the archive, static site and proxy topology, not the real
kernel response shapes or business flow. Remove the two test containers and isolated network after
the probes; keep the loaded image for Compose testing.

## NHIA VM handoff
The configuration supplied on 2026-10-05 is a second deployment shape, not the pipeline deployment
above. Its compose has MongoDB, the kernel API, the ETL worker and an outer nginx; all join the
external `med3_cluster_network`, and only that outer nginx publishes 80/443
(`docs/rea/sources/2026-10-05-nhia-vm-docker-compose.yml.md@e50f1ac39ce7 L10`, `L41`, `L60`,
`L76`, `L86`, `L95`, `L106`). Its TLS virtual host returns 404 for `/` and sends every `/api` or
`/swagger` request directly to `nhi-claimvalidator:8080`
(`docs/rea/sources/2026-10-05-nhia-vm-nginx-default.conf.md@9a5dc8523ef7 L9`, `L23`, `L28`).

Owner decision, 2026-10-05: add `rea-ui` to the same network and publish host `8082` → container
`80`. Requests to `http://med3rearuledev.intra.nhi.gov.tw:8082` therefore go directly to the UI
nginx, not the outer TLS nginx. The UI's generic `/api/` proxy remains necessary and carries the
支付標準 calls, `GET /api/v1/PayItem` since `8bab437`, to the kernel (`REA_UI@6503895
frontend.conf:9-14`). Until the kernel build on that VM carries the endpoint (on `demo` since
2026-11-04, payitem-api), the frontend serves but its 支付標準 calls receive the backend's not-found
response. The exact
`index.html` location remains necessary for cache lifetime and CSP (`frontend.conf:17-23`).

For an offline handoff, build from the Git checkout rather than a copied source folder: `.env.production`
is part of the build context and fixes the generated app to production mode (`REA_UI@2a7a7c9
.env.production:1-3`; `Dockerfile:3-7`). Build for the VM's architecture, give the image an immutable
commit tag, `docker save` it, record SHA-256, then have the VM operator verify the checksum and
`docker load` it before compose. The UI service maps `8082:80`; its internal nginx and Dockerfile
continue to listen/expose 80 (`frontend.conf:4-5`, `Dockerfile:14`).

Owner decision, 2026-10-06: the VM handoff image repository is
`nhi-claimvalidator-frontend-dev`; compose may spell its normalized `:latest` tag as
`image: nhi-claimvalidator-frontend-dev`. Owner decision, 2026-10-07: after rebasing the deployment
branch onto the updated `develop`, rebuild the offline image from `REA_UI@2d2c40e`. The resulting
`linux/amd64` archive is `nhi-claimvalidator-frontend-dev.tar`, SHA-256
`63d10a7d8e58edc5e95d3a0a238c8893bf384c757109b18717967906171ee80c`; its embedded tag is
`nhi-claimvalidator-frontend-dev:latest`. On 2026-10-19 the owner rebased the branch again, onto
`develop@442ef39`, as `REA_UI@41f5e76` (same deployment files); that tar is from `2d2c40e` and lacks
the 檢核結果 tab and the inline upload drawer until rebuilt the same way.

Owner decision, 2026-11-05: **the image is built from `develop`.** `develop@8bab437` (plan
ui-payitem-api) carries the same routing change the deployment branch held (plan nhia-vm-ui-routing,
verified 2026-11-16 and done), so
`feature-nhi-deployment` (last `99a7829`, 2026-10-28, one commit over `4ae7291`) and its `_bak`
copies were deleted; no rebase step remains. The archive carries the PayItem swap, so the kernel on
the VM must serve `GET /api/v1/PayItem` (payitem-api › Where it is served) or the 支付標準 views
answer empty. The archive is built by hand as above from `develop`, which follows the kernel's `demo`
the VM runs (owner, 2026-11-19 evening); the image's default `API_UPSTREAM` is the VM's container
name, so compose passes nothing; a kernel-vs-snapshot two-flavour build was abandoned on 2026-11-19.

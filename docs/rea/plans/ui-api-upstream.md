# rea — ui-api-upstream: one image, its `/api` upstream a run-time value; `develop` and `demo` both deploy to `:8081`, each to its own kernel

Writes: REA_UI (develop), REA_UI (demo)
Status: shipped
Signed: gotop1711 — 2026-11-19
Shipped: 2026-11-19 — REA_UI@4ab29b0, REA_UI@25a9aec (develop), REA_UI@09b8d66 (demo) — local, the owner pushes

## Goal
The dev host serves both kernels behind one nginx on `210.59.250.145:8080` — `/dev/api/…` from the
`develop` container, `/demo/api/…` from the `demo` one (probed read-only 2026-11-19: both
`…/api/v1/RuleSchema` 200, `/demo/api/v1/PayItem?$top=1` 500 `application/problem+json`,
`/dev/…/PayItem` 404; the gateway is in neither kernel branch's CI, `REA_kernel@880ea6f`,
`demo@849aa88` — hand-set on the host, inferred). The owner's shape (2026-11-19, final): `REA_UI`
mirrors the kernel — `develop` and `demo` are two branches with **their own settings and
implementation**, each paired with the kernel branch of the same name — while the front end stays
one site, `:8081`, showing whichever branch pushed last. For `npm run dev` the change is
`VITE_DEV_PROXY_TARGET` → `…:8080/dev` on `develop`, `…:8080/demo` on `demo` (`.env.development:5`;
Vite's proxy prepends the target's path, `prependPath` defaulting to true — vite 7.3.5,
`node_modules/vite/dist/node/chunks/config.js`; at `298d56c` the bare `:8080` gets 404 from the
gateway). The image was untouched by any env value: `.env.development` is read under `serve` only,
`frontend.conf:12` named `http://nhi-claimvalidator:8080` — the `develop` kernel's container on
`med3_cluster_network` — and `deploy` passed no variable to `docker run` (`.gitlab-ci.yml:111`,
`REA_UI@298d56c`), so `:8081` answered 404 for 支付標準 whatever was pushed. When this ships, the
upstream is an environment variable `API_UPSTREAM` rendered into nginx at container start, defaulting
to `http://nhi-claimvalidator:8080` so the NHIA VM compose (ui-deployment › NHIA VM handoff) runs the
image unchanged; the pipeline runs for `develop` and `demo` and deploys either to `:8081` with
`API_UPSTREAM` chosen by the branch — `develop` → the `develop` kernel, `demo` → the `demo` kernel.
A value may carry a path prefix (`…:8080/demo`), so the proxy appends `$request_uri` instead of
relying on `proxy_pass`'s own URI handling, which with a variable target replaces the request URI.
The cost of two diverging branches is the kernel team's: every shared change lands twice
(`develop`, then merged or cherry-picked into `demo`), as the 2026-11-17 split would have had it —
accepted by the owner on 2026-11-19 after the one-build alternative was put to them twice.

## Writes
`REA_UI (develop)` — commits directly on `develop` (owner, 2026-11-19: no feature branch; an MR's
`unit-test` would not exercise the Dockerfile, the nginx template or the CI file, step 5 does) — and
`REA_UI (demo)`, the owner's new local branch (from `298d56c`, 2026-11-19), which takes `develop`'s
commits and then its own. Nothing in `REA_kernel`; no new GitLab variable — the two upstreams are
container names on the runner's network, written in the file as `APP_DOCKER_NETWORK` already is.

## Style
Conform to the repository's files: Chinese comments as `frontend.conf` and `.gitlab-ci.yml` carry
them; no new script — the nginx image's own `20-envsubst-on-templates.sh` does the rendering; the
branch choice is declarative (`rules:variables`), not a `case` in shell; the `demo` MR rule copies the
kernel's (`REA_kernel@849aa88 .gitlab-ci.yml:41-52`).

## Steps
1. `frontend.conf` → `templates/default.conf.template` (`git mv`), two lines changed in the `/api/`
   location: `set $backend_upstream ${API_UPSTREAM};` and `proxy_pass $backend_upstream$request_uri;`.
   `resolver 127.0.0.11 valid=10s` stays — the values are container names. The `include
   conf.d/nginx_header.cfg` lines are unchanged: the template renders to `conf.d/default.conf`.
2. `Dockerfile` runtime stage: `ENV API_UPSTREAM=http://nhi-claimvalidator:8080`; replace `COPY
   frontend.conf /etc/nginx/conf.d/default.conf` with `COPY templates/ /etc/nginx/templates/`;
   `nginx_header.cfg` copied as before. envsubst substitutes only variables present in the
   environment, so `$backend_upstream`, `$request_uri`, `$uri` survive — step 5 proves it.
3. `.gitlab-ci.yml`: every `$CI_COMMIT_BRANCH == "develop"` rule on `build`, `deploy`, `smoke-test`
   and `notify` also admits `"demo"`; `unit-test` runs for MRs into either; `check-branch-name` gives
   `demo` the kernel's rule (`develop`, `{n}-feature|debug`, `feature-*`, `debug-*`, `demo-*`). The
   image tag becomes `$CI_COMMIT_BRANCH` (`vue-frontend:develop` / `:demo`) beside the short sha;
   `IMAGE_NAME`, `APP_SERVICE_NAME` (`vue-frontend`), `APP_HOST_PORT` unchanged — one container,
   replaced by whichever branch pushed last. `deploy` picks the upstream with `rules:variables`:
   `develop` → `API_UPSTREAM: http://nhi-claimvalidator:8080`, `demo` → `API_UPSTREAM:
   http://nhi-claimvalidator-demo:8080` (the `demo` kernel's container on the same network,
   `REA_kernel@849aa88 .gitlab-ci.yml:13,136`, same runner tag — same host, inferred; fallback
   `http://172.17.0.1:8080/demo` through the host's gateway, as `smoke-test` reaches the host), and
   passes `-e API_UPSTREAM="$API_UPSTREAM"` to `docker run`. `notify`'s comment names the branch
   beside the commit, since `:8081` shows one of two. `smoke-test` unchanged in substance:
   `/api/v1/RuleSchema` below 500 holds for both kernels. The header comment states the shape.
4. `.dockerignore`: nothing — `templates/` is not excluded; `frontend.conf` no longer exists.
   `.env.development:5` → `http://210.59.250.145:8080/dev` on `develop`; `.env*.local` added to
   `.gitignore` (absent at `298d56c`) so a developer overrides locally with `.env.development.local`,
   which Vite reads over `.env.development`. On `demo`, after taking `develop`'s two commits, its
   first own commit sets the same line to `…:8080/demo`.
5. Checking the image by hand (ui-deployment), plus: `docker exec … nginx -T` shows the rendered
   `set $backend_upstream http://…;` and no leaked `${API_UPSTREAM}`; with the fake backend named
   `nhi-claimvalidator` and no `-e`, `/api/v1/RuleSchema` arrives as `/api/v1/RuleSchema`; with the
   fake backend named `demo-fake` and `-e API_UPSTREAM=http://demo-fake:8080/demo`, it arrives as
   `/demo/api/v1/RuleSchema`, `GET /api/v1/PayItem?$top=1` as `/demo/api/v1/PayItem?$top=1`.
6. Two commits on `develop` (template + Dockerfile + env, then CI), after step 5 passes locally; one
   on `demo` (its env). The owner pushes `develop` (`:8081` redeploys against the `develop` kernel, as
   today), then `demo` (`:8081` redeploys against the `demo` kernel).
7. **Landed locally 2026-11-19** on the owner's in-session instruction ("write Writes and Signed";
   the `Signed:` line itself stays the owner's hand), rewritten once when the owner chose diverging
   branches over fast-forward-only: `develop` = `REA_UI@25a9aec` (step 3) over `@4ab29b0` (steps 1,
   2, 4), two over `origin/develop@298d56c`; `demo` = `REA_UI@09b8d66` (its env) over `25a9aec`.
   Unpushed. Step 5 passed on the first cut (Docker 29.6.1, arm64) — default upstream by name,
   `/demo`-prefixed upstream, 502 without a backend, `nginx -t` clean; the rewrite touched only
   `.env.development` and `.gitlab-ci.yml` (YAML re-parsed), not the image. Unverified:
   `rules:variables` needs GitLab ≥ 13.7 (the host answers 403 from the workstation); the shell
   fallback is a `case` on `$CI_COMMIT_BRANCH`.

## Done when
After a push to `develop`, `http://210.59.250.145:8081/api/v1/RuleSchema` is 200 and
`/api/v1/PayItem?$top=1` 404 (the `develop` kernel, until it serves PayItem); after a push to `demo`,
`/api/v1/PayItem?$top=1` is no longer 404 — 500 while the `demo` kernel's Oracle read fails there,
200 with rows once it works — which only the `demo` kernel answers; `notify` names the branch. The
NHIA VM compose, unchanged, runs the new image and its 支付標準 views read the kernel as before.
`npm run dev` with `VITE_USE_MOCK=false` reaches `/dev` on `develop` and `/demo` on `demo`. The
pipeline's `smoke-test` is green on both branches.

# rea — ui-api-upstream: one image, its `/api` upstream a run-time value; `develop` deploys to `:8081` against the `demo` kernel

Writes: REA_UI (develop), REA_UI (demo)
Status: shipped
Signed: gotop1711 — 2026-11-19
Shipped: 2026-11-19 — REA_UI@4ab29b0, REA_UI@25a9aec (develop), REA_UI@09b8d66 (demo) — local, the owner pushes
Amended: 2026-11-19 — owner, evening: one branch again — `develop` alone deploys, its `/api` upstream the `demo` kernel; `demo` stays as pushed, nothing deploys from it
Shipped: 2026-11-19 — REA_UI@e64940f (develop, over 09b8d66 fast-forwarded from demo) — local, the owner pushes
Amended: 2026-11-20 — owner: the nginx files move from the repo root (`templates/`, `nginx_header.cfg`) into `nginx/`, so the folder is not read as a Vue template folder; container paths unchanged
Shipped: 2026-11-20 — REA_UI@ed8bf0c (develop, over origin/develop@8a4c23e) — local, the owner pushes

## Goal
The dev host serves both kernels behind one nginx on `210.59.250.145:8080` — `/dev/api/…` from the
`develop` container, `/demo/api/…` from the `demo` one (probed read-only 2026-11-19: both
`…/api/v1/RuleSchema` 200, `/demo/api/v1/PayItem?$top=1` 500 `application/problem+json`,
`/dev/…/PayItem` 404; the gateway is in neither kernel branch's CI, `REA_kernel@880ea6f`,
`demo@849aa88` — hand-set on the host, inferred). `REA_UI` follows the kernel's `demo` only: it
has read `GET /api/v1/PayItem` since `8bab437`, which the `develop` kernel does not serve, and the
NHIA VM runs the `demo` kernel (owner, 2026-11-19 evening, answering "does the ui need to track
kernel `develop` at all?" — no). So the site `:8081` must call the `demo` kernel, and `npm run dev`
must reach `…:8080/demo` (`.env.development:5`; Vite's proxy prepends the target's path,
`prependPath` defaulting to true — vite 7.3.5, `node_modules/vite/dist/node/chunks/config.js`; at
`298d56c` the bare `:8080` gets 404 from the gateway). The image was untouched by any env value:
`.env.development` is read under `serve` only, `frontend.conf:12` named
`http://nhi-claimvalidator:8080` — the `develop` kernel's container on `med3_cluster_network` — and
`deploy` passed no variable to `docker run` (`.gitlab-ci.yml:111`, `REA_UI@298d56c`), so `:8081`
answered 404 for 支付標準 whatever was pushed. The upstream is now an environment variable
`API_UPSTREAM` rendered into nginx at container start, defaulting to `http://nhi-claimvalidator:8080`
so the NHIA VM compose (ui-deployment › NHIA VM handoff) runs the image unchanged, and `deploy`
starts the `:8081` container with `API_UPSTREAM=http://nhi-claimvalidator-demo:8080`, the `demo`
kernel's container on the same network (`REA_kernel@623250f .gitlab-ci.yml:13,15,136`; the name is
read from that CI file, not from `docker ps` on the runner — `smoke-test`'s `/api/v1/RuleSchema`
probe is what confirms it). A value may carry a path prefix (`…:8080/demo`), so the proxy appends
`$request_uri` instead of relying on `proxy_pass`'s own URI handling, which with a variable target
replaces the request URI. **History of the shape, same day:** the afternoon's ruling was two
diverging branches, `develop` and `demo`, mirroring the kernel, both deploying to `:8081` with the
upstream picked per branch (`25a9aec`); the owner pushed `demo@09b8d66` and then, seeing that the
branches differed in one env line and that the image carries no branch difference, asked whether
the second branch bought anything. It did not — no ui code tracks the `develop` kernel — so the
evening's ruling is one branch, this plan amended inside its write set rather than a new one.

## Writes
`REA_UI (develop)` — commits directly on `develop` (owner, 2026-11-19: no feature branch; an MR's
`unit-test` would not exercise the Dockerfile, the nginx template or the CI file, step 5 does) — and
`REA_UI (demo)`, the owner's branch from `298d56c`, pushed as `origin/demo@09b8d66`; `develop`
fast-forwarded onto it, then the branch was deleted, local and remote, on the owner's word (evening).
Nothing in `REA_kernel`; no new GitLab variable — the upstream is a container name on the runner's
network, written in the file as `APP_DOCKER_NETWORK` already is.

## Style
Conform to the repository's files: Chinese comments as `frontend.conf` and `.gitlab-ci.yml` carry
them; no new script — the nginx image's own `20-envsubst-on-templates.sh` does the rendering; the
upstream is one top-level `variables:` entry beside `DEV_IMAGE_TAG`, not a `case` in shell.

## Steps
1. `frontend.conf` → `nginx/default.conf.template` (`git mv`; first `templates/default.conf.template`,
   moved on 2026-11-20 with `nginx_header.cfg` into `nginx/`), two lines changed in the `/api/`
   location: `set $backend_upstream ${API_UPSTREAM};` and `proxy_pass $backend_upstream$request_uri;`.
   `resolver 127.0.0.11 valid=10s` stays — the values are container names. The `include
   conf.d/nginx_header.cfg` lines are unchanged: the template renders to `conf.d/default.conf`.
2. `Dockerfile` runtime stage: `ENV API_UPSTREAM=http://nhi-claimvalidator:8080`; replace `COPY
   frontend.conf /etc/nginx/conf.d/default.conf` with `COPY nginx/default.conf.template
   /etc/nginx/templates/`; `nginx_header.cfg` copied from `nginx/` to `conf.d/` as before — the
   image's envsubst hook reads the container's `/etc/nginx/templates/`, the repo path is free. envsubst substitutes only variables present in the
   environment, so `$backend_upstream`, `$request_uri`, `$uri` survive — step 5 proves it.
3. `.gitlab-ci.yml`, final shape: `298d56c`'s file — `DEV_IMAGE_TAG: dev`, `develop` alone triggers
   `build`, `deploy`, `smoke-test`, `notify`, `check-branch-name` and `unit-test` as they were —
   plus `API_UPSTREAM: http://nhi-claimvalidator-demo:8080` under `variables:` and
   `-e API_UPSTREAM="$API_UPSTREAM"` on `deploy`'s `docker run`; the header comment states that
   `develop` follows the `demo` kernel and that the image's default serves the NHIA VM.
   `smoke-test` unchanged: `/api/v1/RuleSchema` below 500 holds for the `demo` kernel too.
4. `.dockerignore`: nothing — `nginx/` is not excluded; `frontend.conf` no longer exists.
   `.env.development:5` → `http://210.59.250.145:8080/demo`; `.env*.local` added to `.gitignore`
   (absent at `298d56c`) so a developer overrides locally with `.env.development.local`, which Vite
   reads over `.env.development`.
5. Checking the image by hand (ui-deployment), plus: `docker exec … nginx -T` shows the rendered
   `set $backend_upstream http://…;` and no leaked `${API_UPSTREAM}`; with the fake backend named
   `nhi-claimvalidator` and no `-e`, `/api/v1/RuleSchema` arrives as `/api/v1/RuleSchema`; with the
   fake backend named `demo-fake` and `-e API_UPSTREAM=http://demo-fake:8080/demo`, it arrives as
   `/demo/api/v1/RuleSchema`, `GET /api/v1/PayItem?$top=1` as `/demo/api/v1/PayItem?$top=1`.
6. The owner pushed `develop` (2026-11-19 evening): pipeline #9273 — build, deploy, smoke-test,
   notify all green; `:8081/api/v1/RuleSchema` 200, `/api/v1/PayItem?$top=1` 500 problem+json
   with a kernel traceId (the `demo` kernel's Oracle read, payitem-api), no longer 404.
   The `demo` branch was deleted, local and remote, afterwards (owner's instruction, 2026-11-19).
7. **Landed 2026-11-19** on the owner's in-session instructions (the `Signed:` line stays the
   owner's hand). `develop` = `REA_UI@e64940f` (step 3, final) over `09b8d66` (the `/demo` env line,
   fast-forwarded from `demo`) over `25a9aec` (the afternoon's two-branch CI, superseded) over
   `4ab29b0` (steps 1, 2, 4), four over `origin/develop@298d56c`; the `demo` branch is gone.
   `feature-addOn-refurbish` (plan ui-addon-refurbish) was rebased onto `e64940f` on the owner's
   word — `8ae17c1` → `450dafe`, its tree against `develop` unchanged. Step 5 passed on the first
   cut (Docker 29.6.1, arm64) — default upstream by name, `/demo`-prefixed upstream, 502 without a
   backend, `nginx -t` clean; later commits touched only `.env.development` and `.gitlab-ci.yml`
   (YAML re-parsed each time), not the image. `ed8bf0c` (2026-11-20, the `nginx/` move) was
   re-checked the same way: rendered conf, `nginx -t`, `/` 200 with CSP and no-cache, `/api` path
   reaching the fake `nhi-claimvalidator` unchanged.

## Done when
After a push to `develop`, `http://210.59.250.145:8081/api/v1/RuleSchema` is 200 and
`/api/v1/PayItem?$top=1` is no longer 404 — 500 while the `demo` kernel's Oracle read fails on that
host, 200 with rows once it works — which only the `demo` kernel answers; the pipeline's
`smoke-test` is green. The NHIA VM compose, unchanged, runs the new image and its 支付標準 views
read the kernel as before. `npm run dev` with `VITE_USE_MOCK=false` reaches `/demo`.

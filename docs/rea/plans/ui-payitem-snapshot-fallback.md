# rea — ui-payitem-snapshot-fallback: 支付標準 temporarily read from the Payment snapshot again

Status: abandoned
Abandoned: 2026-11-20 — decided: the kernel's PayItem Oracle access is fixed (owner); `b7a9839` reverted by `REA_UI@bd068c8` on `develop` — the PayItem reading is back, the snapshot has no ui consumer

## Goal
A temporary reversal (owner, 2026-11-19, late evening): ui `develop` reads 支付標準 from the frozen
`REA_PROTO_PAYMENT_SNAPSHOT` on DigitalOcean again — `POST /api/v1/Payment/Item/Get` and
`/Detail/Get` at `https://rea-payment-snapshot-nw4ns.ondigitalocean.app` — instead of the kernel's
`GET /api/v1/PayItem`, which the `demo` kernel behind `:8081` still answers with 500 from its Oracle
(payitem-api › Not the dev host; index › Where it runs). The snapshot serves only those two paths
(rea-proto-payment-snapshot › What it is), so "the old endpoint" means the old reading: the ui code
of the PayItem swap goes with the route. The 2026-11-17 revert `6f42060` (`develop_revert-old-payment`)
already is that change, written against `f04d281`; it is re-applied onto `e64940f` as one commit, the
`/api/v1/Payment/` location now in `templates/default.conf.template` (plan ui-api-upstream moved
`frontend.conf` there) while `/api/` keeps `API_UPSTREAM`. The PayItem reading comes back by
reverting this one commit once PayItem works on the host the ui is deployed to.

## Writes
`REA_UI (develop)` — one commit directly on `develop`, over `e64940f` (owner's instruction in
session: one commit, no branch). Nothing in `REA_PROTO_PAYMENT_SNAPSHOT`, nothing in `REA_kernel`.
`feature-addOn-refurbish` (plan ui-addon-refurbish, `450dafe` over `e64940f`) is untouched; it does not
carry this commit.

## Style
The revert's own code at `6f42060` (the owner's style at `cffdc0f`); conflict resolutions keep
`develop`'s side — the `/demo` dev proxy target and its comment in `.env.development`, the VPN option
mocks `298d56c` added to `mock/index.js`; comments that named `frontend.conf` now name the template.

## Steps
1. `git cherry-pick -n 6f42060` on `develop@e64940f`: 34 files; `templates/default.conf.template`
   auto-merged (git followed the rename), `.env.development` and `mock/index.js` resolved as › Style;
   `vite.config.js` comment updated.
2. Checks: `npx vitest run` 56 files / 1203 tests green; `npm run lint` 0 errors (5 pre-existing
   `max-len` warnings in `MainSetting.vue`, from `298d56c`); `nginx:alpine` renders the template with
   envsubst (`API_UPSTREAM=http://demo-fake:8080/demo`), `nginx -t` passes, `$payment_upstream` and
   `$backend_upstream` survive the rendering.
3. **Landed 2026-11-19**: `REA_UI@b7a9839` on `develop`, local, unpushed — the owner pushes; the
   `Signed:` line stays the owner's hand. `.gitlab-ci.yml` untouched: the pipeline (build, deploy
   with `API_UPSTREAM`, smoke on `/api/v1/RuleSchema`) is unchanged, so a push deploys this to `:8081`.

## Done when
After the owner pushes `develop`, `:8081`'s 支付標準 views load rows: `POST /api/v1/Payment/Item/Get`
answers 200 through the image's `/api/v1/Payment/` location (the snapshot's `/healthz` was 200 on
2026-11-19), `/api/v1/RuleSchema` stays 200 from the `demo` kernel, the smoke test is green. Undo:
`git revert b7a9839` when the PayItem reading is wanted back.

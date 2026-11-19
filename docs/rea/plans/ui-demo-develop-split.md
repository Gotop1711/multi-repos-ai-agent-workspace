# rea — ui-demo-develop-split: `demo` keeps the PayItem ui, `develop` goes back to the Payment snapshot

Status: abandoned
Writes: REA_UI (debug-cicd, develop, demo)
Abandoned: 2026-11-19 — decided: no diverging ui branches; `9f38f76` and `f04d281` reached `origin/develop`, the revert `6f42060` did not (owner, in session)

## Goal
Owner's instruction, 2026-11-17, in session, naming the repository, the three branches and the
changes below — the owner adds `Signed:` above to record it. The two hosts run different kernels
(index › Where it runs): the intranet demo site has the kernel's `demo` with `GET /api/v1/PayItem`;
`210.59.250.145:8080` has the kernel's `develop`, which 404s it. One ui `develop` cannot serve both:
its pipeline's smoke test probes PayItem and is red on the dev host (job #27629 of pipeline #9209,
"PayItem: HTTP 404"), and a ui built from it there blocks the rule-module screens behind the failing
支付標準 calls, so the new rule modules' APIs cannot be tried from that frontend. After this plan:
`demo` holds today's `develop` (the PayItem swap of plan ui-payitem-api, the dev mock of `6503895`,
the registry-free CI of `debug-cicd`) for the intranet image; `develop` carries the same CI but reads
支付標準 from `REA_PROTO_PAYMENT_SNAPSHOT` again, as it did at `REA_UI@4ae7291`; and the smoke test
no longer probes PayItem on either branch. Cited at `REA_UI@6503895` (`develop` = `origin/develop`)
and `REA_UI@c67be4b` (`debug-cicd` = `origin/debug-cicd`, one commit over `6503895`).

## Writes
`REA_UI (debug-cicd, develop, demo)` — local branches only; no push (the closeout authorization is
the workspace's, not the child's). `demo` is new.

## Steps
1. On `debug-cicd`: `ci(smoke): stop probing GET /api/v1/PayItem` — `.gitlab-ci.yml` smoke-test
   ends at "API proxy Smoke test passed" (`exit 0`); the PayItem block of `8bab437` goes. Nothing else.
2. `develop`: `git merge --no-ff debug-cicd` ("Merge branch 'debug-cicd' into 'develop'", the shape
   GitLab gives the repository's merges).
3. `git branch demo develop` — `demo` = the merge commit, untouched afterwards.
4. On `develop`: `revert(payment): read 支付標準 from the Payment snapshot again` — one commit,
   `git revert --no-commit 4ae7291..6503895` with `.gitlab-ci.yml` kept as step 1 left it (the
   revert of `8bab437` would bring the old `Payment/Item/Get` probe back; the owner asked for no
   PayItem probe, and a snapshot probe is not asked for). The 35 files of the swap return to their
   `4ae7291` content: `frontend.conf` `location /api/v1/Payment/` → the App Platform snapshot,
   `vite.config.js` and `.env.development` proxy entry, `src/stores/payment.js`,
   `src/api/modules/payment/`, the four 支付標準 views and `OrderCodes.vue`, their tests; the PayItem
   client, composable, utils, mock data and tests go. `npm run lint`, `npx vitest run`.
5. Landed 2026-11-17, in session on the instruction, before the signature: `REA_UI@9f38f76`
   (`debug-cicd`), `REA_UI@f04d281` (the merge; `demo`), `REA_UI@6f42060` (`develop`) — all local,
   unpushed; lint clean, 1,166 unit tests green. When the owner adds `Signed:`, the agent adds the
   `Shipped:` line with these shas. ui-deployment, rea-ui › Branches and Deployment, payitem-api ›
   The ui's reading, rea-proto-payment-snapshot and index › Where it runs say which branch carries
   what.

## Done when
`git diff 4ae7291 develop --stat -- src tests mock frontend.conf vite.config.js .env.development` is
empty; `git diff demo develop -- .gitlab-ci.yml` is empty; `demo` = the merge commit;
`git log develop` shows the swap and its revert, no rewrite of pushed history. The owner pushes
`develop` and `demo` when ready; the dev-host pipeline on `develop` then goes green (首頁, API proxy)
and its 支付標準 screens answer from the snapshot (verified live on 2026-11-16).

# 2026-11-19 | claude | rea | ui-backend-flavours

## Task
Owner: the kernel has two versions (`develop` on the dev host, `demo` on the intranet); make `REA_UI`
handle both through two kinds of build and CI/CD process — one codebase, not two branches of code.

## Done
- Plan ui-backend-flavours (draft, awaits `Signed:`): `VITE_PAYITEM_SOURCE` = `kernel` | `snapshot`
  inlined by Vite, chosen by `ARG PAYITEM_SOURCE` with a per-source nginx fragment; `API_UPSTREAM`
  rendered by the nginx image's envsubst templates; `src/api/modules/payItem/{index,kernel,snapshot}`
  behind `searchPayItems` / `suggestPayItems`; the mock answers the snapshot's two POSTs; the
  pipeline runs two branch-keyed processes (`develop` → snapshot flavour on `:8081`; `demo` → kernel
  flavour archive + `vue-frontend-demo` beside the kernel's `nhi-claimvalidator-demo`).
- Facts refreshed: `origin/develop` = `298d56c` (pushed 2026-11-18) keeps the PayItem reading; the
  revert `6f42060` is on `develop_revert-old-payment` only; `demo@f04d281` local and behind; dev host
  `:8081` is a PayItem build whose 支付標準 calls 404; kernel `demo@c0c70a5` now deploys on 8082 and
  `develop@880ea6f` publishes no port. Written into index, rea-ui, ui-deployment, payitem-api,
  rea-proto-payment-snapshot, rea-kernel.

## Decisions & pitfalls
- The adapter boundary is the search criteria and the table row, not the OData call: the snapshot
  takes a body. Both flavours take rule dates from `RuleSet` (on both kernels) — better than the
  `4ae7291` ui, which showed the snapshot's sentinels.
- `API_UPSTREAM` at run time is the one piece beyond "two builds": without it the demo flavour
  cannot sit beside the kernel's demo container (`nhi-claimvalidator-demo`) on the runner host.
- No child write: the owner's instruction was design-level, so the plan is the deliverable; the
  2026-11-17 precedent (land first, sign after) was for an instruction naming the commits.
- The child is `projects/ui`, not `projects/REA_UI` (manifest `path:`); `grep --include` needs
  quotes under zsh.
- Not edited: plan ui-demo-develop-split (another task's document; superseded — the owner rules).

## TODO
- Owner: `Signed:` on ui-backend-flavours, or amend (strike the flavour probes, the mock POSTs or
  `deploy-demo` if unwanted); `Abandoned:` on ui-demo-develop-split; push `rea` when told.
- After signing: steps 1–4 in `REA_UI` on `develop`; then the owner pushes, fast-forwards `demo`,
  sets `DEMO_HOST_PORT` / `DEMO_APP_URL`, and checks `:8081` 支付標準 and the demo artifact.
- Unknown: GitLab2's artifact size limit; whether `nhi-claimvalidator-demo` runs on the runner host.

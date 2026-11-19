# 2026-11-19 | claude | rea | plans abandoned

## Task
Owner, first: make `REA_UI` serve both kernel versions (`develop` on the dev host, `demo` on the
intranet) through two kinds of build and CI/CD process. Then: abandon and remove that plan and the
superseded 2026-11-17 split.

## Done
- Facts refreshed (kept): `origin/develop` = `298d56c` (pushed 2026-11-18) keeps the PayItem
  reading; the revert `6f42060` is on `develop_revert-old-payment` only; local `demo@f04d281` behind;
  dev host `:8081` is a PayItem build whose 支付標準 calls 404; kernel `demo@c0c70a5` deploys on 8082
  (`849aa88`), `develop@880ea6f` publishes no port. In index, rea-ui, ui-deployment, payitem-api,
  rea-proto-payment-snapshot, rea-kernel.
- Plan ui-backend-flavours drafted (`VITE_PAYITEM_SOURCE` kernel|snapshot by Docker build arg, nginx
  fragment per source, `API_UPSTREAM` at run time, `develop`/`demo` pipeline processes), then
  abandoned on the owner's word with ui-demo-develop-split; `plan done` × 2 removed both plans, their
  index links and their logs. `git log -- docs/rea/plans/ui-backend-flavours.md` keeps the design.
- Every module mention of the two plans rewritten as the ruling: one line of code, one build, the
  PayItem reading; 支付標準 fails on the dev host until the kernel's `develop` serves PayItem.

## Decisions & pitfalls
- "abandon and remove this plan" was ambiguous between the two plans named in the closing message;
  asked, answer: both.
- The design-level instruction got a plan, not child commits: the 2026-11-17 precedent (land first,
  sign after) was for an instruction naming the commits.
- `plan done` removes the log named `*-rea--<feature>.md`, so today's log needed a new token; the
  earlier log's pitfalls are folded here. Commit between the two `plan done` calls, then
  `git reset --soft` onto the Abandoned commit for one closeout.
- The child is `projects/ui` (manifest `path:`), not `projects/REA_UI`; `grep --include` needs
  quotes under zsh.

## TODO
- Owner: push `rea` when told; seven shipped plans still await `Verified:`; `develop_revert-old-payment`
  and local `demo` have no role now — delete on the owner's word.

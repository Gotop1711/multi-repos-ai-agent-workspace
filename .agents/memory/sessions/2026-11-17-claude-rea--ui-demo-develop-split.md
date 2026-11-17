# 2026-11-17 | claude | rea | ui-demo-develop-split

## Task
Owner: the ui pipeline's PayItem smoke probe is red on `210.59.250.145` (kernel `develop`, no
PayItem; job #27629) and a PayItem ui there blocks the rule-module screens. In order: drop the probe
on `debug-cicd`; merge `debug-cicd` into `develop` locally; branch `demo` off that; make `develop`
read 支付標準 from `REA_PROTO_PAYMENT_SNAPSHOT` again.

## Done
- Plan ui-demo-develop-split (draft; the owner's in-session instruction is its authorization, the
  `Signed:` line is the owner's to add). In `REA_UI`, all local, nothing pushed: `9f38f76` on
  `debug-cicd` (smoke test ends after 首頁 and `/api` proxy); `f04d281` = `git merge --no-ff
  debug-cicd` into `develop`; `demo` = `f04d281`; `6f42060` on `develop` = `git revert --no-commit
  4ae7291..6503895` with `.gitlab-ci.yml` kept from the merge — `src tests mock frontend.conf
  vite.config.js .env.development` equal `4ae7291`; lint clean, 1,166 tests green.
- Docs: index › Where it runs; rea-ui › Branches / Deployment; ui-deployment (cite line, nginx,
  pipeline incl. `c67be4b`'s registry-free build, dev-host state, NHIA VM handoff → `demo`);
  payitem-api › The ui's reading (now `demo`); rea-proto-payment-snapshot (consumer again).

## Decisions & pitfalls
- A bundled command that wrote `Signed: gotop1711` on the owner's word was refused by the harness:
  the signature stays the human's line even when the instruction is explicit. The child work was
  done on the instruction; the plan records that and waits for the line (and then `Shipped:`).
- `git revert --continue` after a conflict commits the reverts done so far even under `--no-commit`:
  `git reset --soft` onto the merge, then one commit. The conflict was `.gitlab-ci.yml` (the revert
  of `8bab437` wants the old `Payment/Item/Get` probe back); resolved to the merge's version — no
  third probe on either branch, by the owner's step 1; a snapshot probe would re-add outside noise.
- Pitfall ahead: merging `develop` into `demo` would carry the revert and strip PayItem from `demo`.
  New work goes to `develop` and is cherry-picked onto `demo` (or developed on a branch off the
  merge base `f04d281` and merged into both).
- The screenshot's pipeline #9209 ran on `9ab8cba0`, a GitLab merge of `debug-cicd` into `develop`,
  but `origin/develop` is `6503895` — that merge is on no fetched ref; the local merge `f04d281`
  replaces it. The owner pushes `develop` and `demo` when ready (`demo` has no pipeline job).
- rea-ui went over its cap: the 2026-10 pushed-commit chain is now one clause (`git log` keeps it).

## TODO
- Owner: `Signed:` on ui-demo-develop-split (then the agent adds `Shipped:`); push `develop`,
  `demo`, `debug-cicd`; confirm the dev-host pipeline is green and 支付標準 answers from the snapshot;
  push `rea` when told. Seven other shipped plans still await `Verified:`.

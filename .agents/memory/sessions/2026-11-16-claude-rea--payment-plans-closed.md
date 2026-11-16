# 2026-11-16 | claude | rea | payment plans closed

## Task
Owner: `plan done` for payment-local and payment-mock (abandoned); nhia-vm-ui-routing and
payment-snapshot verified (the snapshot has served the ui on `210.59.250.145:8081` for weeks); then
refresh everything in the workspace that still pointed at the four plans or at the old Payment route.
Also: `REA_UI@6503895` only adds the dev mock — the `:8081` build's lag is not about that commit.

## Done
- `Verified: gotop1711 — 2026-11-16` on nhia-vm-ui-routing and payment-snapshot, committed first
  (`185c86b`); `plan done` × 4 — removed the four plans, their index links, and the logs
  `2026-10-05-codex-rea--nhia-vm-ui-routing.md`, `2026-10-08-claude-rea--payment-local.md`; the
  2026-09-30 Item/Get capture kept (rea-proto-payment-snapshot cites it).
- Refreshed: index (snapshot repo line — no longer "empty"); rea-proto-payment-snapshot (plan link
  → prose, verified/done); ui-deployment › The pipeline (the `:8081` build predates `8bab437`,
  inferred from its 200; `6503895` is mock-only) and › NHIA VM handoff; rea-ui › Deployment; the
  drafts bff (routes now PayItem + ValidationJob, Payment block gone), add-on-api (`ruleStartDate`
  comes from `RuleSet` since `6503895`), ui-no-prototype-references (the Open item is resolved).
- Left as is: rea-proto-data-creator-acceptance's `Payment/Detail/Get` lines — they describe the
  prototype backend's own API, still true of `REA_PROTO_BE@ba161ff`.

## Decisions & pitfalls
- `plan done` refuses while index.md is dirty from the previous `plan done`: commit between calls
  (wip commits), then `git reset --soft` onto the Verified commit so one closeout commit holds all.
- It removes only logs named exactly `*-<product>--<feature>.md`: `…--nhia-vm-ui-routing-shipped.md`
  stays; left alone, a journey record.
- Owner's word in session ("verified") is written as the `Verified:` line with the owner's name, as
  for ui-payitem-api on 2026-11-13.

## TODO
- Owner: push `rea` when told; seven shipped plans still await `Verified:` (check lists them).
- The `$count`/EDM request to the kernel team (payitem-api) is still open.

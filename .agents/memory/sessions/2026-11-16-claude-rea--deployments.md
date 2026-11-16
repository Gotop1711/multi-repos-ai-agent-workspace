# 2026-11-16 | claude | rea | deployments

## Task
Owner: the latest overview of the deployments — the intranet demo site (kernel `demo`, PayItem, no
snapshot) is the project's main host; `210.59.250.145` is the only host outside, on the kernel's
`develop` (no PayItem, no new rule modules) and still depending on the Payment snapshot.

## Done
- Checked and recorded: index › Where it runs; rea-kernel › Pipeline and hosts (`demo@00564d7` vs
  `develop@352088c`: 42 commits — PayItem, translators 101–104, 106, 202, 205–206, 302–307, 401, ETL
  fixes; `develop` ahead only by the 302 `ChildBirthday` fix and CI notify de-dup); payitem-api ›
  Where it is served; ui-deployment › The pipeline (dev host state); rea-ui › Deployment;
  rea-proto-payment-snapshot (its one remaining consumer).
- Probes, read-only: kernel `:8080` RuleSchema 200 / PayItem 404; ui `:8081` serves a pre-swap build
  (`Payment/Item/Get` 200 via the snapshot, PayItem 404); the snapshot on App Platform answers 200.

## Decisions & pitfalls
- "Still depends on the snapshot" is the ui image on `:8081`, not the kernel: the kernel never
  called the snapshot. Why `origin/develop@6503895` has not reached `:8081` is unknown — GitLab is not
  reachable from here; the ui pipeline deploys before it smoke-tests, so a red probe would not stop it.
- Kernel `demo` images are built only (registry push commented out) and reach the intranet by hand.
- The index line for plan payment-snapshot still says "draft" though the plan is shipped — another
  task's hook, reported here, not fixed.

## TODO
- Owner: `plan done rea payment-local` and `payment-mock`; `Verified:` or `Abandoned:` on
  payment-snapshot (overtaken) and `Verified:` on nhia-vm-ui-routing; push `rea` when told.
- Four drafts carry stale Payment lines (bff, add-on-api, rea-proto-data-creator-acceptance,
  ui-no-prototype-references) — refresh on the owner's word.

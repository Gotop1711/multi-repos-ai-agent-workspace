# 2026-10-27 | claude | rea | data-creator-kernel-scripts

## Task
Owner: `REA_PROTO_DATA_CREATOR`'s npm scripts and README do not tell a user how to build the
kernel-version data. Assess, and file what needs child work.

## Done
- Read the child at `097d707`: `package.json` has `build` (proto target — the CLI default) and
  `rules` only; no kernel or validate script; the package description names NhiDeclareVerify alone;
  the README never says `npm run`, its Run block sits at line 60 after terms and a proto pipeline
  diagram, and the kernel section starts at line 88. Every kernel build so far was typed in session.
- Drafted plan data-creator-kernel-scripts: `build:kernel` / `validate:kernel` / `validate:fixtures`
  / `build:proto` / `validate:proto` / `rules`; a README Quick start that leads with the kernel
  build. Owner, in session: `npm run build` keeps the proto target; the stale translator warning
  (the 2026-10-22 log's TODO) is its own plan, data-creator-204-translated — drafted; the owner
  signed and shipped it (`4e180c0`, its own log) and its warning now skips 204: verified here.
- Signed, shipped: `REA_PROTO_DATA_CREATOR@3541d68` (scripts, 0.3.0), `@dd780dc` (README: Quick
  start, Run table, the proto material under its own heading). Checked: `build:kernel` 15 files
  equal to `097d707`'s but for `UpdatedAt`; `validate:kernel` 0 errors; `validate:fixtures` the one
  `204.json` error; `build` 15 proto files and rule_fields byte-identical; 12 763 bodies each way.
  Repo doc › Run re-cited.

## Decisions & pitfalls
- The CLI's `--target proto` default and `npm run build` both stay proto: the kernel plan promised
  the default unchanged, and the owner ruled the script the same way. First draft had `build`
  aliasing the kernel build and the 204 warning as a step; both overturned before signing.
- The 204 warning fix was first folded in because the same README sentence misleads the same
  reader; the owner wants it separate, so it is.
- `docs/rea/index.md` was at its cap of 100 wrapped lines before this plan's link: the new hook is
  one line; the data-creator repository hook (stale: proto only), the hospital-data-upload hook
  and the payment-snapshot hook each lost a word or clause, no fact dropped. The next plan needs
  the cap raised on `main` (owner's rule of 2026-10-02) or a `plan done` on a verified plan.

## TODO
- Owner: run `npm run build:kernel` from the README alone, then `Verified:` on both plans.
- Still open from 2026-10-22: a full `RuleSchema` snapshot refresh from the host's GET.

# 2026-10-27 | claude | rea | data-creator-fixtures-check

## Task
Owner: the kernel fixtures of `REA_PROTO_DATA_CREATOR` (`fixtures/kernel/*.json`) may hold outdated
values. Assess, no change to the child.

## Done
- The 18 fixtures compared, key by key, to `schemas/RuleSchema_1.0.json` (the host's GET of 2026-10-27,
  `REA_kernel@e1a33b9`) and to the 2026-10-08 snapshot (`git show f4c48c8:…`): between the two only
  204's `ReferenceFields` and every code's `Conditions` moved; the fixtures carry no `Conditions`.
- 17 validate clean; `204.json` is the one stale record (`ApplyDate` no longer an option, default now
  `ExecutionStartDate`/`TreatmentEndDate`/`FuncDate`, no `DoctorTypes` — the leaf would save and never
  run, translator › Reach). The README says so at `:58` and `:286-287` but `:155` still says「0 errors」.
- `202_01`/`202_02` match the host today but not `REA_kernel@480e69e` (branch
  `demo-feature-RuleSetTranslator-202`, six commits, not on `develop`/`demo`): `DoctorRole` →
  `EmploymentType`+`FullTimeDoctorTypes`, `ApplyDate` → `FuncDate`, `TRAN_INSPECT_HOSP_ID` dropped. The
  ui's `develop` already saves that shape (`REA_UI@f959c2a`); `src/kernel.js:63` still maps `DoctorRole`.
- All 18: `OrderCode` `33116B`, `RuleStartDate` `2026-10-09` — the ETL picks a rule by the claim's
  `FuncDate`, so posted as test data they would match no 2025 claim (`NoRule`).
- Repo doc › Integration: the「18, clean」clause rewritten with the above, cited.

## Decisions & pitfalls
- `npm run validate:fixtures` was refused by the sandbox (external code); the comparison was a
  read-only script over the JSON instead — same result as `a67cdfc`'s message reports.
- Not fixed: README `:155` and `kernel.js:63` are child edits — a plan, on the owner's word.

## TODO
- Owner: whether `204.json` is re-recorded from the ui (and `202_*` once `480e69e` lands), or the
  fixtures stay historical with README `:155` corrected; then `plan new`.
- Ten shipped plans await `Verified:`; `rea` is unpushed.

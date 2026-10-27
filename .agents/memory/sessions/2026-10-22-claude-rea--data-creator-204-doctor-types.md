# 2026-10-22 | claude | rea | data-creator-204-doctor-types

## Task
Owner: the kernel's validation jobs run against the data creator's `r204.json` end in exceptions
(`新版_資料驗測結果/validation_jobs (1).json`, 64 jobs) — find the exact cause.

## Done
- Read the export: 23 `Abandoned` (RetryCount 3, three type-22 hospitals), one message —
  `Rule_204_群組1_Main` fails to parse `!string.IsNullOrEmpty(ReferencePrsnId)`, 「No applicable
  method 'IsNullOrEmpty' exists in type 'String'」; 41 `Pending` (one clinic): not yet picked up.
- Cause: `r204.json`'s 192 leaves have `Reference.ReferenceDates` only; the translator folds
  `ReferencePrsnId` from `DoctorTypes` over `null`, so the local param is the literal `null` (object)
  and the string method has no applicable overload. The data creator's schema snapshot (2026-10-08)
  predates `DoctorTypes` on 204 (`f71e54d`, 2026-10-19). Filed in translator › Reach and
  rea-proto-data-creator › Integration; plan data-creator-204-doctor-types drafted, signed by the
  owner, shipped: `REA_PROTO_DATA_CREATOR@097d707` (`main`) — the snapshot's 204 `ReferenceFields`
  patched from `_204.cs:23-54` at `2704043`; rebuilt: all 192 `r204.json` leaves carry `DoctorTypes`
  `["01","02"]` and `ReferenceDates` `ExecutionStartDate, TreatmentEndDate, FuncDate`; the other 14
  files unchanged but for `UpdatedAt`; `validate` clean on `r204.json`.

## Decisions & pitfalls
- Kernel `origin/develop` is two commits past the local `2704043` (301 性別, `e1a33b9`); neither
  touches 204, so citations stay at `2704043`.
- The `object` typing of a `null` local param is inferred (RulesEngine 6.0.1, no dotnet here).
- No host capture of `RuleSchema` was at hand, so only 204's `ReferenceFields` were patched, from
  source (Amended line); 204's `ReferenceDates` had also renamed `ApplyDate` → `FuncDate` (`f71e54d`),
  which is why the owner's `r204.json` of 2026-10-22 carried a hand-edited `FuncDate, ExecutionStartDate`.
  The build now emits the kernel default order instead. Fixture `204.json` keeps `ApplyDate`: one
  `validate` error, recorded in the README, not a model for the fix.

## TODO
- Owner: re-`POST` the 204 bodies, re-run the jobs, then `Verified:`.
- Kernel request (plan › step 4): refuse an empty `DoctorTypes` — not forwarded (`_204.cs` unchanged
  at `origin/develop` `e1a33b9`, 2026-10-27).
- Done elsewhere 2026-10-27: snapshot = the host's GET (`a67cdfc`; only 204's Reference had moved
  since 2026-10-08, the 101–106 claim above was wrong); warning (`4e180c0`, `efe44f2`); fixture (`7a4f3ec`).

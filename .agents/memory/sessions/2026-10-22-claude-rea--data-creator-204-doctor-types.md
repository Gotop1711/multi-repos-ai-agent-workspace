# 2026-10-22 | claude | rea | data-creator-204-doctor-types

## Task
Owner: the kernel's validation jobs run against the data creator's `r204.json` end in exceptions
(`新版_資料驗測結果/validation_jobs (1).json`, 64 jobs) — find the exact cause.

## Done
- Read the export: 23 `Abandoned` (RetryCount 3, hospitals `0412040012`/`0132010014`/`0433050018`,
  type 22), all with the same message —`Rule_204_群組1_Main` fails to parse `!string.IsNullOrEmpty(
  ReferencePrsnId)`, 「No applicable method 'IsNullOrEmpty' exists in type 'String'」; 41 `Pending`,
  RetryCount 0, one clinic (`1132070011`, type 12): not yet picked up when the export was taken.
- Cause: `r204.json`'s 192 leaves have `Reference.ReferenceDates` only; the translator folds
  `ReferencePrsnId` from `DoctorTypes` over `null`, so the local param is the literal `null` (object)
  and the string method has no applicable overload. The data creator's schema snapshot (2026-10-08)
  predates `DoctorTypes` on 204 (`f71e54d`, 2026-10-19). Filed in translator › Reach and
  rea-proto-data-creator › Integration; plan data-creator-204-doctor-types drafted.

## Decisions & pitfalls
- `git fetch` of the kernel (read-only) shows `origin/develop` two commits past the local `2704043`
  (301 性別 translator, `e1a33b9`); neither touches 204, so citations stay at `2704043`.
- The `object` typing of a `null` local param is inferred from RulesEngine 6.0.1 / Dynamic LINQ
  behaviour — no dotnet here to execute it; the message text matches that path exactly.
- Fixture `fixtures/kernel/204.json` (ui save of 2026-10-08) lacks `DoctorTypes` too — it is not a
  model for the fix.

## TODO
- Owner: sign the plan; refresh the snapshot, rebuild, re-post 204, re-run the jobs.
- Kernel request (plan › step 4): refuse an empty `DoctorTypes` at translate time.

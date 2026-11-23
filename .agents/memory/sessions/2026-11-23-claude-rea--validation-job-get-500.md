# 2026-11-23 | claude | rea | validation-job-get-500

## Task
Owner: 檢核結果 is wired to the kernel; `GET /api/v1/ValidationJob` for 院所 3531012837 answers 500
for one 費用年月 and `200 []` for the others, though the back end says the 院所 has data. Find out why.

## Done
- Cause found, kernel side (`demo@623250f`, read-only): `d9ff175` (2026-11-12) turned
  `ValidationJob.UpdatedAt` from one BSON date into a `[{DateTime,Status}]` history, mapped
  `OwnsMany` in EF; the GET reads through EF and fails on every document written before that day,
  while the worker's driver path (custom serializer, `$isArray` pipeline) still accepts them. No
  data rewrite, no Mongo-backed test. Probed on `:8081`: any page holding a job with
  `CreatedAt < 2026-11-12` → 500; `≥ 2026-11-13` → 200; a month with no job → `200 []`.
- The failing month in the owner's screenshot is 2026-07 (window `ge 2026-07-01+08:00`), where the
  院所's one post-change job and its older jobs live; 2026-06 answers `[]` that day. Reproduced in Docker (sdk:10.0 + mongo:7, Model project at
  `623250f`): EF `Document element 'UpdatedAt' is DateTime when BsonArray is required.`; driver OK.
- validation-job-api rewritten against `623250f`: `RuleCodes`, string `Status`, the `UpdatedAt`
  history, the `ClaimResult` read endpoints, the 500 (seen / why / what follows); index hook.

## Decisions & pitfalls
- `$top=1` with `$orderby=CreatedAt asc` vs `desc` on the same filter splits a mixed page into its
  oldest and newest row — the fastest way to tell "bad document" from "bad query" with no log access.
- A `CreatedAt` window is the probe for a schema change: the boundary matched the commit date.
- A `[BsonSerializer]` on an `OwnsMany` navigation is dead for EF reads; only the driver honours it.
- Kernel tests use `MockValidationJobSL`, so a store-shape regression never shows in CI.
- Not this task's, left: validation-result.md L5 still says no kernel endpoint returns a result
  (`demo` has `GET /api/v1/ClaimResult` since `f7c4bd9`; ui `6db8dcd` reads it).

## TODO
- Owner → kernel team: rewrite pre-2026-11-12 `validation_jobs` documents' `UpdatedAt` into the
  array shape (or read via the driver); the API log holds the exception under the `traceId`.
- Owner: decide whether the ui adds `CreatedAt ge 2026-11-12T00:00:00+08:00` as a stopgap (a plan).
- validation-result.md: re-cite against ui `6db8dcd` / kernel `f7c4bd9` (ClaimResult API).

# rea / validation-job-api

The kernel's validation-job contract: how the ui asks `REA_kernel` to check a declaration batch and
how it learns the outcome. Cited at `REA_kernel@623250f` (`demo`, what `:8081` serves; paths under
`src/`), `8b852f3` (`develop`) where marked. The kernel's own `docs/ValidationJob.md` describes the
worker side and, at `:206-208`, two read endpoints that do not exist in the controller; the
controller is the evidence here. The ui's client is `REA_UI@e7e7cb7 src/api/modules/validationJob/`
(plan hospital-data-upload; the 檢核結果 page reads through it since `6db8dcd`); the prototype's
older equivalent (`ValidationJob/Batch`, CSV upload) is declare-verify › Part 3.

## Create — `POST /api/v1/ValidationJob`
- Body: a JSON array of `ClaimBatchKey` (`API/NHI.API.ClaimValidator/Controllers/V1/ValidationJobApiController.cs:23-24`),
  a record of `HospId`, `HospDataType`, `ApplType` (strings), `FeeYm`, `ApplDate` (`DateTime`), all
  five `[JsonRequired]`, `OrderCode` (`string?`, default null — null means the whole batch, a value
  means that 醫令 only) and, since `f356a5e` (2026-11-16, `demo`), `RuleCodes` (`string[]?`, null =
  the whole rule tree) (`Model/NHI.Model.ClaimValidator/POCO/V1/Jobs/ClaimBatchKey.cs:15-23`).
- Names are exact: `PropertyNamingPolicy = null` (`API/NHI.API.ClaimValidator/Program.cs:10`), so the
  wire is PascalCase, which the ui's request interceptor produces from camelCase (rea-ui › Folders).
  These are the 資料表檔 column names `HOSP_ID, HOSP_DATA_TYPE, FEE_YM, APPL_TYPE, APPL_DATE, ORDER_CODE`
  in PascalCase.
- One job per element, status `Pending` (`Service/NHI.Service.DTO.ClaimValidator/Implementation/V1/ValidationJobSL.cs:11-27`);
  the answer is `200` with `[{ "id": "<ObjectId>" }]`, lowercase `id` from an anonymous object
  (`ValidationJobApiController.cs:39`). The owner's swagger run on 2026-10-07 posted one element
  with `FeeYm`/`ApplDate` as `2026-10-07` and got one id back.
- Dates: the worker hands `FeeYm` and `ApplDate` unchanged to the claim query
  (`ETL/NHI.ETL.ClaimValidator/Workers/ClaimValidationWorker.cs:113`, `IClaimDataSL.cs:20`, at
  `8b852f3`). A date-only string binds with `Kind = Unspecified`, like the mock data's
  `new DateTime(2026, 4, 1)` (`Service/NHI.Service.DAO.ClaimValidator/Implementation/V1/MockClaimSL.cs:117`,
  `8b852f3`); a `Z`-suffixed timestamp binds as UTC. Whether that changes the query's matches is not
  tested — inferred: send `YYYY-MM-DD`. The store serves it back as UTC midnight
  (`"FeeYm":"2026-07-01T00:00:00Z"`, the probe below).

## Read — `GET /api/v1/ValidationJob`
- The only job read: an OData query over every `ValidationJob`, `$filter`, `$orderby`, `$top`,
  `$skip` allowed (`ValidationJobApiController.cs:45-47`), answered by EF Core —
  `DbContext.ValidationJobs.AsNoTracking()` (`Service/NHI.Service.DAO.ClaimValidator/Implementation/V1/ValidationJobSL.cs:49-50`).
  No `/{id}` route. Results are read elsewhere since `f7c4bd9` (2026-11-19, `demo`):
  `GET /api/v1/ClaimResult?JobId=…` (`OrderCode`, `OrderCodeResult`, `ErrorCode` filters; OData page
  50, `$top` ≤ 200) and `GET /api/v1/ClaimResult/Summary?JobId=…`, both `404` for an unknown job
  (`Controllers/V1/ClaimResultApiController.cs:16-45`); `POST /api/v1/ValidationJobByRuleCode`
  (`f356a5e`) is a third entry, not read here. The ui's 檢核結果 page lists jobs by 院所 and 費用年月:
  `ClaimBatch/HospId eq '<id>' and ClaimBatch/FeeYm ge <YYYY-MM>-01T00:00:00+08:00 and
  ClaimBatch/FeeYm lt <next month>-01T00:00:00+08:00` (`REA_UI src/utils/validationResult/claimResult.js:94-111`),
  200 a page, every page or nothing (`src/api/modules/validationJob/index.ts:59-76`), then each
  job's `ClaimResult`.
- A row: `Id`, `ClaimBatch` (the key above), `Status` (`ValidationJobStatusEnum`, a string on the
  wire — `JsonStringEnumConverter`, `POCO/V1/Jobs/ValidationJob.cs:22-24`; the ui's comment at
  `index.ts:18` still says a number, its helper takes both), `RetryCount`, `LockedBy`, `LockedAt`,
  `CreatedAt`, `UpdatedAt`, `CompletedAt`, `ErrorMessage` (`ValidationJob.cs:13-46`). Since
  `d9ff175` (2026-11-12, `demo` only — `develop@200cb47` keeps `DateTime UpdatedAt`) `UpdatedAt` is
  a history, `[{ DateTime, Status }]`, one entry per Pending / Processing / final transition
  (`ValidationJob.cs:38-40`, `POCO/V1/Jobs/ValidationJobUpdateHistory.cs:9-16`). Nulls are omitted
  (`Program.cs:11`): a whole-batch job has no `OrderCode` key.

## The 500 on jobs written before 2026-11-12 (`demo`, open)
- Seen (`:8081` → the `demo` kernel, probed 2026-11-23): the page filter above for 院所 `3531012837`,
  2026-07 → `500` `{"detail":"系統處理失敗，請聯絡管理人員。","traceId":…}`; the same filter with
  `$orderby=CreatedAt desc&$top=1` → `200`, one job (created 2026-11-18, `FeeYm` 2026-07-01, `Done`,
  `RuleCodes ["101"]`); `asc&$top=1` → `500`. Any filter whose page holds a job with
  `CreatedAt lt 2026-11-12T00:00:00+08:00` → `500`; `CreatedAt ge 2026-11-13…` alone → `200`. A
  month with no job at all answers `200 []` (2026-06 for that 院所, that day). The text is the fixed
  non-Development one; the exception and its `traceId` are in the API container's log
  (`API/NHI.API.ClaimValidator/ExceptionHandling/GlobalExceptionHandler.cs:15-18`, `:31-33`).
- Why: `d9ff175` changed the stored shape of `UpdatedAt` from one BSON `DateTime` to an array, gave
  the property a driver serializer that still reads the old shape
  (`ValidationJobUpdateHistory.cs:32-40`) and mapped it `OwnsMany` in EF
  (`Model/NHI.Model.ClaimValidator/Context/ClaimValidatorDbContext.cs:56`). The worker's dequeue and
  status updates go through the driver (`ValidationJobSL.cs:17-26`, `:127-131`, `:153-156`), where
  that serializer and the `$isArray` pipeline branch (`:87-92`) accept old documents; the GET goes
  through EF, which builds an owned collection from a BSON array and does not use the attribute —
  an old document's single date fails there — reproduced 2026-11-23 against a throwaway Mongo with the
  Model project at `623250f`: EF `InvalidOperationException: Document element 'UpdatedAt' is
  DateTime when BsonArray is required.`, the driver reading the same document fine (scratch, not kept). No data rewrite came with the
  commit, and the kernel's tests never read a real Mongo
  (`test/NHI.Test.ClaimValidator/ValidationJobSLTests.cs` and the worker tests use
  `MockValidationJobSL`), so nothing caught it.
- What follows: the kernel's to fix (read-only here) — rewrite old documents once into
  `[{ DateTime: <old UpdatedAt>, Status: <Status> }]`, the shape `BuildAppendHistoryExpression`
  already builds for them (`ValidationJobSL.cs:82-86`), or stop reading the collection through EF.
  Until then the 檢核結果 page shows nothing for any 院所 + 費用年月 holding one pre-2026-11-12 job;
  `$select` is refused on this GET and a page fails whole, so the ui's only stopgap is to add
  `CreatedAt ge 2026-11-12T00:00:00+08:00` to its filter and so never list the older jobs.

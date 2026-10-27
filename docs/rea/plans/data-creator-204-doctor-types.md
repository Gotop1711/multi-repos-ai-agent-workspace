# rea — data-creator-204-doctor-types: `r204.json` leaves carry `Reference.DoctorTypes`

Status: verified
Writes: REA_PROTO_DATA_CREATOR (main)
Signed: gotop1711 — 2026-10-22
Amended: 2026-10-22 — no host capture at hand: step 1 patches 204's ReferenceFields alone, from REA_kernel@2704043 _204.cs:23-54 (ReferenceDates ApplyDate→FuncDate as well); fixture 204.json keeps its ApplyDate, one validate error
Shipped: 2026-10-22 — REA_PROTO_DATA_CREATOR@097d707 (main)
Verified: gotop1711 — 2026-10-27

## Goal
Every 204 validation job run on 2026-10-22 against the data creator's `r204.json` ended `Abandoned`
after three tries with「規則 Rule_204_群組1_Main 執行失敗：Exception while parsing expression
`ReferenceDate.HasValue && !string.IsNullOrEmpty(ReferencePrsnId) && hasDegree` - No applicable method
'IsNullOrEmpty' exists in type 'String'」(23 of 64 jobs in the owner's export; the other 41 still
`Pending`). Cause: the file's 192 leaves carry `Reference.ReferenceDates` only. The kernel's 204
translator folds the person expression from `DoctorTypes` over the literal `null`
(`REA_kernel@2704043 …/Translator/V1.1/RuleSetTranslator._204.cs:39-50`); with no `DoctorTypes` the
`ReferencePrsnId` local param is `null`, typed `object`, and `_Main` (`:63`) fails to parse on every
claim. The save validators never require a served `Reference` key, so the leaf is accepted
(translator › Reach). The data creator fills every `Reference` key its snapshot serves at its
`Default` (`REA_PROTO_DATA_CREATOR@b059b56 src/kernel.js:91-102`), and the snapshot
`schemas/RuleSchema_1.0.json` (the host's GET of 2026-10-08) predates `DoctorTypes` on 204
(`REA_kernel` `f71e54d`, 2026-10-19; `Default` `["01","02"]`, `_204.cs:45-54`). After this ships,
`r204.json`'s leaves carry `DoctorTypes` `["01","02"]` and the 204 jobs run.

## Writes
`REA_PROTO_DATA_CREATOR (main)`. The kernel is read-only; the request below is for its owners.

## Steps
1. `fix(kernel): refresh schemas/RuleSchema_1.0.json` — the owner's `GET /api/v1/RuleSchema` of the
   host, re-indented as before; `README.md:241` names the new date and sha. `node src/cli.js validate
   --target kernel fixtures/kernel/*.json` stays clean (fixture `204.json`, a 2026-10-08 ui save, has no
   `DoctorTypes` either — it is the ui's shape of that day, not a target).
2. `node src/cli.js build --in data/in --out data/out --target kernel`; confirm every `r204.json` leaf
   carries `Reference.DoctorTypes` `[{ "Fields": ["01","02"] }]` and the other fourteen files are
   byte-identical to the previous build (the snapshot's other codes should not have moved; if one did,
   note it in the log before shipping).
3. Owner: re-`POST /api/v1/RuleSet` the 204 bodies and re-run the 204 jobs.
4. Request to `REA_kernel` (not in the write set): `BuildQualificationRule` should refuse an empty
   `DoctorTypes` as it refuses empty `QualificationCodes` (`_204.cs:32-35`), or the save validators
   should require a served `Reference` key; a test with no `DoctorTypes`
   (`RuleSetTranslatorQualificationV1_1Tests.cs:36` always sends one).

## Done when
A fresh 204 job on the host completes (`Status` `Done`, no `ErrorMessage`) for a 醫令 of `r204.json`
that was `Abandoned` on 2026-10-22, e.g. `05151B` at `0132010014`/`22`/`1`, `FeeYm` 2026-07.

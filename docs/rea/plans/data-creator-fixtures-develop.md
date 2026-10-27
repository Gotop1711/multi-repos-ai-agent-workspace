# rea — data-creator-fixtures-develop: the kernel fixtures follow `REA_kernel` `develop`

Status: verified
Writes: REA_PROTO_DATA_CREATOR (main)
Signed: gotop1711 — 2026-10-27
Shipped: 2026-10-27 — REA_PROTO_DATA_CREATOR@7a4f3ec (main)
Verified: gotop1711 — 2026-10-27

## Goal
`fixtures/kernel/*.json` (18 ui saves of 2026-10-08, `REA_PROTO_DATA_CREATOR@a67cdfc`) are what the
validator must accept — the shape the kernel's `develop` takes today, nothing a branch promises. Against
the host's schema of 2026-10-27 (`REA_kernel@e1a33b9` = `origin/develop`, fetched 2026-10-27, no newer
commit) seventeen are clean and one is stale: `204.json`'s `Reference` still has `ReferenceDates`
`ApplyDate`/`ExecutionStartDate` and no `DoctorTypes`, the shape before `f71e54d` (2026-10-19,
`_204.cs:23-54`). `ApplyDate` is no longer an option, so `validate:fixtures` reports one error
(`README.md:58`, `:286-287`; `:155` still says「0 errors」); a leaf like it saves and then fails on every
claim (translator › Reach). After this ships every fixture validates clean and the README says so once.
Not in scope: `202_01`/`202_02` (`DoctorRole`, `ApplyDate`, `TRAN_INSPECT_HOSP_ID`) — current on
`develop`; they change only when `480e69e`'s branch lands there (rule-codes › 202), a plan of its own.

## Writes
`REA_PROTO_DATA_CREATOR (main)`. The kernel is read-only.

## Steps
1. `fix(fixtures): 204.json follows develop` — `Reference.ReferenceDates[0].Fields` →
   `["ExecutionStartDate", "TreatmentEndDate", "FuncDate"]` (the served `Default`, the ui's untouched
   save, `_204.cs:28-41`); add `Reference.DoctorTypes` `[{ "Fields": ["01", "02"] }]` (`:45-54`);
   `UpdatedAt` the patch time; `Main`, `Name`, `OtherNote` unchanged (204's `Main` did not move).
   `node src/cli.js validate --target kernel fixtures/kernel/*.json` → 0 errors.
2. Same commit, the words: `README.md:58` the `validate:fixtures` row loses its「one known error」;
   `:286-287` say 2026-10-08 records, `204.json` re-shaped to `develop` (`f71e54d`) on the day of
   step 1, not a ui save; `:155` stands. `src/kernel.js:6` the same note. Build output unchanged.
3. Owner, optional, same write set: a fresh 204 save from the ui against the host replaces the patched
   file as a true record; and whether the 18 keep `RuleStartDate` `2026-10-09` — the ETL applies a rule by
   the claim's `FuncDate` (`ClaimValidationWorker.cs:98`, `:212`), so as *sample* data they would need
   the build's `2026-01-01` and one 醫令 each (all are `33116B`: posted one by one at one date, each
   overwrites the last, ruleset-api › Save). As validator fixtures neither matters; the kernel does not
   check dates on save. Decide here by an `Amended:` line, or leave them.

## Done when
`npm run validate:fixtures` prints 0 errors; `git diff a67cdfc -- fixtures` touches `204.json` only
(unless step 3 was taken); the README and `kernel.js` name the re-shaped file and its date; the 15
kernel build files are unchanged but for `UpdatedAt`.

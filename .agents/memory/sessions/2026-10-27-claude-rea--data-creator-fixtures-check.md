# 2026-10-27 | claude | rea | data-creator-fixtures-check

## Task
Owner: the kernel fixtures of `REA_PROTO_DATA_CREATOR` may hold outdated values — assess; then
「204 needs updating, `develop` only, what else?」; then the plan signed.

## Done
- 18 fixtures compared key by key to the 2026-10-27 schema (`REA_kernel@e1a33b9` = `origin/develop`,
  fetched, nothing newer) and to the 2026-10-08 snapshot: only 204's `ReferenceFields` and every code's
  `Conditions` moved; fixtures carry no `Conditions`. 17 clean; `204.json` stale (`ApplyDate` no option,
  no `DoctorTypes` — saves, never runs). `202_*` match `develop`, fall at `REA_kernel@480e69e` (branch).
- Plan data-creator-fixtures-develop drafted, signed, shipped `REA_PROTO_DATA_CREATOR@7a4f3ec`, verified
  (`a315d2c`) and done — removed with its index hook; the result is the repo doc. 204's
  `Reference` re-shaped to `f71e54d` (default dates, `DoctorTypes` 01/02, `UpdatedAt` patch time), README
  row/Layout and `kernel.js:6` note; `node src/cli.js validate` 18 bodies, 0 errors. Repo doc ›
  Integration: the fixtures clause rewritten, cited at `7a4f3ec`; the doc reflowed under its cap.

## Decisions & pitfalls
- `npm run` is refused by the sandbox; `node src/cli.js …` runs. The assessment was a read-only script.
- All 18 start 2026-10-09 on 醫令 `33116B`: harmless for validator fixtures (the kernel checks no date
  on save); only a posted sample would miss the host's claims (ETL picks by `FuncDate`). Left as recorded.
- A doc-edit script that fails mid-way must not be followed by the commit on a new line — a37db85
  committed the plan header alone and was amended.

## TODO
- `202_*` and `kernel.js:63` (`DoctorRole`) wait for `480e69e` to reach `develop` — a plan then.
- Ten shipped plans await `Verified:`; `rea` is unpushed.

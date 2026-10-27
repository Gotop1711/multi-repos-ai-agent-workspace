# 2026-10-27 | claude | rea | data-creator-204-translated

## Task
Owner: plan data-creator-204-translated is signed. Ship it: the kernel build's warning and the README
say「201, 203 only」although the kernel has translated 204 since `f71e54d` (2026-10-19).

## Done
- Shipped `REA_PROTO_DATA_CREATOR@4e180c0` (main): `TRANSLATED_CODES = ['201', '203', '204']`, its
  comment cited to `REA_kernel@2704043 RuleSetTranslator.cs:280-284` and `ClaimValidationWorker.cs:235-237`
  (was `:233-235`, stale); `README.md:149-153` reads「201, 203 and 204 only」, names `r201/r203/r204.json`.
- Checked: kernel build on the 2026-09-22 exports — 15 files identical to `dd780dc`'s but for
  `UpdatedAt`; 12 warnings, none for 204; `validate:kernel` 0 errors; `validate:fixtures` the known one.
- Plan `Shipped:`; index hook; repo doc › Integration carries the warning's reach; translator › Reach 301.

## Decisions & pitfalls
- **The kernel moved under the plan.** `projects/kernel` was fast-forwarded this morning from `2704043`
  to `e1a33b9`, whose `48642c4` (2026-10-20) adds 301 to the translator (`RuleSetTranslator.cs:283`,
  `_301.cs`). The plan's Steps name three codes at `2704043`; its Done-when wants the README to match
  translator › Reach「on the day of the check」. Shipped the signed text — an amendment needs the
  owner's word in session — and put 301 into translator › Reach; the gap is the TODO below.
- 301 reads `Main.GenderCode` `1`/`2`/`3` (`_301.cs:20-33`); the data creator sends `LMT_SEX` `1` or `2`
  as a string (`src/kernel.js:67`), so `r301.json` should translate as built — inferred, no save run.
- The plan's README lines (`146-149`) were `dd780dc`'s `149-152`; it named the sentence, no amendment.

## TODO
- Owner: `npm run build:kernel`, no warning on `r204.json`, then `Verified:` — or amend this plan for
  301 (`TRANSLATED_CODES`, `README.md:41-44`, `:149-153`, re-cited to `e1a33b9`) before verifying; a
  separate plan needs the index cap raised on `main` (the index sits at its 100 wrapped lines).
- Still open from 2026-10-22: a full `RuleSchema` snapshot refresh from the host's GET.

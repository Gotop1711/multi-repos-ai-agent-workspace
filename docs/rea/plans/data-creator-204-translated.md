# rea — data-creator-204-translated: the translator warning and the README name 204

Status: verified
Writes: REA_PROTO_DATA_CREATOR (main)
Signed: gotop1711 — 2026-10-27
Shipped: 2026-10-27 — REA_PROTO_DATA_CREATOR@4e180c0
Verified: gotop1711 — 2026-10-27

## Goal
`build --target kernel` warns, per code, that「the kernel's translator handles 201, 203 only — saved
with TranslatedRules null, not checkable by a ValidationJob yet」(`REA_PROTO_DATA_CREATOR@097d707
src/kernel.js:516`, from `TRANSLATED_CODES = ['201', '203']` at `:39`, cited to the kernel of
2026-10-08), and the README says the same (`README.md:146-149`). The kernel has translated 204 since
`f71e54d` (2026-10-19; `REA_kernel@2704043 Implementation/V1/Translator/V1.1/RuleSetTranslator.cs:280-
284`, translator › Reach), and the 204 jobs of 2026-10-22 ran on `r204.json`. A user is told the one
file they just fixed is uncheckable. After this ships the warning covers the twelve untranslated codes
and `r204.json` is named with `r201.json` and `r203.json` as a file that proves the round trip.
Split out of plan data-creator-kernel-scripts on the owner's word, 2026-10-27.

## Writes
`REA_PROTO_DATA_CREATOR (main)`: `src/kernel.js` (one constant and its comment), `README.md:146-149`.

## Steps
1. `fix(kernel): the translator warning names 204` — `TRANSLATED_CODES` becomes `['201', '203',
   '204']`, the comment at `src/kernel.js:36-38` re-cited to `REA_kernel@2704043
   RuleSetTranslator.cs:280-284`; `README.md:146-149` reads「201, 203 and 204」and names the three
   files that prove the round trip. Check: `node src/cli.js build --in data/in --out data/out
   --target kernel` on the 2026-09-22 exports prints the warning for twelve codes, not for 204, and
   every file is identical to `097d707`'s build but for `UpdatedAt`.

## Done when
The owner runs the kernel build and sees no warning on `r204.json`; the README's list of translated
codes matches translator › Reach on the day of the check.

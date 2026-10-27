# rea — data-creator-301-translated: the warning names 301, and the schema snapshot is the host's of 2026-10-27

Status: verified
Writes: REA_PROTO_DATA_CREATOR (main)
Signed: gotop1711 — 2026-10-27
Shipped: 2026-10-27 — REA_PROTO_DATA_CREATOR@efe44f2 (warning, README), @a67cdfc (schema snapshot)
Verified: gotop1711 — 2026-10-27
Verified

## Goal
The kernel's translator handles 301 since `48642c4` (2026-10-20; `REA_kernel@e1a33b9
Implementation/V1/Translator/V1.1/RuleSetTranslator.cs:280-284`, `RuleSetTranslator._301.cs:16-36`,
translator › Reach): `Main.GenderCode` `1`/`2` against the second character of `IdAes`, `3` the intersex
test. The data creator says 201, 203 and 204 (`REA_PROTO_DATA_CREATOR@4e180c0 src/kernel.js:40`,
`README.md:41-44`, `:149-153`), so its warning names `r301.json` uncheckable while the kernel checks it.
Its 301 bodies fit as built — `GenderCode` is the string `1` or `2` from `LMT_SEX` (`src/kernel.js:67`,
`rules/r301.js`); inferred from source, no save executed. Separately, the validator's schema is the
host's GET of 2026-10-08 (`schemas/RuleSchema_1.0.json`, `README.md:281`). The host's GET of 2026-10-27
(`sources/2026-10-27-rule-schema-get.json.md@73e02a861939`, pretty-printed; 20 codes, L11-12) carries the
same `MainFields` and `ReferenceFields` for all twenty codes — the 204 patch of `097d707` is exactly the
host's (L8704) — and differs only in `Conditions` (`Age` 基準日 `06`–`08` gone, `SubMainDiagnosisCode`'s
22 fields, `PrefixLen` L500, `Robotic`, `TreatmentArea`, `TreatmentItems`, `PartCode`; 201 and 203 lost
a `Disabled`), which no body the creator builds carries. After this ships the warning covers eleven codes,
the README names four files that prove the round trip, and the snapshot is the host's of 2026-10-27.

## Writes
`REA_PROTO_DATA_CREATOR (main)`: `src/kernel.js` (the constant and its comment at `:36-40`; the schema
comment at `:16-17`), `README.md:41-44`, `:149-153`, `:281`, `schemas/RuleSchema_1.0.json`.

## Steps
1. `fix(kernel): the translator warning names 301` — `TRANSLATED_CODES` becomes `['201', '203', '204',
   '301']`, its comment re-cited to `REA_kernel@e1a33b9 RuleSetTranslator.cs:280-284` (301 since
   `48642c4`, 2026-10-20); `README.md:41-44` and `:149-153` read「201, 203, 204 and 301」and name
   `r301.json` with the other three. Check: `npm run build:kernel` prints the warning for eleven codes,
   not for 301; every file identical to `4e180c0`'s build but for `UpdatedAt`.
2. `chore(schema): snapshot from the host's GET of 2026-10-27` — `schemas/RuleSchema_1.0.json` is the
   response body as served (one line, as today), `README.md:281` and `src/kernel.js:16-17` dated
   2026-10-27 (`REA_kernel@e1a33b9`). Check: `validate:kernel` 0 errors and every file identical but for
   `UpdatedAt` (Main and Reference did not move); `validate:fixtures` — a fixture that now fails on a
   `Conditions` value (a 基準日 `06`–`08`) is reported as a fact about that recorded save, not patched.

## Done when
The owner runs `npm run build:kernel` and sees no warning on `r301.json`; `README.md:281` and the
schema file match the GET of 2026-10-27; the README's translated codes match translator › Reach that day.

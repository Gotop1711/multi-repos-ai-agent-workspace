# rea — data-creator-kernel-scripts: `npm run` names the kernel build, and the README leads with it

Status: verified
Writes: REA_PROTO_DATA_CREATOR (main)
Signed: gotop1711 — 2026-10-27
Shipped: 2026-10-27 — REA_PROTO_DATA_CREATOR@3541d68 (scripts), @dd780dc (README)
Verified: gotop1711 — 2026-10-27

## Goal
A user of `REA_PROTO_DATA_CREATOR` who wants kernel-version data — the only data the current service,
`REA_kernel`, takes — finds one command and runs it. Today (`REA_PROTO_DATA_CREATOR@097d707`)
`package.json:10-13` has two scripts, `build` and `rules`, and `build` writes the **proto** target: the
CLI's default `--target proto` (`src/cli.js:45`) is the retired back end's body. There is no script for
`--target kernel`, none for `validate`, and the package `description` (`:5`) still says「→
RuleSave_batch_payload for NhiDeclareVerify」. The README never mentions `npm run`: its Run block
(`README.md:60-69`) lists raw `node src/cli.js` commands with the kernel one first and the proto one
second, after 57 lines of terms and a pipeline diagram drawn for the proto body, and the kernel's own
section begins at line 88. Every kernel build to date was typed in session (plan data-creator-204-
doctor-types › step 2). After this ships `npm run` lists each script with its purpose, `npm run
build:kernel` writes `data/out/kernel/r<code>.json`, and the README's first screen says so.

## Writes
`REA_PROTO_DATA_CREATOR (main)`: `package.json` and `README.md` only. The CLI's own default stays
`proto` — the kernel plan promised「`--target proto` (default) is today's output, unchanged」— and so
does `npm run build` (owner, 2026-10-27): the kernel build has its own name. Nothing under `src/`,
`rules/`, `schemas/`, `fixtures/`; the stale translator warning is plan data-creator-204-translated.

## Steps
1. `chore(scripts): name both targets` — `package.json`: `build:kernel` (`build --in data/in --out
   data/out --target kernel`), `validate:kernel` (`validate --target kernel data/out/kernel/r*.json`),
   `validate:fixtures` (`… fixtures/kernel/*.json` — 1 known error, fixture `204.json`), `build:proto`,
   `validate:proto` (`data/out/RuleSave_batch_payload/r*.json`), `rules`; `build` stays the proto
   build, unchanged (owner, 2026-10-27), and the README says so next to `build:kernel`. Extra flags
   pass through — `npm run build:kernel -- --batch-size 1000 --split`. The `description` names both
   back ends, kernel first; `version` `0.3.0`.
2. `docs(readme): the kernel build first` — a「Quick start」block under the title, before Terms:
   copy the two `<TABLE>_Data.csv` exports into `data/in/`; `npm run build:kernel`; the fifteen files
   appear in `data/out/kernel/`; each `r<code>.json` is one `POST /api/v1/RuleSet` body, all-or-nothing,
   `--batch-size` to split; only 201, 203 and 204 are evaluated by a `ValidationJob` today (translator
   › Reach), so `r203.json`, `r201.json`, `r204.json` prove the round trip and the rest prove
   acceptance; what to do when a file is「not written (errors)」. The Run section lists the scripts
   with the raw command each expands to, `build` marked as the proto build; the proto commands and
   the pipeline diagram move below The kernel target, labelled as the retired back end's.
3. Check, before `Shipped:`: `npm run build:kernel` on the 2026-09-22 exports writes 15 files, each
   identical to `097d707`'s build but for `UpdatedAt`; `npm run validate:kernel` 0 errors;
   `npm run validate:fixtures` the one `204.json` error; `npm run build` unchanged, 12 763 bodies.

## Done when
The owner, reading the README's first screen only, runs `npm run build:kernel` on fresh exports and
posts `data/out/kernel/r203.json` without opening `src/cli.js`; `npm run` prints every script with a
purpose a newcomer understands; and `npm run build` does what the README says it does.

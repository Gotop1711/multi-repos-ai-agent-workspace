# 2026-11-25 | claude | rea | ui-addon-kernel-api

## Task
Owner: the 加成 API spec is out — three pages from the system architect (AddOn Config, Backend API,
Frontend). Then the answers: AddOnConfig on the kernel's `demo`; the owner relays the EF/driver split;
branch `feature-addOn-extra`; the `DayTiers` case explained again, then ruled (b) with a dated exit.

## Done
- Ingested the three pages verbatim (`sources/2026-11-25-addon-config{,-backend-api,-frontend}-spec.md.md`).
- Checked the Frontend page against `REA_UI@2843adf`: F1, F2, F4, F5, F9 describe the code as it is.
  Gaps: the mock gets a PascalCase body under F1 (`mock/index.js:233`); F5 must check `errors` is an
  array (`ValidationProblemDetails` has an object); `dayTiers` keys would go out as `Weekend` while
  `scope.day` stays `weekend`. Ten mock sets: every key in the spec's types, round trip lossless.
- Kernel: no AddOn code anywhere; `develop@200cb47` has RuleSet on the MongoDB driver, `demo@623250f` EF.
- add-on: › The kernel contract (new; target `demo`; `dayTiers` keys verbatim with the exit), › The
  document re-cited at `@2843adf`, › API and mock. Plan ui-addon-kernel-api (draft): the exact changes
  and tests; ruling 3 → step 1 (`verbatimKeys` in `caseTransform.js`, `VERBATIM_KEYS = ['dayTiers']`
  with the exit in its comment, two tests); Writes `feature-addOn-extra` = `develop` = `9180866`, `src`
  unchanged over `2843adf`. Plan ui-addon-daytiers-case (draft, blocked on kernel AddOnEvaluate
  code): the removal, or `Abandoned: — decided: keep` if the kernel matches exactly. Index hooks.

## Decisions & pitfalls
- Built against a rewritten mock: no kernel to test against. The spec is the reference until kernel
  code exists; differences then become `Amended:` lines.
- Option (b) touches only the add-on payload, not every kernel path (first draft wrong). `feeTiers`
  dropped from the list: its keys are digits the pass never touches.
- A future task lives in a blocked draft plan, listed in the index read every session; a log's TODO is
  read for three sessions, then gone. The fact itself goes in the module.

## TODO
- Owner: `Writes: REA_UI (feature-addOn-extra)` and `Signed:` on plan ui-addon-kernel-api; then the
  child changes. Tell the architect the `DayTiers` keys arrive lower-case (B L13 already stores as is).
- add-on › The page / › State and domain still cite `@8242685`; `5e23e52` changed the evaluator.

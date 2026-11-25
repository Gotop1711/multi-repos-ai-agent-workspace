# 2026-11-25 | claude | rea | ui-addon-kernel-api

## Task
Owner: the 加成 API spec is out — three pages from the system architect (AddOn Config, Backend API,
Frontend), attached in session. Then the owner's answers: AddOnConfig goes on the kernel's `demo`;
the owner relays the EF/driver split; branch `feature-addOn-extra`; explain the `DayTiers` case again.

## Done
- Ingested the three pages verbatim (`sources/2026-11-25-addon-config{,-backend-api,-frontend}-spec.md.md`).
- Checked the Frontend page against `REA_UI@2843adf` (`develop`): F1, F2, F4, F5, F9 all describe
  the code as it is. Gaps: under F1 the mock gets a PascalCase body (`mock/index.js:233` does not
  camelize, the RuleSet route does at `:137`); F5 must check `errors` is an array (a
  `ValidationProblemDetails` has an object); `dayTiers` keys go out upper-cased (`Weekend`) while
  `scope.day` stays `weekend`.
- A script over the ten mock rule sets: every key is in the spec's types; a PascalCase round trip
  returns them unchanged.
- Kernel fetched: no AddOn code on any branch. `develop@200cb47` moved RuleSet from EF to the MongoDB
  driver (`1041c01`, 2026-11-20); `demo@623250f` still has EF, and the spec's storage copies EF.
- add-on: › The kernel contract (new), › The document re-cited at `@2843adf` (qualifiers, bed,
  standalone, subtotalPercent), › API and mock; plan ui-addon-kernel-api (draft) with the exact
  changes, tests and three questions; index hooks. Answers written into the plan (Writes body,
  › Rulings and the open question) and add-on › The kernel contract (target branch).

## Decisions & pitfalls
- The plan builds against a rewritten mock: nothing in the kernel to test against. The spec counts
  as a reference until kernel code exists; differences then become `Amended:` lines.
- `check` folds at 100 **bytes** (`fold -w 100`): a CJK character costs 3. The index sat at 120, so
  the new plan line needed the add-on hook cut below 100 bytes.
- No child write; the round-trip script lives in `.agents/scratch/2026-11-25-addon-check/`.
- The first draft said option (b) touches every kernel path. It does not: only the add-on has keys
  named `dayTiers` / `feeTiers`. Corrected in the plan.

## TODO
- Owner: decide the `DayTiers` key case with the architect, (a) or (b) (plan › question 3);
  then add `Writes: REA_UI (feature-addOn-extra)` and `Signed:` to the header.
- add-on › The page / › State and domain still cite `@8242685`; `5e23e52` changed the evaluator
  (standalone, subtotalPercent). A re-cite is due.

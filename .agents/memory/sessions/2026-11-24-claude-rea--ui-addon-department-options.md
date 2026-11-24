# 2026-11-24 | claude | rea | ui-addon-department-options

## Task
Owner, on a colleague's table and then the page behind it: the 加成 tab cannot express five 科別
(內分泌科, 感染科, 胸腔暨重症加護, 老人醫學科, 脊椎骨科), so they fall to 其餘科別 — it needs fixing.

## Done
- Cause: the add-on's compiled-in `DEPARTMENT_OPTIONS` (`REA_UI@f07ae93`) has 34 of the 50 codes of
  the kernel's `PXX/997`. Plan ui-addon-department-options (draft): the 50-entry list, a drift test.
- The page screenshot, ingested (`rea-ui/sources/2026-11-24-addon-00105b-rule-set.png`), shows a
  second defect: 加成小計 87.0% 最高 adds a 醫學中心／區域醫院 item to a 地區醫院 one — the evaluator
  never reads 層級別. Plan ui-addon-level-evaluation (draft): `multi` conditions restrict a case.
- Both tried on a disposable copy of the ui (`.agents/scratch/2026-11-24-ui-addon`, its own git):
  56 files / 1019 tests, then 1023; the rule set reads 70 / 0; all ten seed summaries unchanged.
- add-on › Known limits: the option-list gaps, the evaluator's blind fields, the 360 cut.

## Decisions & pitfalls
- The harness refused the edit of `dictionary.js` before `Signed:` (and a `curl` of the demo kernel's
  options endpoint). A test file written in the same turn did land; removed, the child is clean.
- A copy under `.agents/scratch/` with `node_modules` symlinked runs vitest and eslint as the child
  does; plain `node` imports `src/utils/addOn/*.js` directly (relative imports, `.js` suffixes).
- Adding 層級別 as one more sampled field overran `MAX_COMBOS`: the cut dropped the 年齡 ≥ 5 cases and
  最低 read 20. Sampling one value per list membership fixed it (864 → 72 cases).
- Per-value sampling must stay for 日 and 費用: their tier maps give each value its own 成數.
- My first expected sums listed 10 (the night item alone) — impossible, 其餘科別 always joins it.
- No Chrome tool in this session; the simulation is the evaluator run on the rebuilt rule set.

## TODO
- Owner: `Writes:` + `Signed:` on either plan (branch names proposed in each); the agent then
  applies it, runs the tests and adds `Shipped:`. They share no file.
- Owner: 醫令類別 / 處方調劑方式 lists are short the same way (add-on › Known limits) — plan or leave.
- add-on's body is cited at `REA_UI@8242685`; `develop@f07ae93` merges `5e23e52` (多組資格, 病房別,
  加成小計, the 組合 dialog) — a re-cite is due.

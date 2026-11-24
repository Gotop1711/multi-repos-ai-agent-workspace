# 2026-11-24 | claude | rea | ui-addon-department-options

## Task
Owner, on a colleague's table and then the page behind it: the 加成 tab cannot express five 科別
(內分泌科, 感染科, 胸腔暨重症加護, 老人醫學科, 脊椎骨科), so they fall to 其餘科別 — it needs fixing.
Then: plan ui-addon-department-options signed (`feature-addOn-extra`) — implement it.

## Done
- Cause: the add-on's compiled-in `DEPARTMENT_OPTIONS` (`REA_UI@f07ae93`) has 34 of the 50 codes of
  the kernel's `PXX/997`. Plan ui-addon-department-options: the 50-entry list, a drift test.
- The page screenshot, ingested (`rea-ui/sources/2026-11-24-addon-00105b-rule-set.png`), shows a
  second defect: 加成小計 87.0% 最高 adds a 醫學中心／區域醫院 item to a 地區醫院 one — the evaluator
  never reads 層級別. Plan ui-addon-level-evaluation (draft, held: see TODO).
- Both tried first on a disposable copy (`.agents/scratch/2026-11-24-ui-addon`, its own git).
- Signed plan, step 1 applied on `feature-addOn-extra` (= `develop@f07ae93`, the owner's rebase):
  vitest 56 / 1019, lint 0 errors; the owner committed `REA_UI@d6c9f9c` (blobs = tested), `Shipped:`.
- add-on › Known limits: the option-list gaps, the evaluator's blind fields, the 360 cut.

## Decisions & pitfalls
- Before `Signed:` the harness refused the child edit (and a `curl` of the demo kernel's options
  endpoint); after it the edit went through but `git commit` in the child was refused again, as on
  2026-11-19 — the owner committed; `Shipped:` added after comparing the blobs.
- The owner named an existing, merged branch (`origin` gone) and had already rebased it onto
  `develop`; the plan's body branch was rewritten to match the signed `Writes:`.
- A copy under `.agents/scratch/` with `node_modules` symlinked runs vitest and eslint as the child
  does; plain `node` imports `src/utils/addOn/*.js` directly.
- Adding 層級別 as one more sampled field overran `MAX_COMBOS` (最低 read 20); sampling one value per
  list membership fixed it (864 → 72 cases). 日 and 費用 keep per-value samples (tier maps).

## TODO
- Owner: `npm run dev` per the plan's Done when; merge `feature-addOn-extra` into `develop`;
  `Verified:` on ui-addon-department-options; add-on › Known limits then re-cites `develop`.
- Plan ui-addon-level-evaluation held as draft (owner: it may diverge from the requirement's goal);
  clarify the goal with the owner before amending it. 醫令類別 / 處方調劑方式 short lists — plan or leave.
- add-on's body is cited at `REA_UI@8242685`; `develop@f07ae93` merges `5e23e52` — a re-cite is due.

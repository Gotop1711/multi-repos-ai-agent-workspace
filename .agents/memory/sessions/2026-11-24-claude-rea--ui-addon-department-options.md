# 2026-11-24 | claude | rea | ui-addon-department-options

## Task
Owner, on a colleague's screenshot: the 加成 tab cannot express five 科別 (內分泌科, 感染科, 胸腔暨重症加護,
老人醫學科, 脊椎骨科), so they fall to a rule set's 其餘科別 sub-item — it needs fixing.

## Done
- Cause: the add-on's compiled-in `DEPARTMENT_OPTIONS` (`REA_UI@f07ae93`) has 34 of the 50 codes of
  the kernel's `PXX/997`; the rule editor's mock in the same repo and `REA_kernel@623250f
  docs/codes/101.md` agree on the 50. 層級別 is complete and already multi-select — the report's first
  line needs no change.
- Plan ui-addon-department-options (draft): the 50-entry list, a drift test, Style; index hook.
- add-on › Known limits: the measured gaps of the four table-backed lists (醫令類別 16/22, 處方調劑方式
  9/15 too), that the evaluator reads only 年齡 and 就醫科別 of the 其他條件, and that `canCoexist`
  ignores a 就醫科別 condition's `op`.
- No child write stands; baseline `npx vitest run` on `develop@f07ae93`: 55 files / 1016 tests.

## Decisions & pitfalls
- The harness refused the edit of `dictionary.js` before `Signed:` (and a `curl` of the demo kernel's
  options endpoint). A test file written in the same turn did land; removed again so the child is
  clean — the whole change waits for the signature, as the gate says.
- Complete the copy rather than fetch `OptionsApi`: the add-on has no backend and reads its
  dictionary synchronously; a test equal to the rule mock's list is the DRY the layout allows.
- Only 就醫科別 is in the plan — the asked question. 醫令類別 / 處方調劑方式 gaps and the two evaluator
  findings are in the module, not planned.
- zsh aborts a `grep` line on an unquoted `--include=*.md` (`no matches found`); quote globs.

## TODO
- Owner: add `Writes: REA_UI (<branch>)` and `Signed:` to the plan (branch name proposed there);
  then the agent applies step 1, runs the tests and adds `Shipped:`.
- Owner: decide whether 醫令類別 / 處方調劑方式 are completed the same way, and whether 層級別 should
  count in 加成小計 (a plan each, if yes).
- add-on's body is cited at `REA_UI@8242685`; `develop@f07ae93` merges `5e23e52` (多組資格, 病房別,
  加成小計, the 組合 dialog; the repo's `docs/addon-board-design.md` §14–16) — a re-cite is due.

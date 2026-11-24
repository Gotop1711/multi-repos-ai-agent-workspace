# rea — ui-addon-level-evaluation: 加成小計 counts 層級別 and the other list conditions

Status: draft

## Goal
Found on the rule set behind plan ui-addon-department-options (the owner's screenshot, 2026-11-24:
`docs/rea/rea-ui/sources/2026-11-24-addon-00105b-rule-set.png.md@3387b7e929e7`, read from its picture
`….p1.jpg@1153ab78b298`): order code
00105B, seven ungrouped sub-items — A001 17 and A002 7 for 層級別 醫學中心、區域醫院; A003 40, A004 30,
A005 15 and the night item E001 10 for 地區醫院; D001 20 under five years. The page reads **加成小計
87.0% 最高**. No case earns that: 87 = A001 17 + A003 40 + D001 20 + E001 10, a 醫學中心／區域醫院 item
and a 地區醫院 item in one case. A 地區醫院 case tops out at 70 (A003 + D001 + E001).

Cause, at `REA_UI@f07ae93` (`develop` = `origin/develop`): of a sub-item's 其他條件 the evaluator reads
年齡 and 就醫科別 only (`src/utils/addOn/evaluate.js:69-86`; `:86` says the rest do not restrict), and
the summary's case list samples the same two (`:187-192`, `:217-223`). A 層級別 condition is stored
and shown but never decides anything — against the file's own model, step 1: every set dimension
must match (`:2`). Run on that rule set, `summarizeRuleSet` gives 87, and after plan
ui-addon-department-options it still does (內分泌科 then reads 37 = A002 7 + A004 30).

When this ships a condition of kind `multi` — 層級別, 醫令類別, 處方調劑方式, 就醫科別
(`src/utils/addOn/dictionary.js:105,111,115,128`) — restricts a case by its 包含／不包含 list, in the
evaluation, in the summary's case list and in the 條件擇一 test of a group. The rule set above then
reads 最高 70.0%, 最低 0; per case, 地區醫院 外科 40, 醫學中心 外科 17, 診所 nothing.

Three things the owner is choosing by signing:
1. **All four `multi` fields, not 層級別 alone.** One rule (the dictionary's `kind`), no field named
   in the evaluator; the 就醫科別 special case goes. The narrower alternative names `level` beside
   `department` in three places.
2. **A case that does not say its 層級別 fails an 包含 condition**, as 就醫科別 and the seven dimensions
   already do (`:36-37`, `:82-84`). The summary supplies every value itself; a caller of the mock's
   `POST /api/v1/AddOnEvaluate` (`mock/addOnApi.js:53`) must now send `level` to hit such an item.
3. **The case list samples one value per distinct list membership** instead of every listed value.
   Needed, not a nicety: `caseCombos` cuts later fields' samples once the product passes 360
   (`:263-269`), and 27 科別 × 4 層級 × 4 時段 × 2 年齡 = 864 would drop the 年齡 ≥ 5 cases — 最低 would
   read 20. By membership the same rule set is 3 × 3 × 4 × 2 = 72 cases.

Left alone: 案件分類 and 醫事類別 (`catmulti`), the code fields and 機械手臂 still never restrict;
`canCoexist` still compares two lists without their `op` (add-on › Known limits); the repository's own
`docs/addon-board-design.md` §7 list of `case` fields is its author's to extend.

## Writes
`REA_UI (feature-addOn-level-evaluation)`, branched from `develop@f07ae93`. One commit. Independent of
plan ui-addon-department-options (no file in common) — the owner may name that plan's branch here.

## Style
The change stays inside `src/utils/addOn/evaluate.js` and its test: one private helper reads the
dictionary (`fieldOf`, already this module's neighbour — `ruleSet.js:5` imports it the same way), the
three `department` special cases become that helper, one private helper picks the samples. No new
file, no new export, no change to the stored document, the views or the store. Tests go in the
existing `tests/unit/utils/addOn/evaluate.test.js`, built with the `ruleSet.js` factories as
`qualifiers.test.js` does.

## Steps
1. `fix(add-on): 層級別等清單條件納入加成計算，不同層級的成數不再加在一起` — `evaluate.js`, against
   `f07ae93`:
   ```diff
   -import { qualifierLabel } from './dictionary.js';
   +import { fieldOf, qualifierLabel } from './dictionary.js';
   @@ after `restricts` (:36-37)
   +// 其他條件裡「包含／不包含一份清單」的欄位（層級別、醫令類別、處方調劑方式、就醫科別）的清單；
   +// 其餘欄位回 null
   +const listOf = condition => {
   +  const field = fieldOf(condition.field);
   +  return field?.kind === 'multi' ? (condition.params || {})[field.valueKey] || [] : null;
   +};
   @@ resolvePercent (:82-86)
   -    } else if (condition.field === 'department') {
   -      const hit = (params.departmentOptions || []).includes(caseInput.department);
   +    } else if (listOf(condition)) {
   +      const hit = listOf(condition).includes(caseInput[condition.field]);
          if (condition.op === 'notIn' ? hit : !hit) {return null;}
        }
   -    // 其餘欄位（案件分類、層級別…）案件未提供時視為不限制
   +    // 其餘欄位（案件分類、醫事類別、代碼類…）案件未提供時視為不限制
   @@ after `sortedUnique` (:185)
   +// 落在同一批清單裡的值，每個子項目的結果都一樣：各留一個代表
   +const representatives = lists => {
   +  const seen = new Set();
   +  return [...new Set(lists.flat())].filter(value => {
   +    const signature = lists.map(list => list.includes(value)).join();
   +    return !seen.has(signature) && Boolean(seen.add(signature));
   +  });
   +};
   @@ caseSpace (:190-193, :221-223, :229-231)
   -    dayType: [], region: [], visitType: [], feeCategory: [], specialty: [],
   -    bedType: [], department: []
   +    dayType: [], region: [], visitType: [], feeCategory: [], specialty: [], bedType: []
      };
   +  const advLists = {};
   …
   -        } else if (condition.field === 'department') {
   -          collect('department', (condition.params || {}).departmentOptions);
   +        } else if (listOf(condition)) {
   +          advLists[condition.field] = [...(advLists[condition.field] || []), listOf(condition)];
            }
   …
        space[key] = used[key] ? [...values[key], OTHER] : [null];
      });
   +  Object.keys(advLists).forEach(key => {
   +    space[key] = [...representatives(advLists[key]), OTHER];
   +  });
   @@ scopesCoexist (:379-380, :390)
   -const scopeDepartments = scope => (scope?.adv || [])
   -  .find(entry => entry.field === 'department')?.params?.departmentOptions;
   +const scopeLists = scope => Object.fromEntries((scope?.adv || [])
   +  .filter(listOf).map(condition => [condition.field, listOf(condition)]));
   …
   -  return !disjoint(scopeDepartments(scopeA), scopeDepartments(scopeB));
   +  const listsA = scopeLists(scopeA);
   +  const listsB = scopeLists(scopeB);
   +  return !Object.keys(listsA).some(field => disjoint(listsA[field], listsB[field]));
   ```
   Tests, a new `describe` in `evaluate.test.js` over a six-item rule set shaped like the
   screenshot's (two 層級 × 外科／內科, 其餘科別 by 不包含, a 地區 night item): per case 地區 外科 40,
   醫學中心 外科 17, 地區 `AG` 30, 區域 `AG` 7, 地區 眼科 15, 醫學中心 眼科 0, 地區 外科 19:00 50; the
   summary 最高 50, 最低 0, sums `[50, 40, 30, 25, 17, 15, 7, 0]`; two five-code lists on two items
   enumerate 4 cases; `hasExclusiveMembers` true for two items of different 層級, false for the same.
2. `npx vitest run`, `npm run lint`; `Shipped:` line; add-on › 計算模型 and Known limits rewritten.

Tried in session on a disposable copy of `f07ae93` outside the child (with the other plan's change
applied too): `npx vitest run` 56 files / 1023 tests pass, the twenty earlier evaluator tests among
them unchanged; `npm run lint` 0 errors; the screenshot's rule set reads 最高 70, 最低 0, 72 cases.

## Done when
`npm run dev` with `VITE_USE_MOCK=true`, 加成 tab, a rule set with the screenshot's seven sub-items
(or the colleague's own, re-opened on the deployed build): 加成小計 reads 70.0% 最高, not 87.0%;
moving A001 and A003 into one group marks it 條件擇一. The seed rule sets read as before (00105B 70,
83037C 90, 02013B 220). Tests pass, lint clean.

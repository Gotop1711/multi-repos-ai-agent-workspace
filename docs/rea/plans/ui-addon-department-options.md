# rea — ui-addon-department-options: the 加成 tab offers every 就醫科別 the kernel's code table has

Status: shipped
Writes: REA_UI (feature-addOn-extra)
Signed: gotop1711 — 2026-11-24
Shipped: 2026-11-24 — REA_UI@d6c9f9c (feature-addOn-extra, local, over develop@f07ae93)

## Goal
Owner's instruction, 2026-11-24, on a colleague's report (a table, shown in session; the rule set it
is about: `docs/rea/rea-ui/sources/2026-11-24-addon-00105b-rule-set.png.md@3387b7e929e7`, its picture
`….p1.jpg@1153ab78b298`): five
科別 cannot be picked in a 加成 sub-item's 就醫科別 condition — 內分泌科, 感染科, 胸腔暨重症加護, 老人醫學科
(內科 in the 支付標準's grouping) and 脊椎骨科 (外科). That rule set (00105B) gives 內科 7 at 醫學中心／區域醫院
(A002) and 30 at 地區醫院 (A004), 婦兒外科 17 (A001) and 40 (A003), and every other 科別 at 地區醫院 15 by a
不包含 list (A005): the five fall to A005's 15 at 地區醫院 and to nothing at the other two 層級.

Cause, at `REA_UI@f07ae93` (`develop` = `origin/develop`): the condition's options are the compiled-in
`DEPARTMENT_OPTIONS` (`src/utils/addOn/dictionary.js:85-93`, wired at `:128-130`) — 34 codes. The
kernel's 就醫科別 is the code table `PXXT_CODE` `PXX/997` (`REA_kernel@623250f`
`src/Service/NHI.Service.DTO.ClaimValidator/Specification/V1/Codes/V1.0/_101.cs:855-858`), whose 50
codes are listed in `REA_kernel@623250f docs/codes/101.md:660-714` and, identically, in the ui's own
rule-editor mock (`REA_UI@f07ae93 mock/rulesData.js:323-350`). The sixteen the add-on lacks: `00` 不分科,
`82` 放射線科, `83` 病理科, `84` 核醫科, `2A` 結核科, `2B` 洗腎科, `AG` 內分泌科, `AH` 感染科, `AI` 潛醫科,
`AJ` 胸腔暨重症加護, `AK` 老人醫學科, `FA` 放射診斷科, `FB` 放射腫瘤科, `GA` 口腔顏面外科, `HA` 脊椎骨科,
`TB` 肺結核. No code is extra and no shared label differs. The live table was not read (the probe of
the demo kernel's `GET /api/v1/Options/PxxtCode/PXX/997` was refused in session); the two in-tree
lists are the evidence.

When this ships the add-on's list is those 50 codes, same labels, same order, and a test fails if it
and the rule editor's list part again. Nothing else changes: the stored document, the evaluator and
the other option lists stay as they are (add-on › Known limits holds what was seen there).

The report's other line — 醫學中心 and 區域醫院 in one sub-item — needs no change: 層級別 is already a
multi-select with all four of the kernel's values (`dictionary.js:49,105`), and A001 / A002 use it so.
The same picture's 加成小計 87.0% is a second defect, not this plan's: plan ui-addon-level-evaluation.

## Writes
`REA_UI (feature-addOn-extra)` — the owner's branch, rebased by the owner onto `develop@f07ae93` on
2026-11-24 (its `origin` branch gone, merged as that commit). One commit. Nothing in `REA_kernel`.

## Style
Conform to the file as it is: the list stays a compiled-in `[value, label]` array in
`src/utils/addOn/dictionary.js` (pure constants shared by the views, the summary text, the evaluator
and the mock), 100-column lines. No fetch of the kernel's options endpoint, no new module: the add-on
has no backend yet and its dictionary is read synchronously (YAGNI). The one new test mirrors the
source path (`tests/unit/utils/addOn/dictionary.test.js`) and reads the rule mock the way
`tests/unit/utils/rule/ruleSchemaUtils.test.js:2` does, so the two copies in the repository cannot
drift unnoticed (DRY by assertion — `src/` may not import `mock/`).

## Steps
1. `fix(add-on): 就醫科別補齊 kernel 代碼檔 PXX/997 的 50 個科別` — `src/utils/addOn/dictionary.js:85-93`
   becomes, under a one-line comment naming the source:
   ```js
   // 就醫科別：與規則編輯器同一份代碼（kernel 代碼檔 PXX/997），順序相同
   export const DEPARTMENT_OPTIONS = [
     ['00', '不分科'], ['01', '家醫科'], ['02', '內科'], ['03', '外科'], ['04', '小兒科'],
     ['05', '婦產科'], ['06', '骨科'], ['07', '神經外科'], ['08', '泌尿科'], ['09', '耳鼻喉科'],
     ['10', '眼科'], ['11', '皮膚科'], ['12', '神經科'], ['13', '精神科'], ['14', '復健科'],
     ['15', '整形外科'], ['22', '急診醫學科'], ['23', '職業醫學科'], ['40', '牙科'], ['60', '中醫科'],
     ['81', '麻醉科'], ['82', '放射線科'], ['83', '病理科'], ['84', '核醫科'], ['2A', '結核科'],
     ['2B', '洗腎科'], ['AA', '消化內科'], ['AB', '心臟血管內科'], ['AC', '胸腔內科'],
     ['AD', '腎臟內科'], ['AE', '風濕免疫科'], ['AF', '血液腫瘤科'], ['AG', '內分泌科'],
     ['AH', '感染科'], ['AI', '潛醫科'], ['AJ', '胸腔暨重症加護'], ['AK', '老人醫學科'],
     ['BA', '直腸外科'], ['BB', '心臟血管外科'], ['BC', '胸腔外科'], ['BD', '消化外科'],
     ['CA', '小兒外科'], ['CB', '新生兒科'], ['DA', '疼痛科'], ['EA', '居家照護'],
     ['FA', '放射診斷科'], ['FB', '放射腫瘤科'], ['GA', '口腔顏面外科'], ['HA', '脊椎骨科'],
     ['TB', '肺結核']
   ];
   ```
   New `tests/unit/utils/addOn/dictionary.test.js`, three cases: `DEPARTMENT_OPTIONS` equals the
   `[value, label]` pairs of the rule mock's `departmentOptions` (code 101 → condition `department`);
   the five reported codes carry their labels (`AG`, `AH`, `AJ`, `AK`, `HA`); a rule set of 內科 30
   (`in [02, AG, AH, AJ, AK]`) and 其餘科別 15 (`notIn` the same list) gives 30 for `AG` and 15 for
   `10` through `evaluateRuleSet`.
2. `npx vitest run` (55 files / 1016 tests before the change), `npm run lint`; `Shipped:` line; add-on
   › Known limits re-cited.

Step 1 applied, 2026-11-24, after `Signed:`, to the child's working tree on `feature-addOn-extra` at
`f07ae93` (`dictionary.js` modified, `dictionary.test.js` new): `npx vitest run` 56 files / 1019
tests pass, `npm run lint` 0 errors (its 5 `max-len` warnings are `MainSetting.vue`'s, there before;
the two changed files lint clean). The harness refused the agent's `git commit` in the child; the
owner committed it as `d6c9f9c` (the message above, the two files, blobs identical to those tested).

## Done when
`npm run dev` with `VITE_USE_MOCK=true`, 加成 tab, any order code, a sub-item with 其他條件 › 就醫科別:
the dropdown lists 50 科別, among them 內分泌科, 感染科, 胸腔暨重症加護, 老人醫學科 and 脊椎骨科; picking
them shows their names on the sub-item card. The colleague's rule set, re-opened, takes 內分泌科, 感染科,
胸腔暨重症加護 and 老人醫學科 into A002 and A004, 脊椎骨科 into A001 and A003, and all five into A005's
不包含 list. Tests pass, lint clean.

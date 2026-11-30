# rea — ui-main-setting-205-306: 205 / 206 / 305 / 306 主設定 follow the fields the kernel serves

Status: shipped
Writes: REA_UI (debug-ui_205-206-305-306-main-setting)
Signed: gotop1711 — 2026-11-30
Shipped: 2026-11-30 — REA_UI@5bad34c (debug-ui_205-206-305-306-main-setting, over develop@7c7e480; not pushed)
Amended: 2026-11-30 — owner: also the first two of "Not in this plan" — a top-level code list goes out trimmed and without blank cells; the read view and the saved note print a 多組 row's code list and dropdown readably
Shipped: 2026-11-30 — REA_UI@83707f6 (the amendment, over 5bad34c, which the owner pushed; 83707f6 not pushed)

## Goal
Owner, 2026-11-30: the rule dialog is wrong for four codes on `:8081`, with a colleague's front-end
spec (S = `docs/rea/rea-ui/sources/2026-11-30-main-setting-205-206-305-306-spec.md.md@60a996a147a3`)
and four shots (rule-codes cites each). The kernel's `demo` changed these codes' `MainFields` between
2026-10-29 and 2026-11-06; the ui's map at `REA_UI@7c7e480` still names the fields they replaced
(rule-codes › 205 / 206, › 305, › 306, cited at `REA_kernel@45d27c0`):

| code | served now | the map keys | so the dialog shows |
| --- | --- | --- | --- |
| 205, 206 | `HospScope`, `String` + two options, default, required | `specialistCodes: 'radio'` | a text box holding `NonRemotePrimaryCare` |
| 305 | `RestrictedItems`, `SameListItems`, both `ObjectArray` | `bodyPart` + two 類別 dropdowns, eight sub-groups | nothing |
| 306 | `AssociatedCodes`, `StringArray`, required | `diagnosisCategory` + three sub-groups | nothing |

When this ships the four dialogs render the served fields: 205 / 206 a radio, 305 two 多組 blocks whose
rows hold a code list, 306 a code list; and what the kernel's 305 translator refuses with a 500 — no
row in either block, a blank code, a period that is not a positive integer or exceeds 730 days once
converted — is stopped in the form (ruleset-api › Save: a translator `ArgumentException` is not a
field error). Every other code renders and saves as today.

S is the intent and carries the code; where it and the tree differ the tree governs. S's "修改前"
blocks were compared with `REA_UI@7c7e480` and match (`ruleSchemaUtils.js:131-143`, `:169-174`;
`GroupAddInput.vue:42`, `:151-154`; `ruleUIConfig.ts:179`, `:184`); S §3 matches the kernel files.
No branch on `origin` carries any of it — `feature-210000-field-adjust` (merged, `3268017`) touched
304 and 210000 only.

## Writes
`REA_UI` — a new branch off `develop@7c7e480`; the owner names it in `Writes:` at signing (suggested:
`fix-main-setting-205-306`). Nine files: `src/utils/rule/ruleUIConfig.ts`,
`src/utils/rule/ruleSchemaUtils.js`, `src/components/rules/GroupAddInput.vue`,
`src/views/rules/MainSetting.vue`, `mock/rulesData.js`, and the four test files of Step 6. Nothing in
`REA_kernel`.

## Style
Conform to what is there: a code's form is its `mainSettingUIMap` entry and nothing else; the map's
new keys are applied where its other keys are (`applyUIMapToBlock`); row cleaning and row validation
stay inside `GroupAddInput`, the 至少擇一 check inside `MainSetting.validate`, beside the group-add
check it already runs. No new module, no change to `collectMainPayloadFields` /
`buildMainPayloadBySchema`, `TextAddInput` untouched. `PREFIX_LEN` and the two old entries are
deleted, not kept beside the new ones. The two new `GroupAddInput` props default to off, so 307 and
309 — the other `groupAdd` users — keep today's rows and payload. Tests mirror source paths.
100-column lines.

## Steps
All line numbers `L<n>` are S's; "as written" means the code block there, verbatim.

1. **`src/utils/rule/ruleUIConfig.ts`** — S L97-L191 as written: three optional `UIMapEntry` keys
   (`subFieldTypes`, `inputProps`, `requireOneOf`); `PREFIX_LEN` (`:73-74`) removed — only the two
   old entries used it; 205 / 206 `inputs: { hospScope: 'radio' }`; the 305 entry (`:339-397`) and
   the 306 entry (`:398-432`) replaced whole.
2. **`src/utils/rule/ruleSchemaUtils.js`** (`applyUIMapToBlock`) — S L195-L249 as written: a
   sub-field's type override next to its width override, `inputProps[<id>]` spread onto the input,
   `requireOneOf` on the returned block.
3. **`src/components/rules/GroupAddInput.vue`** — S L253-L518 as written (a `textAdd` sub-field, row
   ids as `v-for` keys, `modelValue` without a default, `ignoreBlankGroups`, `periodLimit`, the
   echo-aware `watch`, the period validator), with one change: the two lines of the `watch` that run
   past 100 columns (`const isEcho = …`, `const output = (…)`) are wrapped, so `npm run lint` stays
   at 24 warnings — as written it reports 26.
4. **`src/views/rules/MainSetting.vue`** — S L522-L579 as written (two props passed to
   `<GroupAddInput>`, `checkRequireOneOf` in `validate`, the `el-alert`), **plus one change S does
   not have**: the top-level `textAdd` gets a form item, as every other branch has
   (`:73`, `:134`, `:181`, `:228`). Today it has none (`:270-303`), and Element Plus validates only
   registered form items, so a `Required` code list is never checked — which is 306's only field.
   `:291-297` becomes

   ```vue
   <el-form-item
     :prop="input.value"
     class="flex-1"
   >
     <TextAddInput
       v-model="localMainConfig[input.value]"
       :placeholder="input.placeholder || '請輸入代碼'"
       add-button-title="加入代碼"
       :grid-columns="input.gridColumns || 6"
       class="w-full"
     />
   </el-form-item>
   ```

   A form item without a rule checks nothing, and no other top-level code list is `Required` —
   304's three (`REA_kernel@45d27c0 …/Codes/V1.0/_304.cs:75-82`), 309's `SkipAreaValues`
   (`_309.cs:35`) — so those forms behave as today; form items carry no bottom margin here
   (`:1088-1090`).
5. **`mock/rulesData.js`** — S L581-L589, the fields written as the kernel's files have them
   (`_205.cs:15-27`, `_305.cs:14-90`, `_306.cs:14-25`): 205 / 206 `hospScope`; 305 the two
   `ObjectArray`s with their sub-fields, labels, placeholders and suffix texts; a new 306 entry
   after 305 (`associatedCodes`, 305's reference field, `SHARED_CONDITIONS`).
6. **Tests** — S L591-L598: the nine cases that pin the old shapes are rewritten
   (`ruleSchemaUtils.test.js`: 205/206 ×1, 305 ×3, 306 ×3; `ruleUIConfig.test.js` 其他模組不受影響;
   `GroupAddInput.test.js` 應有預設值) and S's new cases added in `GroupAddInput.test.js` and
   `MainSetting.test.js`. For Step 4's change, one more in `MainSetting.test.js`: a required
   top-level `textAdd` renders inside a form item whose `prop` is the field id.
7. `npx vitest run` (58 files, all green), `npm run lint` (0 errors, 24 warnings — unchanged),
   `npm run build`.
8. One commit: `fix(rule): 205/206/305/306 主設定改依 kernel RuleSchema 現行欄位`.

Landed as `5bad34c` (9 files, +764 −369): vitest 58 files / 1072 (was 1048), lint 0 errors /
24 warnings, build OK. Step 3's second long line became a `kept` constant and `kept.map(…)`.

## Amendment (owner, 2026-11-30) — on top of `5bad34c`, which the owner has pushed
9. **`src/utils/common.js`** — `trimStringList(list)`: each string trimmed, blank ones dropped.
   `GroupAddInput`'s `toOutputGroup` calls it in place of its own two lines.
10. **`src/utils/rule/ruleNodeUtils.js`** (`buildMainPayloadBySchema`) — a `textAdd` field's array
    goes through `trimStringList` when the `Main` is built. The cells on screen are untouched
    (`TextAddInput` needs its blank cell to type into); what changes is the request. This is every
    code's save path: 304's three lists and 309's `skipAreaValues` are cleaned too. 檢核範圍 lists go
    another way (`condition.params`) and are not touched.
11. **`src/utils/rule/inputTypeConfig.js`** — `renderSubFieldValue(tpl, value)`: a `groupAdd`
    sub-field's value through `renderByType` for its own type (a dropdown its option's label, a code
    list joined by 「、」); `renderByType.groupAdd` (the saved note) and `RuleShows.vue:659` (the read
    view) call it where they printed `String(val)`. Text and number sub-fields print as before, so
    307 and 309 read the same.
12. Tests beside each: `ruleNodeUtils.test.js`, `inputTypeConfig.test.js`, `RuleShows.test.js`;
    vitest, lint, build as Step 7. One commit.

Landed as `83707f6` (9 files, +119 −9; `tests/unit/utils/common.test.js` is new): vitest 59 files /
1079, lint 0 errors / 24 warnings, build OK. A 305 rule now reads
`00101B、00102B申報後7日內不得申報本項` in the read view and
`[已申報項目代碼: 00101B、00102B, 期間: 7, 期間單位: 日]` in the note; 306 `['00101B', '', ' 00102B ']`
goes out `['00101B', '00102B']`.

## Tried before signing
Steps 1-5 were applied to a copy of `REA_UI@7c7e480` under `.agents/scratch/` (disposable, not the
child) on 2026-11-30:
- `npx vitest run`: 1039 pass, 9 fail — exactly the nine of Step 6 (baseline 58 files / 1048, lint
  0 errors / 24 warnings).
- Mounted with real Element Plus and a parent that hands `mainConfig` back as the dialog does:
  205 opens as two radios with `NonRemotePrimaryCare` chosen; 305 opens as two blocks holding
  `{ restrictedItems: [], sameListItems: [] }` and `validate()` fails with the alert and no field
  error; a code typed into 同清單 alone passes and sends `restrictedItems: []` with the code
  trimmed, the typed row kept on screen; a loaded row with a blank code cell plus a blank row is
  written back cleaned at once; periods 730 日 pass, 731 日 / 25 月 / 3 年 / 1.5 / 0 fail; a row with
  codes but no period fails; changing 月 to 日 re-checks the period.
- 306 as S has it: `validate()` passes with no code at all (`associatedCodes: null`) and with
  `['']` — hence Step 4's form item; with it both fail, `['A', '']` passes.

## Not in this plan — seen, the owner's call
- **A 305 row prints the served labels too**: `已申報項目代碼 [..] 申報後 期間 [ ] 期間單位 [日]
  內不得申報本項` — `GroupAddInput.vue:53-58` prints a label where there is no `prefixText`; S §5
  (L604) writes the sentence without them. Left as is (owner, 2026-11-30: the other two first).
- The served `Period` `Max 730` is not read by `GroupAddInput` (`compareField` and `maxLength`
  only); `periodLimit` covers it, from the map.
- A 檢核範圍 code list is not cleaned by the amendment — it is saved through `condition.params`,
  not `Main`.
- A note stored before `83707f6` keeps its old text until the rule is saved again.

## Done when
The owner, on the branch with `VITE_USE_MOCK=true npm run dev`, then against the `demo` kernel:
- 205 and 206: 適用院所 is two radios, 除山地離島地區之外基層院所 chosen on a new rule; a saved rule's
  `Main.HospScope` is the chosen value.
- 305: two blocks; filling one and leaving the other's blank row saves, the untouched key going out
  `[]`; both blank shows the red alert on 儲存設定 and clears once a row is filled; 25 月 is refused at
  the field and accepted after switching to 日; the kernel answers 200, not 500.
- 306: 需同時併報項目 takes codes; none typed is refused in the form.
- Another `groupAdd` code (307 or 309) and another dropdown code (303) open and save as before.
- The amendment: a 306 rule saved with a cell left blank and a code typed with a trailing space
  goes out as clean codes (network tab); a saved 305 rule's card reads 日 / 月 / 年 and 「、」between
  codes; a 307 or 309 rule's card reads as before.

# rea — ui-210000-oth-modules: same-code groups joined by 且／或, a per-group 核減代碼, the new fields of 101 / 103 / 203 / 305, and the 主設定 row layout

Status: shipped
Writes: REA_UI (feature-210000-OTH_1-40-into-rule-modules)
Signed: gotop1711 — 2026-12-02
Shipped: 2026-12-02 — REA_UI@81e8b8d (feature-210000-OTH_1-40-into-rule-modules, over develop@b73cf2f; not pushed)

## Goal
Owner, 2026-12-02: a new requirement for `REA_UI`, with a colleague's front-end spec (S =
`docs/rea/rea-ui/sources/2026-12-02-210000-oth1-40-frontend-spec.md.md@d0d6127fc557`; `L<n>` below
are its lines). 二代 210000's OTH_1～OTH_40 checks move into 101, 103, 202, 203, 204 and 305, which
needs four things of the ui (S L9-L11, intent):

| what | at `REA_UI@e974cf2` | after this plan |
| --- | --- | --- |
| groups of one code joined by 且 | only `Or` is flattened (`ruleNodeUtils.js:592-600`), so `And(g1, g2)` loads as one nameless group and is saved back as a different rule | each group carries `joinWithPrev`; 且 binds tighter than 或 |
| one code at several places of the tree | the last place wins (`ruleNodeUtils.js:435-448`), the others are dropped at the next save | merged when every place is reached through `And` only; otherwise the whole `RuleSet` is read-only |
| a group's own 核減代碼 | none | an optional input per group, saved as the leaf's `errorCode` |
| new fields | 103 and 203 map `'*': 'checkbox'` (`ruleUIConfig.ts:149`, `:193`), so a served dropdown would draw as checkboxes | 101, 103, 203, 305 name each field; a new 檢核範圍 condition 院所代號開頭 |

and a fifth it adds (S §11): the 主設定 rows whose label sits left of the control get one frame, one
label width and one control width per code, a row without fields is not rendered, a 多組 row breaks
between sub-fields, not inside one.

**The back-end half is not in the tree.** No branch of `REA_kernel`'s `origin` holds any of it
(`git ls-remote` on 2026-12-02 equals the local refs; a grep of every branch for
`SupportsNestedGroups`, `SupportsGroupErrorCode`, `HospIdPrefix`, `PlanOrPlan1`, `DeductSelf`,
`AnyInHosp` finds nothing; rule-schema-api › The envelope, translator › Same-code leaves). The back-end
document the owner linked could not be opened from this session, so S §5–§9's "後端新增欄位" tables
are S's word only. The ui half is written to land first: every new control is keyed on what the
schema serves — two root flags and the field ids — and stays absent until it is served.

What a user sees on today's kernel (`demo@45d27c0`) once this ships: the layout of §11; a rule set
whose same-code groups are joined by `And` opens as its groups, the join shown and locked; a rule
set the screen cannot express opens read-only with the reason; 實際服務機構代號 takes typed codes.
Not yet: choosing 且, 核減代碼, the new fields, 院所代號開頭.

## Writes
`REA_UI` — a new branch off `develop@e974cf2`; the owner names it in `Writes:` at signing
(suggested: `feature-210000-oth-modules`). Eleven source files and eleven test files, all listed in
Steps. `mock/rulesData.js` is not touched (Open). Nothing in `REA_kernel`.

## Style
Conform to what is there. Tree logic stays in `src/utils/rule/ruleNodeUtils.js` as pure functions,
the read-only state in the `ruleEditor` store, a code's form in its `mainSettingUIMap` entry and
nothing else, the map's new key applied where its other keys are (`applyUIMapToBlock`). One helper
per idea, shared: `mergeNodes(nodes, op)` replaces the body of `mergeNodesWithOr`, `splitAndGroups`
serves both the encoder and the text, `flattenByOp` both levels of the decoder. `flattenOrLeaves`
is deleted, not kept. No new module, no new dependency, no feature flag beyond the two the schema
serves. Tests mirror source paths. Prettier and ESLint clean (ui-lint).

## Steps
"As S has it" means the behaviour S describes at those lines; S carries prose and tables, not code,
so the code is this plan's (Tried before signing). Line numbers are `REA_UI@e974cf2`.

1. **`src/utils/rule/ruleEditData.js`** (`:4-12`) — `createModuleGroup` gains `joinWithPrev: 'OR'`
   and `errorCode: ''` (S L197-L199, L363-L367).
2. **`src/utils/rule/ruleNodeUtils.js`** — S L201-L254, L315-L321, L369-L376:
   - `moduleToLeafNode` (`:237-253`): `errorCode` after `groupName` when non-blank once trimmed.
   - `buildRuleNodeFromEditorState` (`:276-286`): groups split at every `joinWithPrev !== 'AND'`
     (the first always starts one), each run folded left with `And`, the runs with `Or`. All-或
     input gives today's tree.
   - `decomposeRuleNodeToEditorState` (`:602-628`) on `splitGroupTerms`: `Or` flattened, then
     `And`; anything left with an `op` (an `Or` under an `And`, a `Not`) returns
     `{ moduleGroups: [], editable: false }`. Every other return gains `editable: true`; each group
     gets `joinWithPrev` and the leaf's `errorCode`.
   - `logicToArrangement` (`:472-480`): a subtree holding one code is one 模組方塊 whatever its `op`.
   - new exports `normalizeRuleSetLogic`, `formatGroupJoinExpr`, `adjustJoinOnRemove`,
     `hasMixedGroupOps`. `normalizeRuleSetLogic(logic)` → `{ logic, editable, reason,
     undisplayableCodes }`: a `Not` among the tree's `op` nodes (never a leaf's `condition`) →
     read-only, the tree returned as it came; then, code by code in order of first appearance, a
     code found at two or more places is merged into its first place when no place is reached
     through an `Or` (the emptied `And` parents collapse onto their other child), else recorded in
     `undisplayableCodes`; last, a code whose one subtree is not 或-of-且 makes it read-only.
     `reason` is the first found; the three texts are S L139, L147, L148.
3. **`src/stores/ruleEditor.js`** — S L256-L265, L319: state `logicEditable`,
   `logicReadOnlyReason`, `logicUndisplayableCodes`, reset by `clearAllRuleData` (`:72-78`);
   `loadFromRuleSet` (`:80-105`) stores and splits the normalized tree; `isRuleUndisplayable(code)`;
   `getUnsupportedMixedCodes()` — `[]` when the schema root says `supportsNestedGroups === true`,
   else the codes whose node mixes `And` and `Or`.
4. **`src/views/rules/RuleEditorDialog.vue`** — S L267-L287, L349-L361:
   - the fixed 「或 OR」 tag between groups (`:51-56`) becomes an `el-select` (且 AND ／ 或 OR) on
     `group.joinWithPrev`, `disabled` unless `supportsNestedGroups`;
   - with two or more groups the header line (`:23-31`) starts 「群組組合：…（「且」優先於「或」）」;
   - beside 群組名稱 (`:63-76`) a 核減代碼 form item — `el-input` 100px, `maxlength="5"`,
     placeholder 同模組, an info icon with the tooltip of S L361 — rendered only when
     `supportsGroupErrorCode`; its rule accepts blank or `/^[A-Za-z0-9]{1,5}$/` after trimming;
   - `removeModuleGroup` (`:415-426`) replaces the list with `adjustJoinOnRemove(…)`;
     `initializeFormData` gives a group without `joinWithPrev` `'OR'`;
   - `transformModulesForSave` (`:510-531`) sends `errorCode` only when `supportsGroupErrorCode`
     (S L360 "存檔也不送出").
5. **`src/utils/rule/exprGenerator.js`** (`:291`) — S L289-L299: when a later group is joined by 且
   and some group has content, the note starts with `群組組合: …`; all-或 output is byte-identical.
6. **`src/views/rules/RuleShows.vue`** — S L301-L311: the join word between groups, 群組組合 on top
   with two or more groups, an empty group kept as （未設定） when there are two or more; an
   undisplayable code shows only its sentence and its node is not decoded; a non-expressible
   subtree shows its sentence. And S L636: `leadText` leads a 多組 sub-field's text (`:725`).
7. **`src/views/Payment.vue`** — S L313-L345: `onEdit` (`:606-610`) warns with the reason and stays
   out of editing when `!logicEditable`; `openSave` (`:624-633`) warns and stops when
   `getUnsupportedMixedCodes()` is non-empty; `confirmCopy` (`:687-713`) fetches and checks the
   source first, and clears the page only after both pass — today it clears first
   (`:697`), so a failed fetch already costs the user the edit in progress.
   `fetchOrderCodeDetail` loses `fromCopy`.
8. **`src/utils/rule/ruleUIConfig.ts`** — the entries exactly as S L388-L402 (`hospIdPrefix`),
   L418-L426 (101), L436-L446 (103), L461-L473 (203), L485-L492 (305), L639-L659 (titles of 101,
   102, 204 removed; 105 `note`; 202, 205, 206, 301 rows; 305 `subFieldWidths` / `subFieldProps`;
   `realHospId`, `tranInHospId`), and the `subFieldProps` key on `UIMapEntry` (L630).
9. **`src/utils/rule/ruleSchemaUtils.js`** (`:146-166`) — S L630-L632: a sub-field's
   `subFieldProps` are spread onto it after its type and width.
10. **`src/components/rules/GroupAddInput.vue`** (`:48-141`) — S L618-L626: each sub-field in a
    `.field-unit`, a `.field-break` before one with `breakBefore`, `leadText` before the label.
11. **`src/views/rules/MainSetting.vue`** — S L565-L616: a row is rendered only when it has inputs
    (`v-if`, was `v-show` on dynamic rows only, `:47`); its title moves before the row; an
    `inlineLabel` row gets the outer frame and its inner strip `m-1`; a radio takes `inlineLabel`
    (`:127-169`); computed `inlineFieldInputs`, `inlineLabelStyle` (longest label, 中 1 / 英數 0.55,
    + 0.5 em, cap 10) and `inlineInputWidth` (widest configured, cap and default 360); a top-level
    `textAdd` is always full width (`:286-290`). Mostly re-indentation: +425 −352 lines, +107 −34
    with whitespace ignored (`GroupAddInput.vue` likewise: +115 −87, +28 −0).
12. **Tests** — S L494-L551, L661-L683. Rewritten, because they pin what changes: the five
    `MainSetting.test.js` cases S names, `ruleSchemaUtils.test.js` 305, `ruleUIConfig.test.js` 101
    and 其他模組不受影響, `RuleShows.test.js` 應過濾掉無內容的群組. New: the cases of S's tables in
    `ruleNodeUtils`, `ruleEditData`, `exprGenerator`, `ruleUIConfig`, `ruleSchemaUtils`,
    `stores/ruleEditor`, `RuleEditorDialog`, `RuleShows`, `MainSetting`, `GroupAddInput` tests.
13. `npx vitest run`, `npm run lint`, `npm run format:check`, `npm run build`.
14. One commit: `feat(rule): 同模組群組可選且／或、群組核減代碼、101/103/203/305 新欄位與主設定同列排版`.

Landed as `81e8b8d` (22 files, +1878 −588) on the owner's branch, cut from `develop@b73cf2f` — one
commit past this plan's base, touching `eslint.config.js` and `CrossBatchQuery.vue` only, so the
trial diff applied unchanged: vitest 60 files / 1149, `npm run lint` 0 errors / 0 warnings,
`npm run format:check` clean, `npm run build` OK, all run in the child. The mock is untouched and it
is one commit, as signed. Not pushed; not seen in a browser.

## Where the change is not as S has it
- **`inputTypeConfig.js` is not touched** (S L69, L637). Its only `prefixText` is in
  `renderInputValue` (`:80-82`), which no caller hands a sub-field; the note's 多組 text is
  `label: value` (`:38-54`). The line would be dead code.
- **An inline label drops `text-nowrap`.** S L597 returns `whiteSpace: 'normal'` so a label over
  the cap wraps, but the class is Bootstrap's `.text-nowrap{white-space:nowrap!important}`
  (`src/main.js:15`), which an inline style cannot override.
- **`min-w-0` (S L616) and `whitespace-nowrap` (S L624) are defined nowhere** — the utilities are
  Bootstrap's plus the handful in `src/App.vue` — so the code list gets a scoped
  `.text-add-row { min-width: 0 }` and `leadText` uses `text-nowrap`.
- **An inline radio group is not a grid.** S L588's `flex` rules do nothing on the group's
  `grid gap-2 w-full` (`MainSetting.vue:149`); those classes and the column style now apply only
  when the row is not inline. My reading of S, not its words.
- **Tests.** `RuleShows.test.js` keeps the real `ruleNodeUtils` and mocks one function, so the 群組
  組合 text is asserted (S L544 suggests `vi.fn(() => '')`); `RuleShows.raw.test.js` needs
  `isRuleUndisplayable` on its store mock — S does not list it, and it fails without.
- `fetchOrderCodeDetail`'s three other callers still pass an options object nothing reads
  (`Payment.vue:572-575`, `:596-599`, `:646-649`); as today, not this plan's.

## Tried before signing
The whole change was written on a copy of `REA_UI@e974cf2` under `.agents/scratch/ui-210000-oth/`
(disposable, not the child; its diff is `.agents/scratch/ui-210000-oth.patch`, 22 files,
+1878 −588) on 2026-12-02:
- baseline `npx vitest run`: 60 files / 1089.
- after the source changes and before any test was edited, exactly the tests S says must change
  failed — `RuleShows.test.js` ×3 (the mock), `MainSetting.test.js` ×5, `ruleSchemaUtils.test.js`
  ×1, `ruleUIConfig.test.js` ×2 — plus `RuleShows.raw.test.js` ×1.
- with the tests of Step 12: 60 files / 1149, `npm run lint` 0 errors / 0 warnings,
  `prettier --check src tests mock` clean, `npm run build` OK.
- S's own examples pass as tests: the four trees of L120-L123 both ways, the nine-group tree of
  L133, the four rows of L156-L159, the three removals of L179-L181, the three texts of L191-L193.

Not seen in a browser: no pixel of §11, the join select or the 核減代碼 input was looked at.

## Open — the owner's call
- **The mock.** `mock/rulesData.js` serves neither root flag nor any new field, and S does not ask
  for them, so `VITE_USE_MOCK=true` shows the layout and the read-only handling but not 且, 核減代碼
  or a new field. They could be added from S's tables (ids, labels, options; no defaults or
  `Required` there) — or from the kernel's files once a branch has them, as the mock's other
  entries were. Say which.
- **One commit or two** (§3–§10, then §11): the trial is one diff.
- 群組名稱 is still not checked for uniqueness in the dialog (rule-editor › The leaf envelope); with
  且-joined groups the kernel's 400 「重複的 GroupName」 is as likely as before.

## Done when
The owner, on the branch:
- `VITE_USE_MOCK=true npm run dev`: 101, 102, 204 — the first row has no title of its own; 202, 205,
  206, 301 — the radio's label is left of its options, framed like a 參考欄位 row; within one code
  the inline labels end at the same column and the dropdowns are equally wide; 203 shows no empty
  frame for the fields the mock lacks; a 305 不得同時申報項目 row reads 已申報項目代碼 on one line and
  申報後 期間 … 內不得申報本項 on the next; 304's code lists stay inside the dialog.
- a rule set whose 204 (or 101) groups are joined by `And` — 05312C or 30301B on the `demo` store:
  the dialog lists every group with its name, the join shown and disabled; 儲存 without a change
  sends the same `Logic`.
- a rule set with one code at two places under an `Or`, or with a `Not` in `Logic` (posted by
  hand): 編輯 warns and stays; 複製… from it warns and leaves the page being edited untouched.
- against a kernel that serves the two flags and the new fields: 且 can be chosen and 群組組合
  follows; `(群組1 且 群組2) 或 群組3` saves and reloads the same; 核減代碼 `C59` round-trips, `C-59`
  is refused in the form; 101's three dropdowns, 103's 院所比對方式, 203's four fields with 資料來源
  only under 申報醫事人員, 305's 核減方式, and 院所代號開頭 on 103 / 202 / 203 / 204 appear and save.

# 2026-10-22 | claude | rea | scope-tree

## Task
Plan ui-scope-same-op-chain end to end: the owner's six screenshots (three 檢核範圍 conditions joined
by 或 on one level, saved on 09117C / 301, reopened as `(A 或 B) 或 C`), cause, plan, signing,
shipping, the owner's `Verified:`, `plan done`. The plan's own log of 2026-10-21 went with the plan.

## Done
- Cause: `conditionToArrangementNode` (`REA_UI@8bd3b9f ruleNodeUtils.js:440-472`) grouped every
  branch and never flattened a child with its parent's `op`; the encoder is left-associative, so
  `A 或 B 或 C` is `Or(Or(A,B),C)`; the kernel returns the tree as sent; the `OtherNote` carried the
  parentheses at POST already (`RuleEditorDialog.vue:659` decodes the tree for it).
- Shipped `REA_UI@9540926` (develop, unpushed): `conditionToArrangementItems` mirrors
  `logicToArrangement` (`3ca6a6e`); nine tests over three files; 55 files / 1183 tests, lint clean.
- Verified by the owner 2026-10-22; plan done. rule-editor › The scope tree holds every fact;
  rea-ui › Branches (`origin/develop` = `8bd3b9f`, the owner pushed).

## Decisions & pitfalls
- Fix the decoder, not the encoder: the kernel's `Condition` has no grouping marker.
- Accepted at signing: typed `(A 或 B) 或 C` reopens flat; mixed `A 或 B 且 C` keeps reopening as
  `(A 或 B) 且 C` (the saved meaning, no precedence).
- `ScopeSetting.test.js` stubs the recursive child, so a DOM class check sees no group; assert on
  `findAllComponents({ name: 'ScopeSetting' })` level-1 props instead.
- The index sat at 100 wrapped lines with the plan's line; a hook has to be ASCII-short.
- zsh expands `--include=*.js` as a glob; quote it.

## TODO
- Owner: push `develop` (`9540926`) and `rea`.
- Index line for ui-202-employment-type still says "draft" (shipped; another task's line).

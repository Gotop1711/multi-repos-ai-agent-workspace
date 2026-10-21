# 2026-10-21 | claude | rea | ui-scope-same-op-chain

## Task
Owner's six screenshots: three 檢核範圍 conditions (部分負擔代碼 001 / 002 / 003) joined by 或 on one
level, saved on 09117C / 301, reopened as `(A 或 B) 或 C`. Find the cause.

## Done
- Cause: `conditionToArrangementNode` (`REA_UI@8bd3b9f src/utils/rule/ruleNodeUtils.js:440-472`)
  groups every branch and never flattens a child with its parent's `op`; the encoder is
  left-associative, so `A 或 B 或 C` is `Or(Or(A,B),C)`. The kernel stores and returns the tree as
  sent. The `OtherNote` carries the parentheses at POST already (`RuleEditorDialog.vue:659` decodes
  the tree for it). `logicToArrangement` (`3ca6a6e`) and `RuleShows.vue` flatten; the scope decoder
  never did.
- Reproduced in scratch with the ui's own two functions (imports stubbed, no repo write): decode
  gives `(001 OR 002) OR 003`; re-encoding equals the saved tree.
- rule-editor › The scope tree (new section); plan ui-scope-same-op-chain (draft). No child write.

## Decisions & pitfalls
- Fix the decoder, not the encoder: the kernel's `Condition` has no grouping marker; mirror
  `logicToArrangement`'s item-list shape.
- Flattening drops redundant typed parentheses `(A 或 B) 或 C` — the rule-level arrangement already
  does. Mixed `A 或 B 且 C` keeps reopening as `(A 或 B) 且 C`: the saved meaning, no precedence.
- The index sits at 100 wrapped lines with the new plan's line; its hook had to be ASCII-short.
- zsh expands `--include=*.js` as a glob; quote it.

## TODO
- Owner: sign the plan (`Writes: REA_UI (develop)`), or rule on the two trade-offs; then ship.
- Index line for ui-202-employment-type still says "draft" (shipped; another task's line).

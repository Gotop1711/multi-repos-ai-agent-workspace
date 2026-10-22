# rea — ui-scope-same-op-chain: a saved 檢核範圍 chain of one operator reopens on one level

Writes: REA_UI (develop)
Status: verified
Signed: gotop1711 - 2026-10-21
Shipped: 2026-10-21 — REA_UI@9540926 (develop, unpushed)
Verified: gotop1711 — 2026-10-22

## Goal
A 檢核範圍 typed as three conditions joined by 或 on one level is saved as `Or(Or(A,B),C)` — the
encoder is left-associative and the kernel's `Condition` carries no grouping marker (rule-editor ›
The scope tree) — and reopens as `(A 或 B) 或 C`: `conditionToArrangementNode`
(`REA_UI@8bd3b9f src/utils/rule/ruleNodeUtils.js:440-472`) wraps every branch in a group and never
flattens a child whose `op` is its parent's; the `OtherNote` built from that decode
(`src/views/rules/RuleEditorDialog.vue:659`) carries the parentheses in the save request already.
The owner's 2026-10-21 sequence on 09117C / 301 shows it. The sibling decoder `logicToArrangement`
(`ruleNodeUtils.js:433-437`, `3ca6a6e`) and the read view's `flattenConditionByOp`
(`src/views/rules/RuleShows.vue:437-443`) already flatten. When this ships the scope decoder does the
same: a chain of one operator reopens on one level and the note reads without parentheses; mixed
operators keep their group, as they must.

## Writes
`REA_UI (develop)`. Nothing in `REA_kernel`: the tree is right as stored.

## Steps
1. `src/utils/rule/ruleNodeUtils.js` — `conditionToArrangementNode(condition, parentOp = null)`
   returns an item list, the shape of `logicToArrangement` (`:400-438`): a leaf `[condition]`; a
   branch `[...left, operator, ...right]` when `op === parentOp` or at the root, else
   `[{ type: 'group', conditions: [...left, operator, ...right] }]`; a `Not` below the root is
   unwrapped as today. `conditionToScopeArrangement` returns the root list; its root `Not` strip stays.
2. Tests, `tests/unit/utils/rule/ruleNodeUtils.test.js`: `Or(Or(A,B),C)` and `Or(A,Or(B,C))` →
   `[A, OR, B, OR, C]`; `And(Or(A,B),C)` → `[group(A OR B), AND, C]`; `Or(And(A,B),And(C,D))` → two
   groups; `buildConditionFromArrangement(conditionToScopeArrangement(t))` equals `t` for each.
   `tests/unit/views/rules/ScopeSetting.test.js`: a three-condition `Or` chain mounts as three
   top-level conditions and two operators. The `OtherNote` of that chain carries no parentheses
   (`RuleEditorDialog.test.js`, or `exprGenerator.test.js` on the decoded list).
3. `npx vitest run` and `npm run lint` clean; one commit, `fix(rules): …`.

## Done when
The owner's 2026-10-21 sequence — three 部分負擔代碼 joined by 或 on one level, 儲存設定, 儲存…, reopen —
shows the three on one level, and the row's `OtherNote` reads `部分負擔代碼 或 部分負擔代碼 或 部分負擔代碼`.
A scope typed `A 或 B 且 C` still reopens as `(A 或 B) 且 C`; one typed `(A 或 B) 或 C` reopens flat
(accepted: the wire cannot carry the parentheses). Every test passes.

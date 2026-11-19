# 2026-11-19 | claude | rea | ui-addon-refurbish

## Task
Owner: rebuild `REA_UI`'s 加成 page to the attached design document and HTML prototype; delete the
old implementation where it differs. Mid-session: on `demo` → then a new branch
`feature-addOn-refurbish` off `demo`; "speed up, stay simple".

## Done
- New domain `src/utils/addOn/` (dictionary, ruleSet, tiers, scopeText, evaluate, validate), API
  module `api/modules/addOn`, `stores/addOn`, `composables/useAddOnEditor`, 12 view files, mock
  data + handlers; old `localStorage` board, its utils, repositories and tests removed.
- 955 tests pass (4 new files), lint 0 errors, build OK, mock probed via `vite :5199`.
- Plan ui-addon-refurbish (draft, Writes: set), module add-on rewritten, index and rea-ui touched.

## Decisions & pitfalls
- The harness refused `git commit` in the child: the work is the uncommitted working tree on
  `feature-addOn-refurbish`; the owner commits, then signs.
- `vite.config.js` imports the mock, which imports `src/utils/addOn/evaluate.js`: Node resolves
  neither `@/` nor extension-less relative paths there — the domain files use `./x.js` imports.
- A composable returned as a plain object leaves its refs wrapped when injected (`editor.draft`
  was the ref, not the value); returning `reactive({...})` fixed every template at once.
- `createGroup({ id: undefined, ...})` overwrote the generated id — spread `id` only when given.
- `git checkout HEAD -- <file>` after writing a new file of the same name restored the old one;
  the new `AddOnBoard.vue` had to be rewritten.
- Keyword search uses `buildSearchFilter` (code, zh, en, note), a superset of the spec's code + zh.

## TODO
- Owner: commit `feature-addOn-refurbish`, try the page on the mock, `Signed:`; rule on plans
  add-on-api / add-on-api-contract (they describe the retired document).
- [workspace] none.

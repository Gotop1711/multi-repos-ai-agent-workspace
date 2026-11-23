# 2026-11-23 | claude | rea | upload-drawer-plan-review

## Task
Owner: REA_UI has moved — does plan ui-upload-drawer-payment-only (draft, against `bd068c8`) need
adjusting? Then amend it on the owner's answers; signed the same day, ship it on
`feature-upload-drawer-payment-only`.

## Done
- `develop@e7e7cb7` merges the routing branch as `69d952b`, same tree as the `9e92dba` its plan names:
  precondition met, drawer block still in the layout, lines shifted; `DefaultLayout.test.js:54`
  asserts the button exists; `Payment.vue`, the panel and its test unchanged.
- Owner's answers: button at the top of the 支付標準 body before 查詢條件; branch
  `feature-upload-drawer-payment-only` = `develop@e7e7cb7`; a drawer left open stays open on return
  (KeepAlive). Plan rewritten against `e7e7cb7` (Writes = branch, Style section, dev-check step).
- Shipped as one commit `REA_UI@147c44d` (local, over `e7e7cb7`): block moved as is into
  `Payment.vue:81-99` (page-local `isUploadDrawerVisible`), aside `DefaultLayout.vue:42` empty, layout
  test `:54` flipped, new `tests/unit/views/payment/Payment.test.js`. vitest 54 / 999, lint 0 errors,
  build OK. No browser check. Plan `Shipped:`; rea-ui › Layout (also now cites the routing commit on
  `develop`), hospital-data-upload step 4, index re-cite.

## Decisions & pitfalls
- A `vi.mock` factory cannot reach a top-level helper — vitest hoists the mock above it; `vi.hoisted`.
- `Payment.vue` mounts whole with `ElementPlus` + `createTestingPinia` once its dialogs, `OrderCodes`,
  `RuleEditSection`, the panel and the API modules are mocked. Assert the drawer by the `ElDrawer`
  component's `modelValue` prop — `destroy-on-close` acts on after-leave, never fired by the stubbed
  `<Transition>`.
- A `Shipped:` sha can land on `develop` under another sha after a rebase-merge; compare trees before
  calling a line stale. Not this task's: routing plan `Shipped:` and index L57 still say "local".

## TODO
- Owner: `npm run dev` — upload on 支付標準 only, a CSV posts jobs the 檢核結果 page lists, the drawer
  stays open across a tab switch; merge the branch into `develop`; `Verified:` here and on
  ui-layout-routing (merged `e7e7cb7`); rea-ui › Layout then re-cites `develop`.

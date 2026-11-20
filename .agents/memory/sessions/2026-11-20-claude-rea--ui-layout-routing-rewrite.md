# 2026-11-20 | claude | rea | ui-layout-routing-rewrite

## Task
Owner: plan ui-layout-routing (2026-11-02, against `04016d3`) is stale — re-read `REA_UI`, update it;
then, signed the same day, ship it on `feature-layout-routing-refactor`.

## Done
- Plan rewritten against `develop@bd068c8`: five child routes (檢核結果 added), route `name` = pane
  name (no `meta`), `:before-leave` → `router.push`, guard = `editor.confirmDiscard()`, one
  `EmptyTab.vue`, Style section, tests re-homed. Owner's rulings in session: first page only at
  start + KeepAlive for every page shown; one confirm wording (the composable's).
- Related docs: plan federation-remote re-based on this one; plan ui-upload-drawer-payment-only
  opened (drawer → 支付標準 only, after this; button placement open). Other docs stated today's facts.
- Shipped as one commit `REA_UI@9e92dba` (local, over `bd068c8`): router, layout, AddOn guard,
  `EmptyTab.vue`, `subSystemRouter.js` reuse, tests + `tests/unit/router/index.test.js`. vitest 53 /
  998 pass, lint 0 errors (5 pre-existing max-len warnings, `MainSetting.vue`), build OK. No browser
  check. Plan `Shipped:`; rea-ui › Layout, add-on, validation-result, nhia-frontend-standard, index.

## Decisions & pitfalls
- Element Plus 2.11.2 commits its current tab only after `beforeLeave` resolves non-false
  (`tabs.mjs:67-81`), so the layout needs no second guard — but its `modelValue` watch (`:118`) runs
  `beforeLeave` too: after back / typed URL the hook is called for the route already current, and a
  plain push fails as a duplicate. `navigateTo` returns `true` first when `name === route.name`.
- vue-router 4.5.1 `onBeforeRouteLeave` is keep-alive aware (`vue-router.mjs:2024-2025`) and only
  warns without a route record — the add-on test mounts under a memory router.
- `class` on `<component :is>` under `KeepAlive` falls through to multi-root pages; `px-1` wraps instead.
- `git log -- DefaultLayout.vue` hides `b2eb084` (the `overflow: clip` line); `--full-history` shows it.

## TODO
- Owner: `npm run dev`, click the five tabs, back button, typed `/add-on` with unsaved 加成 changes;
  merge `feature-layout-routing-refactor` into `develop`; `Verified:`.
- Then plan ui-upload-drawer-payment-only.

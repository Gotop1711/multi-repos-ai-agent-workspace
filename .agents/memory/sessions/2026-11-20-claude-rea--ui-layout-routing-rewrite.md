# 2026-11-20 | claude | rea | ui-layout-routing-rewrite

## Task
Owner: plan ui-layout-routing was written 2026-11-02 against `04016d3`; the 檢核結果 tab and the
rebuilt 加成 page have landed since — re-read `REA_UI` and bring the plan up to date.

## Done
- Re-read `develop@bd068c8`: layout, router, `AddOn.vue`, `stores/addOn.js`, `useAddOnEditor.js`,
  `ValidationResult.vue`, `Payment.vue` state, the three tests, nginx, eslint, auto-imports.
- Plan rewritten in place (still draft, unsigned): five child routes (檢核結果 added), route `name` =
  pane name so no `meta`; the layout's drawer stays; `:before-leave` drives `router.push` and returns
  `!failure`; the guard is `onBeforeRouteLeave(() => editor.confirmDiscard())` — the composable already
  has the confirm the layout duplicated; `KeepAlive` recommended with the evidence of what each page
  keeps locally; two placeholder views became one `EmptyTab.vue`; a Style section; tests re-homed.

## Decisions & pitfalls
- Element Plus 2.11.2 commits its current tab only after `beforeLeave` resolves non-false
  (`tabs.mjs:67-81`), so the route guard needs no mirror in the layout; `@tab-change` would desync.
- vue-router 4.5.1's `onBeforeRouteLeave` is keep-alive aware (`vue-router.mjs:2024-2025`) and only
  warns without a route record — the add-on test must mount under a memory router.
- `git log -- DefaultLayout.vue` hides `b2eb084` (the `overflow: clip` line); `--full-history` shows it.
- Ruled in session (owner): mount only the first page at start, KeepAlive every page once shown —
  written into step 4; one confirm wording, the composable's, shared by both situations — step 3.

## TODO
- Owner: review and sign the plan; then the child work on `develop`.

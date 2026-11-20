# rea — ui-layout-routing: the tab frame becomes a layout, the tabs become routes

Status: shipped
Writes: REA_UI (feature-layout-routing-refactor)
Signed: gotop1711 — 2026-11-20
Shipped: 2026-11-20 — REA_UI@9e92dba (feature-layout-routing-refactor, local, over develop@bd068c8)

## Goal
`src/layouts/DefaultLayout.vue` is not a layout. It has no `<router-view>` or `<slot>`; it is the
route component of `/`; and it imports `Payment.vue`, `AddOn.vue` and `ValidationResult.vue` into
three of its five `el-tab-pane`s (`REA_UI@bd068c8 src/layouts/DefaultLayout.vue:17,38-41,48,79-81`,
`src/router/index.js:4-8`; the fifth pane, 檢核結果, since `ae5a379`). The second route,
`/payment`, renders `Payment.vue` bare, outside the frame (`src/router/index.js:9-13`), and nothing
in `src/` navigates to it (`grep -rn "router.push\|useRouter" src` finds only the scaffold comment
`App.vue:47`). Router and route table are the 2026-06-18 scaffold (`f7a2f0f`). The convention the
folder name promises — Nuxt's `layouts/`, and the regulation's own shell router
(nhia-frontend-standard › Architecture, `R.p54`) — is that a layout wraps pages and is never itself
a page: it draws the frame around a `<slot>` / `<router-view>`, and each page is a route beneath it.
Make REA follow it without a new package: the tab strip, both asides and the 申報資料上傳 drawer stay
in the layout, each tab is a child route, `/payment` is the default child, and the 加成 dirty guard
becomes a route guard. Stand-alone behaviour is unchanged; plan federation-remote then exposes the
same child routes.

Rewritten 2026-11-20 against `develop@bd068c8` (first written 2026-11-02 against `04016d3`). What
changed since: the 檢核結果 tab (`ae5a379`, plan ui-validation-result-deduction), the layout's own
right-aside drawer (`442ef39`), the 加成 page rebuilt on a Pinia store (`8242685`, plan
ui-addon-refurbish), and `overflow: clip` on the tab content for the add-on summary (`b2eb084`,
`DefaultLayout.vue:130-133`). None of them touched the router; the defect is the same.

## Writes
`REA_UI (feature-layout-routing-refactor)`: `src/layouts/DefaultLayout.vue`, `src/router/index.js`,
`src/router/subSystemRouter.js`, `src/views/AddOn.vue`, one new empty view for the two empty tabs,
`tests/unit/layouts/DefaultLayout.test.js`, `tests/unit/views/addOn/AddOn.test.js`, one new router
test. Not touched: `Payment.vue`, `ValidationResult.vue`, their sub-folders, `stores/addOn.js`,
`composables/useAddOnEditor.js`, nothing in the shell, nothing under `nginx/` (`try_files $uri $uri/ /index.html`, `nginx/default.conf.template:31`,
already serves any path).

## Style
Conform to what is there (owner, 2026-11-04): `vue`, `vue-router` and `pinia` are auto-imported
(`vite.config.js:36-37`; `onBeforeRouteLeave`, `useRoute`, `useRouter` in `src/auto-imports.d.ts:39,76,77`),
so no import lines for them, as `AddOn.vue` already writes `ref` / `computed` / `watch` bare. Lazy
`() => import()` per route as `index.js:7,12` does. Views stay where they are; a view's own
sub-components stay in `src/views/<view>/`. `vue/multi-word-component-names` is off
(`eslint.config.js:202`), so a one-word view file is fine. No new store, no new composable, no
`meta` on the routes: the route `name` is the tab name. Tests mirror the source path.

## Steps
1. Routes (`src/router/index.js`): one parent `{ path: '/', component: DefaultLayout, redirect:
   '/payment', children: [...] }` — the shape of the shell's router (`R.p54`) — with five children,
   `name` = today's pane names so the layout needs no mapping (`DefaultLayout.vue:14,21,28,35,45`):

   | path                 | name               | component                              |
   |----------------------|--------------------|----------------------------------------|
   | `payment`            | `pay`              | `@/views/Payment.vue`                  |
   | `materials`          | `mats`             | `@/views/EmptyTab.vue`                 |
   | `drugs`              | `drug`             | `@/views/EmptyTab.vue`                 |
   | `add-on`             | `addOn`            | `@/views/AddOn.vue`                    |
   | `validation-result`  | `validationResult` | `@/views/ValidationResult.vue`         |

   `EmptyTab.vue` is the one `<div class="p-4 text-center text-gray-400" />` the two empty panes
   render today (`DefaultLayout.vue:24,31`), once, not twice. Export `routes` as well as the router
   so step 5 and the tests import the table. The bare `/payment` route and the name `Home` go.
2. Layout (`DefaultLayout.vue`): keep `el-container`, both asides, the 申報資料上傳 button and
   `<el-drawer>` around `HospitalDataUploadPanel` (`:52-70`, layout chrome, not a page), the styles
   (`:114-133`, the 52 px top padding is the room the pages' fixed top bars take,
   `Payment.vue:769-770`, `AddOn.vue:181`) and `el-tabs`; remove the three view imports (`:79-81`),
   `addOnRef`, `addOnDirty` and `confirmLeaveAddOn` (`:85-110`). The five panes are empty; one
   `<router-view>` sits below the tab strip, inside `el-tabs` so `overflow: clip` (`:131-133`) still
   applies. `activeTab` is `computed(() => route.name)`. Tab clicks drive the router through the hook
   that already exists: `:before-leave="name => router.push({ name }).then(failure => !failure)"`.
   Element Plus 2.11.2 sets its own current tab only after `beforeLeave` resolves non-false
   (`node_modules/element-plus/es/components/tabs/src/tabs.mjs:67-81`; `:118` re-syncs from
   `modelValue`), and `router.push` resolves `undefined` on success and a `NavigationFailure` when a
   guard returns `false` — so a cancelled route guard leaves the tab strip where it was, with no
   second guard in the layout. `@tab-change` is not used: it fires after the switch. Found while
   shipping: the `modelValue` watch (`tabs.mjs:118`) runs `beforeLeave` too, so after browser back or a
   typed URL the hook is called for the route already current; it returns `true` when `name ===
   route.name` before pushing, else the push would fail as a duplicate and the strip stay behind.
3. Guard: `AddOn.vue` registers `onBeforeRouteLeave(() => editor.confirmDiscard())`. `confirmDiscard`
   (`src/composables/useAddOnEditor.js:49-60`) already is the dirty check, the `ElMessageBox.confirm`
   and the `discard()` on confirm, returning `false` on cancel — the same thing `confirmLeaveAddOn` does
   (`DefaultLayout.vue:88-110`) and what `AddOnQueryPanel.vue:129` calls before switching 醫令. One
   confirm, one wording — ruling (owner, 2026-11-20): the layout's variant (「…並離開？」, 放棄並離開 /
   留在加成設定) is dropped for the composable's (「是否放棄變更？」, 放棄變更 / 留在原設定), shared
   by both situations; `confirmDiscard` takes no message argument. The route guard also covers
   browser back and a typed URL, which the tab hook never did; the `beforeunload` listener
   (`AddOn.vue:167-173`) stays for reload and close. `dirty-change` (`:104,122`) and `defineExpose`
   (`:176`) are then unused: remove both.
4. State across tabs: every pane is mounted at start and stays mounted (`el-tab-pane` `lazy` defaults
   to false, `tab-pane.mjs:13`), so today a tab switch keeps a Payment edit, the 檢核結果 scope,
   page and open drawer, and the 加成 draft. As routes the pages unmount. 加成's rule set and `dirty`
   survive in Pinia (`src/stores/addOn.js:9-20`), but the sub-item draft is the component's own
   (`AddOn.vue:108-109`, `useAddOnEditor.js:11`); Payment's page state is local
   (`Payment.vue:465-487`); 檢核結果's scope, mode, paging, selected row and drawer are local
   (`ValidationResult.vue:609-637`), and its `onMounted` reloads jobs and schema names (`:770-773`,
   `Payment.vue:763-765` likewise). Wrap the layout's `<router-view>` in `<KeepAlive>`
   (`v-slot="{ Component }"` + `<component :is="Component" />`): behaviour stays as it is, and each
   page's `onMounted` runs once, on first visit, instead of all three at start. vue-router's
   `onBeforeRouteLeave` is keep-alive aware — the guard is removed on `onDeactivated` and re-added on
   `onActivated` (`node_modules/vue-router/dist/vue-router.mjs:2024-2025`). Ruling (owner,
   2026-11-20): exactly this — at start only the first page mounts; a page once shown stays alive
   behind the other tabs. No `include` list on the `KeepAlive`: all five children qualify.
5. `src/router/subSystemRouter.js` (`:1-20`, the regulation's `R.p52` shape, Payment only, imported
   nowhere): its `children` become the `routes[0].children` imported from `index.js`, so the file
   stops carrying a second copy; plan federation-remote decides the rest of it.
6. Tests: the three dirty-guard cases of `tests/unit/layouts/DefaultLayout.test.js:47-80` move to
   `tests/unit/views/addOn/AddOn.test.js`, mounted under a memory-history router whose `/add-on`
   renders `AddOn` (so `onBeforeRouteLeave` has a record — without one vue-router only warns,
   `vue-router.mjs:2047`) and asserting, after `store.select(row)` and an edit, that `router.push`
   to `/payment` asks once and either discards and lands or stays on `/add-on`; the existing
   `expect(wrapper.emitted('dirty-change')).toBeUndefined()` (`AddOn.test.js:61`) goes with the
   emit. A new `tests/unit/router/index.test.js` asserts `/` redirects to `/payment` inside the
   layout, that each child's `name` is a pane name, and that `/materials` and `/drugs` render
   `EmptyTab`. `DefaultLayout.test.js` keeps one case: the tab strip follows the route and a
   rejected `before-leave` leaves it in place. `npx vitest run`, `npm run lint`, `npm run build`.

## Done when
`DefaultLayout.vue` imports no view; every view is reached only through a child route of `/`;
`/`, `/payment`, `/add-on` and `/validation-result` all render inside the frame; leaving 加成 with
unsaved changes asks the same question by route guard, from a tab click, browser back or a typed
URL; the 申報資料上傳 drawer still opens from the right aside on every tab (plan
ui-upload-drawer-payment-only then moves it to 支付標準); suite, lint and build
pass; rea-ui › Layout, add-on › The page (the `dirty-change` / `discardBoardChanges` contract line)
and validation-result › What the screen is (the pane line) cite the shipped commit.

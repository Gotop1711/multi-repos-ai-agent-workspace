# rea — ui-upload-drawer-payment-only: the 申報資料上傳 drawer belongs to the 支付標準 page

Status: shipped
Writes: REA_UI (feature-upload-drawer-payment-only)
Signed: gotop1711 — 2026-11-23
Shipped: 2026-11-23 — REA_UI@147c44d (feature-upload-drawer-payment-only, local, over develop@e7e7cb7)

## Goal
The 申報資料上傳 drawer opens from every tab today: the `Upload` button and the `<el-drawer>` around
`HospitalDataUploadPanel` sit in the layout's right aside with a layout-local `isRightDrawerVisible`
(`REA_UI@e7e7cb7 src/layouts/DefaultLayout.vue:42-60,73`, since `442ef39`; the block survived the
routing refactor `69d952b` unchanged). The owner's word (2026-11-20, in session): it should show on
the 支付標準 page only. That also squares the drawer with the standing ruling that a drawer belongs
to the page that owns its state (rea-ui › Layout, plan ui-right-drawer abandoned 2026-10-19;
`ValidationResult.vue:498` does it that way). When this ships, `Payment.vue` owns the button and the
drawer, and the layout's right aside is empty again, as it was at `04016d3`.

Placement, the owner's (2026-11-23, in session): at the top of the page body, before the 查詢條件
collapse — between the fixed top bar (`Payment.vue:3-78`) and `<el-collapse v-model="activePanels">`
(`:81`). The panel itself does not move: it posts `ValidationJob`s
(`src/components/HospitalDataUploadPanel.vue:158`), whose results the 檢核結果 page lists.

Two consequences of the routing refactor, both accepted (owner, 2026-11-23): the drawer now renders
inside `.el-tabs__content { overflow: clip }` (`DefaultLayout.vue:98-99`) under `<KeepAlive>`
(`:35`), as `ValidationResult.vue:498` already does (not teleported, its comment `:497`) — a dev
check, not a design change; and a drawer left open on 支付標準 comes back open, panel state intact,
when the tab returns (KeepAlive keeps the instance; `destroy-on-close` only acts on close).

Base: the branch was cut from `develop@e7e7cb7` and equals it (`git rev-parse` both, 2026-11-23).

## Writes
`REA_UI (feature-upload-drawer-payment-only)`: `src/layouts/DefaultLayout.vue`, `src/views/Payment.vue`,
`tests/unit/layouts/DefaultLayout.test.js` (its `:54` asserts `[aria-label="申報資料上傳"]` exists —
that flips), a new `tests/unit/views/payment/Payment.test.js` (the folder holds only
`SaveDialog.test.js`). Not touched: `HospitalDataUploadPanel.vue` (it only emits `close`, `:160`;
its tests `tests/unit/components/HospitalDataUploadPanel.test.js` stand).

## Style
Repo style, simple, DRY (owner's standing instruction): the block moves as is — no new component, no
composable, no store. The `ref` is page-local like `ValidationResult.vue`'s drawer state; the button
reuses `Upload` from `@element-plus/icons-vue` and the same `title` / `aria-label`, so the existing
selector in the layout test serves the new Payment test too.

## Steps
1. `Payment.vue`: after the top bar's closing `</div>` (`:78`) and before `<el-collapse>` (`:81`), a
   right-aligned row with the `Upload` button (same `:icon`, `title`, `aria-label`,
   `DefaultLayout.vue:43-48`) and the `<el-drawer>` (`申報資料上傳`, `rtl`, `40%`, `destroy-on-close`,
   `:49-59`) around `HospitalDataUploadPanel`, bound to a local `ref(false)`, closed on the panel's
   `close` emit; the two imports (`:66-67`) move into the page's `<script setup>` (`:436-458`).
2. `DefaultLayout.vue`: the right aside becomes `<el-aside class="aside-right" />`; the `Upload` and
   `HospitalDataUploadPanel` imports and `isRightDrawerVisible` (`:66-67,73`) go. The aside's width
   rules stay (`:87-95`), so the main column's position does not move.
3. Tests: `DefaultLayout.test.js:54` asserts the button is absent; `Payment.test.js` mounts the page
   (stubbing its dialogs and the panel as the layout test stubs views), asserts the button renders
   and a click opens the drawer. `npx vitest run`, `npm run lint`, `npm run build`.
   Steps 1-3 landed as one commit `147c44d`: button `Payment.vue:81-88`, drawer `:89-99`, imports
   `:459,463`, `isUploadDrawerVisible` `:490`; aside `DefaultLayout.vue:42`; vitest 54 / 999, lint 0
   errors (5 pre-existing `MainSetting.vue` max-len warnings), build OK. Step 4 is the owner's.
4. `npm run dev`: the drawer opens on 支付標準 only, uploads a CSV, and the 檢核結果 page lists the
   jobs; switch tab with the drawer open and back — it is still open (accepted above).

## Done when
The 申報資料上傳 button and drawer appear on 支付標準 only, before 查詢條件; the other four tabs show
no upload entry; upload still posts jobs and the 檢核結果 page still lists them; suite, lint and
build pass; rea-ui › Layout and hospital-data-upload's drawer line cite the shipped commit.

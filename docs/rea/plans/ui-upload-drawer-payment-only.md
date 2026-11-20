# rea — ui-upload-drawer-payment-only: the 申報資料上傳 drawer belongs to the 支付標準 page

Status: draft

## Goal
The 申報資料上傳 drawer opens from every tab today: the `Upload` button and the `<el-drawer>` around
`HospitalDataUploadPanel` sit in the layout's right aside with a layout-local `isRightDrawerVisible`
(`REA_UI@bd068c8 src/layouts/DefaultLayout.vue:52-70,84`, since `442ef39`). The owner's word
(2026-11-20, in session): it should show on the 支付標準 page only. That also squares the drawer with
the standing ruling that a drawer belongs to the page that owns its state (rea-ui › Layout, plan
ui-right-drawer abandoned 2026-10-19; `ValidationResult.vue:498` does it that way). When this ships,
`Payment.vue` owns the button and the drawer, and the layout's right aside is empty again, as it was
at `04016d3`. Sequence: after plan ui-layout-routing, which rewrites the same layout file; the change
itself does not depend on the routing.

Open for the owner at signing: where the button sits on the 支付標準 page — in its fixed top bar
(`Payment.vue:3-100`, right-hand group), or at the top of the page body. The panel itself does not
move: it posts `ValidationJob`s (`src/components/HospitalDataUploadPanel.vue:158`), whose results the
檢核結果 page lists — the placement on 支付標準 is the owner's, recorded here, not derived.

## Writes
`REA_UI (develop)`: `src/layouts/DefaultLayout.vue`, `src/views/Payment.vue`,
`tests/unit/layouts/DefaultLayout.test.js` if it asserts the aside, `tests/unit/views/payment/` (a
new `Payment` drawer case or an existing file). Not touched: `HospitalDataUploadPanel.vue` (it only
emits `close`, `:160`; its tests `tests/unit/components/HospitalDataUploadPanel.test.js` stand).

## Steps
1. `Payment.vue`: the `Upload` button (same `:icon`, `title`, `aria-label`) at the place the owner
   chose, and the `<el-drawer>` (`申報資料上傳`, `rtl`, `40%`, `destroy-on-close`) around
   `HospitalDataUploadPanel` with a local `ref`, closed on the panel's `close` emit — the block moved
   from the layout as is (`DefaultLayout.vue:53-69`).
2. `DefaultLayout.vue`: the right aside becomes `<el-aside class="aside-right" />`; the `Upload`,
   `HospitalDataUploadPanel` imports and `isRightDrawerVisible` go. The aside's width rules stay
   (`:120-128`), so the main column's position does not move.
3. Tests: one case that 支付標準 renders the button and opens the drawer, and that the layout no
   longer does. `npx vitest run`, `npm run lint`, `npm run build`.

## Done when
The 申報資料上傳 button and drawer appear on 支付標準 only; the other four tabs show no upload entry;
upload still posts jobs and the 檢核結果 page still lists them; suite, lint and build pass; rea-ui ›
Layout and hospital-data-upload's drawer line cite the shipped commit.

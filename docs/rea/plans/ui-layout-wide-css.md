# rea — ui-layout-wide-css: the layout's wide mode is one class, and no rule serves a button that left

Status: verified
Writes: REA_UI (develop)
Signed: gotop1711 — 2026-12-01
Shipped: 2026-12-01 — REA_UI@eb1d3ea (develop, over a39d606; pushed by the owner — origin/develop = eb1d3ea)
Verified: gotop1711 — 2026-12-02

## Goal
`DefaultLayout.vue` says "wide" twice and still styles for a button it no longer has
(`REA_UI@a39d606 src/layouts/DefaultLayout.vue`; the owner's two observations, 2026-12-01, both
confirmed):

- `isWideMode` (`:52`, 加成 and 檢核結果) puts `wide-mode` on the `el-container` (`:3`) and
  `container-wide` on the `el-main` (`:5`). The second only carries `max-width: none; min-width: 0`
  (`:71-74`), which `.wide-mode .container` states with the same specificity.
- In wide mode the right aside keeps `width: 48px` under the comment 右側只有上傳按鈕 (`:84-90`). The
  button left for `Payment.vue:81-88` in `147c44d`; the rule arrived one commit later in `5e23e52`,
  with the aside already empty (`git show 5e23e52:src/layouts/DefaultLayout.vue`, `:42`). So 加成
  and 檢核結果 end 60px from the right edge and 12px from the left, while 加成's fixed top bar
  runs edge to edge with `padding-inline: 12px` (`AddOn.vue:3,178-185`).

Two more rules are leftovers of the same button (found while checking, same file):

- `:94-98`, both asides `padding-top: calc(52px + 12px); min-width: fit-content` (since `04016d3`,
  when the asides were made to hold things). Both asides are empty (`:4,42`): the padding shows
  nothing and `fit-content` of nothing is 0.
- `:78-82` in wide mode, `flex: 0 0 auto; width: 0; min-width: 0; padding: 0; overflow: visible` —
  five declarations to make an empty box take no room; `:94-98` comes later with the same
  specificity and overrides two of them anyway.

When this ships the asides are what they are — two empty spacers that centre the 1280px column
(`:66-68`) — and wide mode is `max-width: none` on the main column with the spacers gone. Seen:
加成 and 檢核結果 gain 48px on the right (12px each side); the other three tabs do not move.

Inferred, not run in a browser: `min-width: 0` on the main column is already the case, since
`.el-main` is `overflow: auto` (`node_modules/element-plus/dist/index.css`) and a scroll container's
automatic minimum size as a flex item is 0; nothing in `src/` overrides `.el-main`.

## Writes
`REA_UI (develop)` — directly on `develop`, at `a39d606` = `origin/develop`, no feature branch (owner,
2026-12-01, in session): `src/layouts/DefaultLayout.vue`, `tests/unit/layouts/DefaultLayout.test.js`. No other file names `container-wide`, `wide-mode`,
`aside-left` or `aside-right` (grep over `src/`, `tests/`, `mock/`).

## Style
Repo style, simple, YAGNI (owner's standing instruction): rules go, none is added beyond the two
that replace them; the template keeps `el-container`, both asides and their class names.

## Steps
1. `DefaultLayout.vue:5`: `<el-main class="container">`.
2. `DefaultLayout.vue:59-104`, the style block becomes:

   ```scss
   .container {
     max-width: 1280px;
     padding: 12px;
     padding-top: calc(52px + 12px);
   }

   /* 兩側空欄只負責把 1280px 的內容置中 */
   .el-aside {
     flex-basis: calc((100% - 1280px) / 2);
   }

   /* 加成與檢核結果使用整個視窗的寬度 */
   .wide-mode {
     .container {
       max-width: none;
     }

     .el-aside {
       display: none;
     }
   }

   /* overflow:hidden 會使頁內 position:sticky 元素（加成摘要面板）失效，改用 clip 僅裁切 */
   :deep(.el-tabs__content) {
     overflow: clip;
   }
   ```
3. `DefaultLayout.test.js:84,89,94`: the three `.container-wide` assertions go; the `.wide-mode`
   ones beside them (`:83,88,93`) already say which pages are wide.
4. `npx vitest run`, `npm run lint`, `npm run build`. One commit on `develop`:
   `refactor(layout): 寬版只用 wide-mode 一個 class，移除為上傳按鈕保留的側欄樣式`.
   Steps 1-4 landed as `eb1d3ea` (tried first on a scratch copy of `a39d606`, same numbers):
   `el-main` `DefaultLayout.vue:5`, spacers `:66-69`, wide mode `:71-80`; test `:81-92`. vitest 60
   files / 1089 passed; lint 0 errors, 942 warnings, none in the two files (937 are `68bcf48`'s
   檢核結果 views, 5 `MainSetting.vue`); build OK. Step 5 is the owner's.
5. Owner, `npm run dev`: Done when.

## Not in this plan
Dropping the asides for `margin-inline: auto` on the main column: a template change, and plan
federation-remote removes this frame altogether.

## Done when
加成 and 檢核結果 fill the window with 12px on each side, the right edge in line with 加成's top
bar; 支付標準 / 特殊材料 / 藥品 stay a centred 1280px column at any window width; the 加成 summary
panel still sticks; suite, lint and build pass; rea-ui › Layout cites the shipped commit.

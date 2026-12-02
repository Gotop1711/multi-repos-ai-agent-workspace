# rea — ui-lint-conformance: the ui's lint packages inside the whitelist, its warnings gone, and a ruling on Prettier

Status: shipped
Writes: REA_UI (develop)
Signed: gotop1711 — 2026-12-02
Amended: 2026-12-02 — the owner's four rulings: pin `eslint` to 9.39.1, `lint:fix` and the remaining warnings, commit; Prettier now, from the regulation and the whitelist, the architect not asked; the `.ts` files left unlinted; the lint fixes a new commit over `68bcf48`, which is not rewritten
Shipped: 2026-12-02 — REA_UI@e5ea8ae, REA_UI@412a40f, REA_UI@3fcb5ad, REA_UI@e974cf2
Amended: 2026-12-02 — owner: `no-console` allows `console.error`, and the line step 2 removed from `CrossBatchQuery.vue` returns — 附件六's 正確 samples log in the `catch` (`R.p353`), pictures looked at only after shipping
Shipped: 2026-12-02 — REA_UI@b73cf2f (the amendment, over e974cf2, which the owner pushed; b73cf2f not pushed)

## Goal
At `REA_UI@eb1d3ea` the ui met the regulation's ESLint recommendation and missed two things:
`eslint` and `@eslint/js` were locked at 9.39.3 where the whitelist stops at 9.39.1, and there was
no Prettier, which 肆 四 2 recommends. Beside the regulation, 942 warnings stood. Now the lint and
format packages sit at the whitelist's ceilings, Prettier formats `src/`, `tests/` and `mock/` with
the options the old ESLint rules asked, and `npm run lint` and `npm run format:check` are clean
(ui-lint).

## Rulings (owner, 2026-12-02)
1. `eslint` and `@eslint/js` go down to 9.39.1; run `lint` and `lint:fix`, fix what is left, commit.
2. Prettier is implemented from what the regulation and the whitelist say, without asking the
   architect. The regulation names no version and no options, only 「與 ESLint 一致」 (ui-lint › What
   is asked): so the whitelist's ceiling, 3.6.2, and the options the ESLint rules already asked.
3. The `.ts` files stay unlinted; `typescript-eslint` is not requested.
4. The `lint:fix` changes to the two 檢核結果 views are a new commit; `68bcf48` is not rewritten.

## Writes
`REA_UI (develop)`. Configuration and formatting only.

## Style
The repository's own: one flat `eslint.config.js`; a version pin, a lint pass, a configuration and
a formatting pass are four commits, so the last reads as whitespace alone.

## Steps
1. `e5ea8ae` `chore: eslint 與 @eslint/js 固定為 9.39.1` — `package.json`, exact versions (a `^` or
   `~` admits 9.39.3 again), and the lock. Lint unchanged at 0 errors / 942 warnings.
2. `412a40f` `style: 清除 lint 警告（942 → 0）` — `npm run lint:fix` (892 warnings in
   `ValidationResult.vue`, `CrossBatchQuery.vue`); 49 lines over 100 columns wrapped by hand in
   those two, `MainSetting.vue` and `crossBatchDataSource.js`, a template line broken only inside a
   tag, inside `{{ }}`, between two elements or at a space already there; the `console.error` in
   `CrossBatchQuery.vue`'s `catch` removed (`no-console`; the on-screen message stays), as no other
   file of `src/` logs — undone by step 5.
3. `3fcb5ad` `chore: 導入 Prettier 3.6.2` — `prettier` 3.6.2 and `eslint-config-prettier` 10.1.8,
   exact; `.prettierrc.json`; `.prettierignore` (the two generated `.d.ts`); `eslint.config.js`
   takes `eslint-config-prettier/flat` before the ui's rules and loses the fifteen formatting rules
   it switches off (`spaced-comment` and `curly` stay); scripts `format`, `format:check`;
   `.gitlab-ci.yml:87` runs `npm run format:check`. `npm install -E` also sorted two dependency
   keys and added the file's final newline.
4. `e974cf2` `style: 以 Prettier 格式化 src、tests、mock` — `npm run format`, 134 files, +8,756 /
   −4,240; three pagers of `CrossBatchQuery.vue` under `<!-- prettier-ignore -->` (ui-lint ›
   Prettier and Vue's whitespace).
5. `b73cf2f` `chore(lint): no-console 允許 console.error` — `eslint.config.js:107-110` takes `{ allow:
   ['error'] }`; `console.error('跨批次查詢失敗', error)` is back in the `catch`. A new commit: the
   first four were on `origin/develop` by then.
After each of 2–5: `npx vitest run` 60 files / 1089 tests, `npm run build` passes; after 5 lint is
clean under `NODE_ENV=production` too. Steps 1–4 are pushed (owner); 5 is on the local `develop`.

## Not as first signed
- `singleAttributePerLine: true` is one key more than the signed step listed: it is what
  `vue/max-attributes-per-line` enforced, and keeps 1,774 lines of `src/` from moving.
- The ui's rules come after `eslint-config-prettier`, not before: last, it would switch `curly` off.
- Steps 1 and 2 are two commits, where ruling 1 reads as one; the owner pushed them as they were.

## Done when
`npm ls eslint @eslint/js prettier` prints 9.39.1, 9.39.1, 3.6.2; `npm run lint` and `npm run
format:check` end clean; `npx vitest run` and `npm run build` pass; the 檢核結果 tab (both views) and
a rule dialog look as before in a browser — the one check not made here; a merge request into
`develop` is green after the owner's push.

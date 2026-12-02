# rea / ui-lint

What the NHIA regulation asks of a front-end project's lint and formatting, and what `REA_UI` has.
`R` = `docs/rea/sources/2026-09-21-nhia-his3-dev-standard-v2-full-p1-367.pdf.md@b3e81e38baa5` (`R
L<n>` a line, `R.p<N>` the picture of PDF page N, looked at); `W` =
`docs/rea/sources/2026-09-18-nhia-his3-library-whitelist.md.md@e97c76a4c25f`. The ui is read at
`REA_UI@e974cf2` (local `develop`, four commits over `origin/develop@eb1d3ea`, 2026-12-02), where
lint, the format check, the tests and the build were run.

## What is asked
- **A recommendation, not a mandate.** 肆 四「最佳實踐」 says 「配置 ESLint 規範代碼風格，推薦使用
  eslint-plugin-vue」 and 「結合 Prettier 格式化代碼，與 ESLint 一致」 (R L873–877). Neither is among the
  fourteen items of 肆 八 強制遵守清單 (R L914–931).
- **No rule set is given.** The regulation prints no ESLint or Prettier configuration and names no
  shared config; `lint` and `prettier` occur in its text layer only in the two lines above, in two
  VS Code extension lists and in 附件五's file tree — so neither its Git chapter (R L373–495) nor its
  CI/CD chapter (R L6435–6577) sets a lint gate. 圖 2 draws a 「安全掃瞄工具 SAST/DAST」 box
  (`R.p9`) and names no tool.
- **附件一, the environment.** The VS Code extensions to install include ESLint and Prettier (R
  L7258–7272, `R.p301`). Its own `npm init vue@latest` walk-through answers 「是否引入 ESLint
  用於程式碼品質檢測？」 with 否 (`R.p303`), and the shell's sample `vite.config` ends in `lintOnSave:
  false` (`R.p55`; a Vue CLI key that Vite does not read — inferred). The document's own scaffold
  has no lint.
- **附件六 JavaScript 開發規範** (R L8426–8517) is the style a lint set can hold: 2-space indent, no
  tab (L8429); a semicolon after every statement (L8432); single quotes, back-ticks for templates
  (L8434–8435); `const` first, `let` when reassigned, no `var` (L8441–8442); camelCase variables and
  functions, `UPPER_SNAKE_CASE` constants (L8444–8446, L8452); is/has/can on boolean functions
  (L8454); arrow functions for short callbacks, declarations over expressions (L8456–8458); object
  shorthand, destructuring (L8461, L8467); `try`/`catch` with a meaningful message (L8470–8471);
  `async`/`await` over promise chains (L8477); JSDoc on public functions (L8484–8485); ES modules
  (L8498); no `eval()` (L8513). 肆 二 adds kebab-case file names, PascalCase components, camelCase
  variables and methods (R L675–677).
- **附件六's samples are pictures only** (`R.p349`–`R.p356`, each a 正確 block against a 錯誤 one),
  and say what its text does not: a multi-line object ends without a trailing comma (`R.p351`,
  `R.p352`); a string holding a single quote takes double quotes (`R.p350`); a one-parameter arrow
  function is written `n => n * 2`, `response => response.json()` (`R.p351`, `R.p353`) but once
  `(fn) => {` (`R.p355`); and both 正確 error-handling samples call `console.error(…)` in the
  `catch` before rethrowing (`R.p353`).
- **The whitelist bounds the packages**: `eslint <=9.39.1`, `@eslint/js <=9.39.1`,
  `eslint-plugin-vue <=10.6.0`, `vue-eslint-parser <=10.2.0`, `globals <=16.4.0`, `prettier <=3.6.2`,
  `eslint-config-prettier <=10.1.8`, `eslint-plugin-prettier <=5.5.4`, `@vue/eslint-config-prettier
  <=10.2.0` (W L4227, L3089, L4231, L5476, L4371, L5026, L4228, L4230, L3716). No line of W names a
  TypeScript parser for ESLint (`typescript-eslint`, `@typescript-eslint/*`), `@stylistic/*`,
  `eslint-plugin-jsdoc`, `eslint-plugin-promise` or `unplugin-auto-import`.
- 附件五 asks a Node.js project for an `.eslintrc.js` at its root and the same two extensions (R
  L8167, L8344–8347): the BFF's matter (bff), not the ui's.

## What REA_UI has
Since plan ui-lint-conformance (`e5ea8ae`, `412a40f`, `3fcb5ad`, `e974cf2`); before it the ui had
ESLint alone, 9.39.3, sixteen deprecated core formatting rules and 942 warnings.
- **ESLint 9, flat config.** `eslint.config.js:8-11` is `@eslint/js` recommended, `eslint-plugin-vue`'s
  `flat/recommended`, then `eslint-config-prettier/flat`, which switches off every rule Prettier
  owns (39 `vue/*` ones among them); the ui's own rules follow it (`:24-134`), so that `curly`
  (`:31`), which the Prettier config also zeroes, stays on. Scripts `lint` = `eslint ./src`,
  `lint:fix` (`package.json:16-17`).
- **The rules are 附件六's, as far as core ESLint holds them**: `no-var`, `prefer-const` (`:27-28`),
  `camelcase` (`:35-43`), `func-style` declaration (`:61`), `prefer-arrow-callback` (`:64`),
  `object-shorthand` (`:68`), `prefer-destructuring` as a warning (`:71-80`), no empty `catch`
  (`:89`), `no-eval` (`:96-97`), `vue/component-api-style` for the Composition API (`:146`). Indent,
  semicolons and quotes are Prettier's now. Held by no rule: `UPPER_SNAKE_CASE` (`camelcase` lets it
  pass, does not ask for it), the is/has/can prefix, `async`/`await` over chains, JSDoc, kebab-case
  file names — the `.vue` files are PascalCase (`src/views/Payment.vue`), and
  `vue/match-component-file-name` (`:139-145`) only compares a declared `name`. Five `vue/*` naming
  rules are switched off (`:147-151`).
- **Prettier 3.6.2.** `.prettierrc.json:1-8`: `singleQuote`, `semi`, `printWidth` 100,
  `trailingComma` `none`, `arrowParens` `avoid`, `singleAttributePerLine` — what the deleted ESLint
  rules asked, so 附件六's 2 spaces, semicolons and single quotes hold (the 2 spaces and LF come from
  `.editorconfig:1-8`), and the options agree with its pictured samples but for the one `(fn) =>`.
  The last key keeps one attribute per line as `vue/max-attributes-per-line`
  did; without it the first format would have deleted 1,774 more lines of `src/` (measured on a
  scratch copy). Scripts `format` / `format:check` = `prettier --write|--check src tests mock`
  (`package.json:18-19`); `.prettierignore` leaves out the two generated `.d.ts`.
- **Versions**, all exact pins at the whitelist's ceiling: `eslint` and `@eslint/js` 9.39.1,
  `eslint-config-prettier` 10.1.8, `prettier` 3.6.2 (`package.json:34,42,43,47`); a `^` would admit
  a release W does not. `eslint-plugin-vue` 10.3.0, `vue-eslint-parser` 10.2.0, `globals` 16.4.0
  are within. npm marks `eslint@9.39.1` 「no longer supported」 on install: the ceiling is W's.
- **Coverage.** ESLint lints 76 files of `src/`: 37 `.vue`, 39 `.js`. Its 14 `.ts` files are
  skipped — no config block matches `.ts`, and W admits no TypeScript parser; ruling (owner,
  2026-12-02): not asked for. Prettier covers all 159 files of `src/`, `tests/`, `mock/` but the two
  generated ones, the `.ts` included. `vite.config.js` is ignored (`eslint.config.js:159`).
- **Auto-import globals** reach the config from a committed, generated `.eslintrc-auto-import.json`
  through `.eslint-auto-import.js` (`eslint.config.js:6,21`; written by `vite.config.js:40-44`).
- **The pipeline** runs `npm run lint` and `npm run format:check` in `unit-test`, on a merge
  request into `develop` (`.gitlab-ci.yml:83-87`).
- **Result.** `npm run lint`: no problem line. `npm run format:check`: all files pass. `npx vitest
  run`: 60 files, 1089 tests. `npm run build`: passes.

## Prettier and Vue's whitespace
Prettier breaks a long line between two inline siblings, reading the new line as the space it
replaced; Vue's template compiler (`whitespace: 'condense'`, the default) drops a whitespace-only
node between two elements once it holds a line break. So `</button> <b>1</b> <button>` formatted
onto three lines renders without its spaces. The format pass did this in one file only: the three
pagers of `src/views/validationResult/CrossBatchQuery.vue`, seven spaces — each now under `<!--
prettier-ignore -->` (`:348`, `:413`, `:607`), their mark-up as it was. Checked by parsing every
template of `src/` at `eb1d3ea` and at `e974cf2` (`@vue/compiler-dom`, condense): elements, static
attributes, directive names, trimmed text and whitespace-only nodes are the same in all 37 but for
one dropped `;` in a `style` attribute (`RuleShows.vue`); what differs beyond that is the edge
spaces of block elements' text and the layout of expressions.
A new template that separates inline elements by a space on one line is exposed the same way.

## Against the regulation
- **Met**: ESLint with `eslint-plugin-vue`; Prettier, its options the ESLint rules' own (肆 四 1–2);
  the lintable part of 附件六; every lint and format package inside W.
- **The regulation names no Prettier version and no options** — only 「與 ESLint 一致」; the version
  is W's ceiling and the options are the ui's reading of that sentence (owner, 2026-12-02: implement
  from the regulation, do not ask the architect).
- **Not asked, left**: the `.ts` files are formatted but not linted (ruling above).
- **Open — `no-console` against 附件六's sample.** The ui's rule, from its first commit, warns on any
  `console` call and fails it under `NODE_ENV=production` (`eslint.config.js:107`); `412a40f`
  removed the one live call for it, `console.error('跨批次查詢失敗', error)` in `CrossBatchQuery.vue`'s
  `catch` (the on-screen message stays, the error object is no longer logged). The appendix's 正確
  samples log exactly there (`R.p353`). The removal was made before those pictures were looked at;
  whether the rule should allow `console.error` and the line return is the owner's.
- Not seen in a browser: any screen since the four commits; the parse above is the evidence that
  nothing renders differently.

# rea / ui-lint

What the NHIA regulation asks of a front-end project's lint, and what `REA_UI` has. `R` =
`docs/rea/sources/2026-09-21-nhia-his3-dev-standard-v2-full-p1-367.pdf.md@b3e81e38baa5` (`R L<n>` a
line, `R.p<N>` the picture of PDF page N, looked at); `W` =
`docs/rea/sources/2026-09-18-nhia-his3-library-whitelist.md.md@e97c76a4c25f`. The ui is read at
`REA_UI@eb1d3ea` (`develop`, 2026-12-01); its lint was run there on 2026-12-02 (`npx eslint ./src`,
nothing written).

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
- **The whitelist bounds the packages**: `eslint <=9.39.1`, `@eslint/js <=9.39.1`,
  `eslint-plugin-vue <=10.6.0`, `vue-eslint-parser <=10.2.0`, `globals <=16.4.0`, `prettier <=3.6.2`,
  `eslint-config-prettier <=10.1.8`, `eslint-plugin-prettier <=5.5.4`, `@vue/eslint-config-prettier
  <=10.2.0` (W L4227, L3089, L4231, L5476, L4371, L5026, L4228, L4230, L3716). No line of W names a
  TypeScript parser for ESLint (`typescript-eslint`, `@typescript-eslint/*`), `@stylistic/*`,
  `eslint-plugin-jsdoc`, `eslint-plugin-promise` or `unplugin-auto-import`.
- 附件五 asks a Node.js project for an `.eslintrc.js` at its root and the same two extensions (R
  L8167, L8344–8347): the BFF's matter (bff), not the ui's.

## What REA_UI has
- **ESLint 9, flat config.** `eslint.config.js:6-8` is `@eslint/js` recommended plus
  `eslint-plugin-vue`'s `flat/recommended`, then one block of rules (`:21-188`) and a `.vue` block
  (`:191-208`); the file and `.editorconfig` are as the first commit `f7a2f0f` (2026-06-18) left
  them. Scripts `lint` = `eslint ./src` and `lint:fix` (`package.json:16-17`). The pipeline runs
  `npm run lint` in `unit-test`, on a merge request into `develop` (`.gitlab-ci.yml:83-86`;
  ui-deployment › The pipeline).
- **The rules are 附件六's, as far as core ESLint holds them**: `no-var`, `prefer-const` (`:24-25`),
  `semi` always (`:28`), `quotes` single (`:32-39`), `indent` 2 (`:43-60`), `camelcase` (`:86-94`),
  `func-style` declaration (`:112`), `prefer-arrow-callback` (`:117`), `object-shorthand` (`:121`),
  `prefer-destructuring` as a warning (`:125-134`), no empty `catch` (`:143`), `no-eval` (`:150-151`),
  and `vue/component-api-style` for the Composition API (`:201`). The file's section comments follow
  the appendix's headings (inferred: written from it).
- **Held by no rule**: `UPPER_SNAKE_CASE` (`camelcase` lets it pass, does not ask for it), the
  is/has/can prefix, `async`/`await` over chains, JSDoc, kebab-case file names — the `.vue` files
  are PascalCase (`src/views/Payment.vue`), and `vue/match-component-file-name` (`:194-200`) only
  compares a declared `name`. Five `vue/*` naming rules are switched off (`:202-206`).
- **No Prettier**: not in `package.json` or `package-lock.json`, no `.prettierrc*`. Formatting is
  sixteen core rules instead — `indent`, `semi`, `quotes`, `comma-dangle`, `max-len` (100, a warning,
  `:63-71`), `brace-style` and ten more — each marked deprecated since ESLint 8.53.0 in favour of
  `@stylistic/eslint-plugin` (the rule metadata of the installed `eslint@9.39.3`), plus
  `.editorconfig:1-8` (utf-8, 2 spaces, LF, 100 columns).
- **Versions.** `eslint` and `@eslint/js` are `^9.39.3`, locked 9.39.3 (`package.json:32,40`,
  `package-lock.json:1331,3966`): above W's 9.39.1. `eslint-plugin-vue` 10.3.0, `vue-eslint-parser`
  10.2.0 and `globals` 16.4.0 (`package-lock.json:4026,7077,4526`) are within.
- **Coverage.** `eslint ./src` lints 76 files: 37 `.vue`, 39 `.js`. The 14 `.ts` files under `src/`
  — `api/modules/*/{index,types}.ts`, `api/odata.ts`, `utils/rule/ruleUIConfig.ts`, two generated
  `.d.ts` — are skipped: no config block matches `.ts` (naming one prints 「File ignored because no
  matching configuration was supplied」) and no TypeScript parser is installed. `tests/` (60 files)
  and `mock/` (6) are outside the script's path; `vite.config.js` is ignored (`:214`).
- **Auto-import globals** reach the config from a committed, generated `.eslintrc-auto-import.json`
  through `.eslint-auto-import.js` (`eslint.config.js:5,18`; written by `vite.config.js:40-44`).
- **Result.** 0 errors, 942 warnings, 819 of them auto-fixable; 935 sit in
  `src/views/ValidationResult.vue` (540) and `src/views/validationResult/CrossBatchQuery.vue` (395),
  both last written by `68bcf48` (2026-12-01). By rule: `vue/html-indent` 643,
  `vue/max-attributes-per-line` 117, `vue/singleline-html-element-content-newline` 92, `max-len` 77,
  `vue/multiline-html-element-content-newline` 12, `no-console` 1. A warning does not fail the job:
  no `--max-warnings` anywhere.

## Against the regulation
- **Met**: ESLint is configured, with `eslint-plugin-vue`, and holds the part of 附件六 a core rule
  can; the pipeline runs it.
- **Not met**: Prettier (asked as best practice, not mandatory); the whitelist's ceiling for
  `eslint` and `@eslint/js`, two patch releases over.
- **Not asked, yet a gap**: the `.ts` files are never linted, and W admits no parser that could;
  942 warnings stand.
- What to change, and the rulings it waits for: plan ui-lint-conformance.

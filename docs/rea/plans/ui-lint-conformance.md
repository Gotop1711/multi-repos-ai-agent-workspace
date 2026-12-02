# rea — ui-lint-conformance: the ui's lint packages inside the whitelist, its warnings gone, and a ruling on Prettier

Status: draft

## Goal
ui-lint › Against the regulation reads `REA_UI@eb1d3ea` as meeting the regulation's ESLint
recommendation and missing two things: `eslint` and `@eslint/js` are locked at 9.39.3 where the
whitelist stops at 9.39.1, and there is no Prettier, which 肆 四 2 recommends and 肆 八 does not
mandate. Beside the regulation, 942 warnings stand and 14 `.ts` files are never linted. When this
ships, the two packages are inside the whitelist and `npm run lint` prints nothing; Prettier and
the `.ts` files are settled by the owner's rulings below, each written into ui-lint.

## Rulings wanted before signing
1. **`eslint` 9.39.3 against the whitelist's 9.39.1.** Pin down (step 1), or have the architect
   raise the row. Recommended: pin — nothing in `eslint.config.js` needs a release newer than
   9.39.1 (inferred from the file; not tried).
2. **Prettier.** Adopt it, or rule that ESLint's own formatting rules stand. The regulation gives no
   Prettier configuration, so one written here is a guess at what the shell's team uses; and the
   first run reformats most of `src/` in one commit, across every open branch (how many files: not
   measured — fetching `prettier` for a dry run was refused in the drafting session). Recommended:
   ask the architect whether the shell project carries an ESLint/Prettier configuration to copy,
   and adopt Prettier with that, at the Federation conversion (plan federation-remote); until then
   the ruling is "ESLint formatting stands". Steps 3–4 apply only if the ruling is to adopt now.
3. **The `.ts` files.** Linting them needs `typescript-eslint`, which the whitelist does not carry.
   Recommended: ask the architect for it; not in this plan until granted.
4. **The two 檢核結果 views.** `lint:fix` rewrites the templates of `ValidationResult.vue` and
   `CrossBatchQuery.vue` (Julian's `68bcf48`): step 2, on the owner's word that their author agrees.

## Writes
`REA_UI (develop)`. Configuration and formatting only; no logic.

## Style
The repository's own: one flat `eslint.config.js`, no new config file unless ruling 2 adopts
Prettier; a version pin and a formatting pass are separate commits, so the second reads as
whitespace alone.

## Steps
1. `package.json:32,40` — `"@eslint/js": "9.39.1"`, `"eslint": "9.39.1"` (exact: `^` or `~` admits
   9.39.3 again); `npm install`; `npm run lint` reports what it did before; `npx vitest run`; `npm
   run build`. Commit `chore: eslint 9.39.1 — the library whitelist's ceiling`.
2. `npm run lint:fix` (819 of the 942 warnings), then the rest by hand: 77 `max-len` and what a fix
   cannot reach of the template rules in the two views, the `no-console` line. `npm run lint` prints
   no warning; `npx vitest run`. Commit `style: lint warnings in the 檢核結果 views`.
3. *(ruling 2 = adopt)* `prettier` (≤ 3.6.2) and `eslint-config-prettier` (≤ 10.1.8) as dev
   dependencies; `.prettierrc.json` — the shell's file if there is one, else `{ "singleQuote": true,
   "semi": true, "printWidth": 100, "trailingComma": "none", "arrowParens": "avoid" }`, which is
   what `eslint.config.js:28-116` asks today; `eslint-config-prettier` last in `eslint.config.js`
   and the sixteen deprecated formatting rules deleted from it; scripts `format`, `format:check`;
   `npm run format:check` beside `npm run lint` in `.gitlab-ci.yml:86`.
4. *(ruling 2 = adopt)* `npm run format` over `src/`, `tests/`, `mock/`: one commit, nothing else
   in it.

## Done when
`npm ls eslint @eslint/js` prints 9.39.1 for both; `npm run lint` ends with no problem line;
`npx vitest run` and `npm run build` pass; a merge request into `develop` is green. Each ruling
above is in ui-lint › Against the regulation.

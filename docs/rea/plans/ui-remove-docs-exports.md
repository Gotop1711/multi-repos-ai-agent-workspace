# rea — ui-remove-docs-exports: REA_UI tracks no `docs/` and no `exports/`, and ignores both

Status: verified
Writes: REA_UI (develop)
Signed: gotop1711 — 2026-11-25
Amended: 2026-11-25 — on `develop` itself, no new branch (owner, at signing)
Shipped: 2026-11-25 — REA_UI@9180866 (develop, local, over develop@2843adf = origin/develop)
Verified: gotop1711 — 2026-11-25

## Goal
`REA_UI@5e23e52` (99, 2026-11-23, `fix(add-on): update`; on `develop` since `f07ae93`) added two
top-level directories from 99's local Kombai prototype work: `docs/addon-board-design.md` (the Add-On
Board design spec, 617 lines) and `exports/` — `addon-board.html` and `addon-board-snapshot.html`
(334 KB each, 3 lines apart), written by `node .kombai/prototype/build-export.mjs`
(`docs/addon-board-design.md:14`), whose source `.kombai/` the same commit gitignores
(`.gitignore:41-42`), plus `exports/addon-board-design.md`, an older copy of the spec (121 lines
differ). `exports/` never existed before; `docs/` existed 2026-07-28 → 2026-09-21 and was removed by
`a024004` (documents live in the workspace). The owner's word, agreed with 99 (2026-11-25, in
session): delete both directories and ignore both. When this ships, `git ls-files docs exports` is
empty on `develop` and a new file under either is ignored.

The spec stays readable at `REA_UI@5e23e52 docs/addon-board-design.md` (blob `33b987b`, the same at
`develop@2843adf`): `5e23e52` is on `origin/develop`. `ingest` refuses a file inside `projects/` by
design (a child's document is cited `<repo>@<sha>` + path, never copied), so nothing is copied into
the workspace. Plan ui-addon-level-evaluation L40 cites the spec's §7 `case` fields (`:386`) with no
sha — that plan is held as draft, so its re-cite is its own (Done when).

## Writes
`REA_UI (develop)` — the owner's choice at signing (2026-11-25): one commit on `develop@2843adf`
(= `origin/develop`, `git fetch` 2026-11-25), apart from plan ui-addon-kernel-api's
`feature-addOn-extra`. Files: `docs/addon-board-design.md`,
`exports/addon-board-design.md`, `exports/addon-board.html`, `exports/addon-board-snapshot.html`
(removed), `.gitignore`. Nothing outside them names either path: `git grep` at
`5e23e52` finds only `validationResultDemoData.js:82`, which names the kernel's `docs/codes/`.

## Steps
1. On `develop`, after checking `develop` = `origin/develop` and a clean working tree.
2. `git rm -r docs exports` — the four files above.
3. `.gitignore`: after the Kombai block (`:41-42`) and its blank line, before `# Local env overrides`,
   three lines and a blank one
   ```
   # 本機產生的設計文件與原型匯出（不進版控）
   /docs/
   /exports/
   ```
   Root-anchored: only the two top-level directories (no tracked path below the root has either name).
4. Check: `git ls-files docs exports` empty; `git check-ignore -v docs/x.md exports/x.html` names
   `.gitignore:45-46`; `npx vitest run`, `npm run lint`, `npm run build` as on `develop`.
5. Commit `chore: remove docs/ and exports/ — the Add-On Board design and its prototype exports stay
   local; ignore both` (the owner commits if the agent's commit is refused); push and merge request are
   the owner's.
   Steps 1-5 landed as `9180866`: 4 files removed (7,052 lines), `.gitignore:44-46`;
   `git check-ignore` names `:45` / `:46`, `src/docs/` stays unignored; vitest 57 files / 1037 tests
   pass, lint 0 errors (24 pre-existing warnings, `MainSetting.vue`, `ValidationResult.vue`), build OK.

Consequence, for 99 before pulling: a pull that brings this commit deletes the four files from the
working tree. The exports rebuild from `.kombai/`; the spec does not — keep a copy (under
`.kombai/` is ignored already) or restore it with `git show 5e23e52:docs/addon-board-design.md`.

## Done when
- `develop` carries the commit; `git ls-files docs exports` is empty there; both paths are ignored.
- Plan ui-addon-level-evaluation L40 re-cited to `REA_UI@5e23e52 docs/addon-board-design.md:386`
  when that plan is next taken up.

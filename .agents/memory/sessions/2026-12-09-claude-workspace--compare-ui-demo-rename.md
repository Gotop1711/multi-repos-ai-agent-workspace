# 2026-12-09 | claude | workspace | compare-ui-demo-rename

## Task
Owner, after the comparison got its own root folder: is `compare` clear enough as a name? What is
compared is a front end only — its look, measured, and its behaviour, walked — against a demo page.
The owner's ruling: the split stays (the tool under `tools/`, a comparison's papers in its folder),
and every tool, command and script of it is named `compare-ui-demo`.

## Done
- Root folder `compare/<product>/<feature>/` → `compare-ui-demo/<product>/<feature>/` (`ORG_RE`,
  `.gitignore`, the write surface, AGENTS.md's and README's layout).
- `tools/compare-demo/compare-demo.ts` → `tools/compare-ui-demo/compare-ui-demo.ts` (package name,
  lock file, README, example config, the report's title).
- `/compare-demo` → `/compare-ui-demo`; `workspace.sh compare new | run | rm` →
  `workspace.sh compare-ui-demo new | run | rm`.
- `check` fails a root `compare/` and names the new folder. CHANGELOG line.
- README › A screen built from a demo page: how it works, for a person — it had two lines there.
- `compare-ui-demo run … --demo <html|url>` (the owner's word): a path is from the workspace root,
  made absolute for the tool, which reads one from the config's folder. Tried on a copy of a design.
- README's line caps follow `check` (180, 400, 450; it said 80, 150, 80) — reported, then asked.

## Decisions & pitfalls
- Why two places at all (the owner asked): the tool is boilerplate, one copy for every organization;
  a comparison's config and papers are an organization's. One folder cannot be both under `ORG_RE`.
- Kept: the names inside a comparison (`config.ts`, `demo-tokens.md`, `acceptance.md`, `runs/`),
  which the method's note gives; the npm script `npm run compare` inside the tool's package;
  `CAP_COMPARE`; `docs/<product>/compare/` in `check`, the name of the place refused since the
  folder left `docs/`.
- Earlier CHANGELOG lines and session logs keep the old names: they say what was true then.
- A replacement by pattern missed three bare words in `workspace.sh` (the `case` label and two
  folder arguments); found by reading the diff, not by `bash -n`.
- `tools/compare-demo/node_modules` is untracked: after the rename it stays behind in a clone's
  old folder — move it (`mv tools/compare-demo/node_modules tools/compare-ui-demo/`) or install anew.

## TODO
- Owner: an organization's branch gets this by `git rebase main`, then `git mv compare
  compare-ui-demo` and the paths in its plan, modules and each `config.ts` import.

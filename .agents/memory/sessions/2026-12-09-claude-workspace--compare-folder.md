# 2026-12-09 | claude | workspace | compare-folder

## Task
Owner, the same day `tools/compare-demo` landed: the two papers of a comparison sat among a product's
modules and its config — code — under `docs/`; neither is a document of the product. Redesign where
the comparison's files live so they do not mix with the documents and the plans.

## Done
- A comparison is one folder at the root, `compare/<product>/<feature>/`: `config.ts`,
  `demo-tokens.md`, `acceptance.md` (≤ 400 wrapped lines each), and `runs/<run>/` (gitignored).
  Organization content (`ORG_RE`), in the write surface, in AGENTS.md's layout and README's.
- `workspace.sh compare new | run | rm`; `check` — the folder holds those names only, a product
  must exist, a tracked run fails, `docs/<product>/compare/` now fails with the new place, a
  comparison no open plan names is a warning; `keepers` counts a comparison as citing a source (its
  papers by the source's name, its config by the original's), so `prune` leaves the design alone.
- `tools/compare-demo`: `--out` / `--against` take a bare run name, a folder beside the config
  (`runs/<name>`, default `last`); a missing earlier run is said, not skipped silently. README,
  `example.config.ts`, `/compare-demo` follow. CHANGELOG line.

## Decisions & pitfalls
- Under `docs/<product>/compare/<feature>/` the split and `check` would have needed nothing new,
  but the config would still be code under `docs/`; a root folder costs one alternative in `ORG_RE`.
- Not tied to a plan's removal: a comparison measures a design, and more than one plan can build
  from it. `check` warns when no open plan names it; the owner decides with `compare rm`.
- Run output moved out of `.agents/scratch/`: a stage's before → after needs the earlier run, and
  one folder answers "where are the results".
- The papers keep the names the method's note gives them; only their folder changed.
- `compare rm` first refused a folder never committed (`git status` lists it as untracked); the
  guard now asks for a clean state only of what git tracks.
- Amending this commit after an organization's branch was rebased on it made the next rebase
  replay the old copy and conflict: `git rebase --onto main <the old commit>`.

## TODO
- Owner: an organization's branch gets this by `git rebase main`, then moves its comparison.
- `compare run` passes a run and an earlier run only; `--only`, `--demo`, `--app` go through `npm run compare`.

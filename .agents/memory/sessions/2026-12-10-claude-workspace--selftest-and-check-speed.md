# 2026-12-10 | claude | workspace | selftest and check speed

## Task
The owner asked for a review of the workspace itself, ruled on what to take from it, and approved the
first stage: mechanical fixes that change no rule and no existing document.

## Done
- `tools/selftest.sh` — the commands a session runs, on a throwaway copy with a boilerplate branch and
  an organization's: 62 checks, 17 s. On the unchanged tree it failed twice, as meant: no gitleaks
  warning yet, and two references to sections that are gone.
- `keepers()` skips `sources/`, the originals and a comparison's `runs/` (`--exclude-dir`). Measured on
  an organization's tree, read-only: check 36.9 s → 7.3 s; keepers of all 84 sources identical before
  and after; check's output the same but for the new warning.
- `check` warns when gitleaks is not installed.
- The two dead references: `check`'s message for a file directly under `docs/`; README's last line.

## Decisions & pitfalls
- `main` is checked out in its own worktree beside the workspace, so a change here never switches the
  directory an organization's sessions work in.
- The interactive shell's `grep` was not the script's: timings were taken through `bash -c`, which
  finds `/usr/bin/grep` as the script does.
- A grep without `--exclude-dir` would fail silently behind `2>/dev/null` and every source would look
  uncited — `prune --apply` would then remove them. Selftest part 7 is the guard: it fails loudly there.
- Not done: one scan for all names instead of one per source. `keepers()` is shared by check, prune and
  plan done; the 7 s left are process spawns in check's loops, not this scan.

## TODO
- An organization's branch gets this by its owner's `git rebase main`, at a moment no other session
  works in it.
- Next, on the owner's word: closeout commits by path and a subject cap; `plan apply`, the logs'
  `[workspace]` lines listed by `check`, a report of scratch; last, the index's Plans made by a command.

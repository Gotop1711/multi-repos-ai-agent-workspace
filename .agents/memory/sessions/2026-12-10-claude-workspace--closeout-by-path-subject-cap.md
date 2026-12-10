# 2026-12-10 | claude | workspace | closeout by path, subject cap

## Task
The second stage the owner approved: two small rules for the closeout commit, with the wording and the
number left to the proposal made in session.

## Done
- AGENTS.md › Every session, step 5: the closeout commit is of the paths the session wrote or removed,
  named; its subject is at most 72 characters, the rest the body.
- `.githooks/commit-msg` refuses a longer subject; `setup`'s message and README say so.
- README: `main` in a worktree of its own.
- `tools/selftest.sh`: 73 characters refused, 72 let through, 30 characters in 90 bytes let through,
  a revert's own subject let through — 67 checks.
- gitleaks 8.30.1 installed here from Homebrew's formula on the owner's word; the hook's scan now runs.

## Decisions & pitfalls
- Characters are counted with perl (`-CSD`), not `wc -m`: `wc -m` counts bytes when the hook runs
  without a UTF-8 locale, and a subject of CJK text would be refused at a third of the cap.
- Subjects git writes are exempt (`Merge …`, `Revert "…"`, `fixup!`, `squash!`, `amend!`): a revert of
  a 72-character subject is 81. A rebase does not run the hook on what it replays, so older subjects
  stay; `commit --amend` on one of them is refused until its subject is shortened.
- Committing by path does not stop `check` in pre-commit from reading another session's half-written
  document in the working tree: that part of sharing one directory is not solved here.

## TODO
- An organization's branch gets this by its owner's `git rebase main`.
- Next, on the owner's word: `plan apply`; the logs' `[workspace]` lines listed by `check`; a report
  of scratch; last, the index's Plans section made by a command.

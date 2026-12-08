# 2026-12-08 | claude | workspace | plan-patch

## Task
Owner, in session: a plan's exact change should not be whole files in its Steps — "switch to the
patch way". A feature of some thirty files had been split into three plans to stay under the
450-line cap, and even the first could only describe its data and tests and pin them by sha256
to a scratch copy on one disk.

## Done
- `./workspace.sh plan patch <product> <feature> <repo> <dir>`: the child's HEAD against a tried
  copy, written as `docs/<product>/plans/<feature>.<repo>.patch` with a two-line `#` header.
  Made in a throwaway repository (HEAD's tree as one commit, the copy staged over it, the copy's
  own `.gitignore` keeping dependencies and build output out); the child is only read. Refuses
  an empty change, a binary file, a result over 1 MiB, and a patch that does not rebuild the
  copy's tree from HEAD.
- `check`: under `plans/` only `<feature>.md` and `<feature>.<repo>.patch`; a patch must be
  cited by its plan at the blob it has now. `plan done` / `plan rm` remove a plan's patches.
- AGENTS.md › Documents, › Plans, › Red lines; README's command table; one CHANGELOG line.

## Decisions & pitfalls
- The cap stays 450: raising it to fit whole files would have been no cap. The plan keeps what
  a reader signs for — goal, decisions, what each step does — and cites the bytes.
- One signature still: a later stage's patch comes under `Amended:`, on the owner's word. A
  plan that should be signed stage by stage stays several plans.
- `check` does not test whether a patch applies to the child: after shipping it cannot (it is
  already in), and before signing `plan patch` has proved it.
- Not enforced: that a signed plan's new patch has its `Amended:` line — `check` sees only that
  the cited blob is the current one.
- Tried on an organization's branch before committing here: a nine-file patch applied with
  `git apply --index` to a fresh extract of the child's HEAD gave the tried copy, byte for byte;
  the `#` header lines do not disturb `git apply`.
- A first `--shortstat` with `--cached` and two trees printed nothing; the two-tree form alone.

## TODO
- Organizations: `git rebase main`, then `check`; a plan with whole files in its Steps may be
  re-cut to a patch when it is next touched, not before.

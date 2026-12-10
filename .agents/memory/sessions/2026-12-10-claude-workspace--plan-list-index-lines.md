# 2026-12-10 | claude | workspace | plan list, a plan's index line

## Task
The last stage the owner approved: the index stops carrying where a plan stands. The owner's ruling,
taken from the proposal: one line per plan — its link and a short description — and the state printed
by `plan list` and `check`.

## Done
- `plan list <product>`: state, date of the line that made it, feature, and the index's description —
  read from each plan's header; a count, and a reminder when shipped plans wait for `Verified:`.
- `check`: a plan's line in `index.md` is at most two lines wrapped at 100 columns and does not open
  with draft / signed / shipped / verified / abandoned.
- AGENTS.md › Plans and the signature gate, README, CHANGELOG; `tools/selftest.sh`: 112 checks.
- Read-only on an organization's tree: `plan list` showed one plan the index called a draft that its
  header had shipped seven weeks earlier; the new `check` named 38 faults in 29 lines there.

## Decisions & pitfalls
- Not generated from the plan's H1: three plans of the tree looked at have no title there, and writing
  one would be an edit to a signed plan. The description stays in the index, written once at
  `plan new`; what is generated is the state.
- The length is measured as every cap is, `fold -w 100`, so no second way of counting: a link takes
  40 to 85 columns of the 200.
- An organization's branch fails `check` on its next rebase until its plan lines are shortened: the
  message says what a line may hold. Its index is rewritten on that branch, before the rebase.
- `plan new` and `plan done` still write the index: two edits in a plan's life, where it was every
  change of state.

## TODO
- An organization's branch: rewrite the index's plan lines, then its owner's `git rebase main`.

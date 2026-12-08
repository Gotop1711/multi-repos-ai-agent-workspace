# 2026-12-08 | claude | workspace | shipped-plan-keeps-sources

## Task
Owner, in session: a shipped plan's citation must keep its sources and originals; only after
`Verified:` may they be removed.

## Done
- `keepers()` skips a plan as history when it carries `Verified:` or `Abandoned:` — it was
  `Shipped:` or `Abandoned:` (`workspace.sh:58`, the comment at `:49`). `check`'s warning, `prune`
  and `plan done` share the function, so all three follow.
- AGENTS.md › Documents says when a source stays; one CHANGELOG line (55 wrapped lines).

## Decisions & pitfalls
- How it was found: `plan done` on one verified plan ran the shared prune and removed a document
  that only another plan — shipped, awaiting `Verified:` — cited, with its gitignored original.
  The text was in git (the plan cites it by blob); the original had to be rebuilt from it and
  checked against the header's `sha256`. `check` had warned beforehand, as designed.
- `Abandoned:` stays history: it is final like `Verified:`, and such a plan is removed by
  `plan done` in the same closeout.
- Not changed: `plan done` still runs the whole prune, not only the removed plan's sources — with
  this rule what it removes is what nothing waiting cites.

## TODO
- Organizations: `git rebase main`, then `check`.

# 2026-11-02 | claude | workspace | plan-cap

## Task
Owner, in session: put an API contract (three endpoints, each request and response schema with a
full example, repeated per endpoint rather than referenced) into one standalone plan. It came to
432 wrapped lines against a plan cap of 80.

## Done
- `CAP_PLAN` 80 → 450 (`workspace.sh:23`), AGENTS.md › Documents, one CHANGELOG line. `check` PASS.
- Not pushed: the change raises a cap above the module cap, so the owner confirms before `main` moves.

## Decisions & pitfalls
- Raised, not cut: the owner's standing preference is to raise a cap when the structure grows rather
  than contort the document, and the owner asked for the repetition explicitly.
- 450, not 300 (the module cap): 300 would have forced the contract back to cross-references.
- Splitting the contract into one plan per endpoint was rejected: one agreement, one document.

## TODO
- Owner: confirm the cap, then push `main`; organizations rebase onto `main` and run `check`.

# 2026-12-02 | claude | workspace | index-cap

## Task
Owner, in session: raise the index cap to 180.

## Done
- `CAP_INDEX` 120 → 180 (`workspace.sh:23`), AGENTS.md › Documents, one CHANGELOG line.
- CHANGELOG sat at its own cap of 60: the oldest entry (2026-09-16, **v2**) was cut, as its header
  says to; `git log -p -- CHANGELOG.md` keeps it. Now 52 wrapped lines.

## Decisions & pitfalls
- Raised, not cut: an index is one line per module, repository and plan, and a product whose
  shipped plans wait for `Verified:` cannot shorten it by itself. The owner named the number.
- `check` wraps with `fold -w 100`, which counts a CJK character as three columns — a hook that
  reads as one line can count as two.

## TODO
- Organizations: `git rebase main`, then `check`.

# 2026-12-02 | claude | rea | ui-layout-wide-css-verified

## Task
Owner: the wide layout looks right in the browser, `Verified:` is in plan ui-layout-wide-css —
close it out.

## Done
- The owner's `Verified: gotop1711 — 2026-12-02` line was in the plan header (uncommitted); `check`
  failed on `Status: shipped` against it — header `Status:` set to `verified`, nothing else touched.
- What the plan delivered is in rea-ui › Layout, cited at `REA_UI@eb1d3ea` (`develop`, pushed by
  the owner): `wide-mode` alone makes 加成 and 檢核結果 full-width; the asides are empty spacers.
- Committed the Verified line and this log, then `plan done rea ui-layout-wide-css` (plan, index
  link and its 2026-12-01 session log removed; git keeps them), `check`, closeout commit. Not
  pushed: `rea` is pushed only on the owner's word.

## Decisions & pitfalls
- Carried over from the removed log: run a child's vitest / build from inside a scratch copy, or
  expect `.eslintrc-auto-import.json` at the workspace root (auto-import writes to the cwd; `check`
  catches it as a boilerplate change); a `cd` into `projects/` in a compound command moves the
  shell's start folder — `git -C` instead.
- The plain-text mention of the plan in rea-ui › Layout stays: history, not a link.

## TODO
- Owner: push `rea` when ready. Other shipped plans still await `Verified:` (see `check`).
- REA_UI lint warnings went 24 → 942 with `68bcf48` (two 檢核結果 views, 819 auto-fixable): no plan.
- Not done, by choice: dropping the two asides for `margin-inline: auto` — plan federation-remote
  removes the frame anyway.

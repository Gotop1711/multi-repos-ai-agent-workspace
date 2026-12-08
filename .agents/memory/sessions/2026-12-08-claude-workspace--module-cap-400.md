# 2026-12-08 | claude | workspace | module-cap-400

## Task
Owner, in session: raise the line cap of a module document that had reached it.

## Done
- `CAP_MODULE` 300 → 400 wrapped lines (`workspace.sh`), the same number in AGENTS.md ›
  Documents; one CHANGELOG line, its oldest entries cut to stay under the changelog's own cap.

## Decisions & pitfalls
- The cap is one number for every module, not a per-file setting: a per-file exception would be
  a second mechanism for the same thing, and the next module to reach 300 would ask again.
- 400 is the agent's number — the owner asked for the raise and named none. A third more room;
  the previous step was 150 → 300.
- What made it bind: a module describing one screen's mechanism, each paragraph a long cited
  line that wraps to ten or more. A fact established in a session had been written into a
  neighbouring module instead, which is where a reader would not look.
- Not done: splitting that module. A split is the answer when a document holds two subjects;
  this one holds one.

## TODO
- Owner: sync each organization's branch (`git rebase main`, then `check`).

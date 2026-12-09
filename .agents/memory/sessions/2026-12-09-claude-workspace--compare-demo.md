# 2026-12-09 | claude | workspace | compare-demo

## Task
Owner: a feature built from an HTML prototype is not near it in layout, type and spacing; carry out,
faithfully, an advice note on browser verification with Claude Code (see the screen, extract tokens,
compare numbers with a Playwright script, an acceptance walk, block by block, a reusable command).
The owner's ruling in session: the script, the command and the rule live in the workspace, on `main`.

## Done
- `tools/compare-demo/`: `compare-demo.ts` (Playwright), `example.config.ts`, README, `package.json`
  and its lock (`playwright`, `tsx`); `node_modules/` and `tools/*/out/` gitignored.
- `.claude/commands/compare-demo.md`: `/compare-demo <product> <feature> [diagnose|measure|review]`.
- AGENTS.md › A design that runs; the layout gains `docs/<product>/compare/<feature>.ts`, which
  `check` accepts (`.ts` files only). CHANGELOG line; its two oldest entries cut for the cap.
- Tried on an organization's feature before this commit: six views, the same counts as a
  hand-written DevTools-protocol script gave, and a stage's before → after table.

## Decisions & pitfalls
- First written without Playwright (raw DevTools protocol, zero dependencies) to keep a child free
  of a test dependency. The owner asked for the note's way; in the workspace the dependency touches
  no child, so the reason was gone.
- `tsx` wraps inner functions in a helper `__name` that a function sent to the page does not carry:
  `locator.evaluate` threw `__name is not defined`. An init script defines it in every context.
- Explicit pairs alone would not have found the cause (one global font-size rule): the script also
  pairs every text-holding element by its text, and lists the text only one side shows.
- A wrapped label (a button's inner span) hid a size difference: type is read where the text is.
- Inherited properties, gaps outside flex and the colour of a border nobody draws made every
  container differ: those are skipped, or a report is all noise.
- A zsh loop variable named `path` empties `PATH` — `node: command not found` mid-script.
- `main` was edited in a second worktree so the organization's branch stayed checked out.

## TODO
- Owner: an organization's branch gets this by `git rebase main`.
- The exit code gates on named pairs only; text pairs are reported, not gated.

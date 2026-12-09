---
description: Measure a built page against the runnable design it was built from — tokens, numbers, acceptance, block by block
argument-hint: <product> <feature> [diagnose|measure|review]
---

Compare the page built for **$ARGUMENTS** with its runnable design, as AGENTS.md › A design that runs lays out.
The design's original is under `docs/assets/<product>/`, its text under `docs/<product>/sources/`. Read the plan
that builds from it first. The third word picks one phase; without it, do the phases in order and stop where an
owner's ruling or signature is needed.

Everything this makes goes into `compare-ui-demo/<product>/<feature>/` and nowhere under `docs/`:

```
config.ts        the views and the element pairs (PAIRS)
demo-tokens.md   the design's tokens beside the child's
acceptance.md    the acceptance list, acted out on both sides
runs/<run>/      what each measurement wrote — report.md, screenshots, summary.json (untracked)
```

The plan names the folder and carries the totals, the causes and the rulings; a module gets what turns out
to be true of the product.

## Setup (every phase)

- `./workspace.sh compare-ui-demo new <product> <feature>` if the folder is missing.
- A copy of the code to measure under `.agents/scratch/` (`git -C <child> archive <sha> | tar -x -C <dir>`), its dev
  server on a free port; a stage's tried copy on another. Never the child itself.
- `tools/compare-ui-demo`: `npm install` once, `npm run browser` once (Playwright's Chromium).
- `config.ts`: each view's steps on both sides, and PAIRS for every block of the page (shell, each pane, each kind
  of row, button, input, chip). The app needs no added attribute: pair by its own classes.

## diagnose — change nothing

1. **Tokens.** Read only the design's CSS (`<style>` and inline styles) and write `demo-tokens.md`: families with
   CJK fallbacks, type scale, weights, line heights, spacing scale, colours, radii, shadows, row and control
   heights — each beside what the child has today and where it comes from (global CSS, component-library theme
   and defaults), cited. Name the differences that are one global cause.
2. **Numbers.** The baseline: `./workspace.sh compare-ui-demo run <product> <feature> base`. Read `runs/base/report.md`;
   look at `<view>.pair.png` for composition only.
3. **Acceptance.** From the spec and the design's script, list every interaction and rule (filters, validation,
   enabled states, dialogs, empty states, messages) in `acceptance.md`; act each one out on the design and on the
   app in a browser and mark it 一致 / 不一致 / 實作缺少 (or a kept ruling of an earlier plan, by name), with the
   steps and the app file that decides it. Not exercised = 未驗證, never guessed.
4. Put the totals, the causes and the rulings the owner must give into the plan. Stop: the owner reads it.

## measure — after each block of a signed plan

On the stage's tried copy: `APP_URL=<its server> ./workspace.sh compare-ui-demo run <product> <feature> <stage> <the run
before>`. The stage is done when the command exits 0 for the block's pairs, or every pair still differing is
listed in the plan with the owner's ruling. Before → after go into the plan's Tried section. Then the plan's
patch, as always.

## review — a last look

Start an agent with no context of the work (not a fork): give it the design's URL, the app's URL and
`config.ts` only, and ask for what still differs, in look and in behaviour. Its list goes into the plan as it is.

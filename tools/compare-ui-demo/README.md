# compare-ui-demo

A design's HTML and the page built from it, measured side by side with Playwright: "it does not look like the
design" becomes "this element, this property, this many pixels". AGENTS.md › A design that runs says when;
`/compare-ui-demo <product> <feature>` runs the whole sequence.

## Once

```sh
cd tools/compare-ui-demo
npm install          # playwright, tsx — node_modules is gitignored
npm run browser      # Playwright's Chromium (or PW_CHANNEL=chrome to use the installed Chrome)
```

## Run

A comparison is a folder, `compare-ui-demo/<product>/<feature>/` (`./workspace.sh compare-ui-demo new <product> <feature>`): its
`config.ts`, the two papers of the diagnosis, and `runs/` — untracked, one folder per measurement. The built page
must be served (a dev server of the code to measure); the design is served by the script.

```sh
./workspace.sh compare-ui-demo run <product> <feature> base          # → compare-ui-demo/<product>/<feature>/runs/base/
# after a change, on the changed copy's server — every count printed before → after
APP_URL=http://127.0.0.1:5197 ./workspace.sh compare-ui-demo run <product> <feature> s1 base
# another design than the one config.ts names — a path from the workspace root, or a URL
./workspace.sh compare-ui-demo run <product> <feature> v2 --demo docs/assets/<product>/<design>.html
```

The same, directly: `npm run compare -- ../../compare-ui-demo/<product>/<feature>/config.ts --out s1 --against base` — a
bare name is a run beside the config, a path is taken as it is. `--only a,b` runs some views; `--demo`, `--app`
override the config's addresses. The exit code is 0 only when no named pair differs or is missing — a stage's
gate.

## What it writes (`runs/<run>/`)

- `report.md` — a table per run, then per view: the named PAIRS in the form `⚠️ name` / `   prop: demo=… | app=…`
  (✅ same, ❌ an element not found); every text-holding element paired by its text, with size, weight, line
  height, colour, family, height and the vertical distance to the pair before it; the text only one side shows.
- `<view>.demo.png`, `<view>.app.png`, `<view>.pair.png` (design left, built page right), `<view>.json` (raw),
  `summary.json` (what `--against` reads).

## Reading it

- A count that falls on every view at once is one global cause: fix it where it is declared, not per component.
- Type is read where the text is (a button's inner span); a gap only between flex or grid boxes; a border's
  colour only where both sides draw one. A component library may draw an input's border as an inset shadow:
  `borderTopWidth 1px | 0px` beside a `boxShadow` is the same line.
- Text that differs is never paired — it is in the two "only in" lists, which is where a missing block or a
  renamed label shows.
- Static views only. Interactions and rules are the acceptance walk's.

## Config

`example.config.ts`. Each view has the steps that reach it on both sides (a Playwright `page`) and its PAIRS;
each view runs in a fresh browser context. A function passed to `page.evaluate` may use inner functions.

# 2026-12-11 | claude | workspace | five proposals from the logs

## Task
`check` now lists what an organization's logs propose for the boilerplate. The owner had eleven lines
compared with `main` as it is: five were already done, one was not about the workspace, five were
open — and ruled: take four as proposed, and for the fifth, refuse the file.

## Done
- `clone`: an upstream that answers `git ls-remote` with nothing is made with `git init -b` and
  `remote add origin`; before, `git clone --branch` failed on it.
- `check`: `info: near its cap` for an index, module, repository doc, plan or comparison paper at nine
  tenths of its cap — not for logs and the changelog, which are written to theirs.
- `check`: a file that is not `.md` directly under a product, and any file but `index.md` in a
  repository folder, fails; only `.md` files were looked at there.
- `.gitignore`: `/.playwright-mcp/` — the name was in 125 lines of past sessions, not in the proposal.
- `extract`: an image more than 2.5 times as tall as wide is cut into parts about 1.5 times as tall as
  wide, each starting a twentieth of the width above the cut; each is read and kept as a page.
- `extract`: text that is white space alone is `no-text`, not a refusal — found when the page `check`
  now refuses was ingested: `file` calls a lone newline binary.
- `tools/selftest.sh`: 127 checks, the cut capture only where swift and sips exist.

## Decisions & pitfalls
- Tried on a copy of the capture the proposal named (1376×12498): seven parts of about 1187×1600,
  each near 100 KiB and readable; 645 lines of text where the whole image shrunk gave 9.
- Images only: no ingested PDF had such a page, and a PDF page's picture is named for its page.
- The parts are read from the file's pixels (ImageIO), not from an `NSImage` — that scales by DPI.
- An organization's derivative of such a capture changes when re-extracted, and with it the lines its
  citations name: that is its branch's work, not done here.

## TODO
- An organization's branch: remove the file `check` now refuses, drop the taken lines from its logs,
  then its owner's `git rebase main`.

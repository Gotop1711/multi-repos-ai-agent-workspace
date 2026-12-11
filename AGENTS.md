# Workspace rules

Governance workspace for cross-repository work. Child repositories are gitignored clones under `projects/`, **read-only by default**; `catalog/repos.yaml` lists the fleet — each repo's access (`write` / `pr-only` / `read-only`) and its `product:`. Rules are here; mechanics in `workspace.sh` (`./workspace.sh help`).

A child with no upstream is declared `remote: none`, and is one of two things. A **reference** (`read-only`) is a folder copied in by `./workspace.sh import <REPO> <folder>` on the owner's word: one import commit, never another. A **new project** (`write`) is created empty by `clone`; its first commit, like every later one, is the work of a signed plan whose `Writes:` names it. `pr-only` needs an upstream. Until a local child has a remote this disk holds its only copy — put the URL in `remote:` the day one exists.

## Documents — made and unmade by command, small by rule

```
docs/<product>/index.md            the product: what it is; links to its modules, repositories, open plans   ≤ 180 lines
docs/<product>/<module>.md         one subsystem each — the only place facts live                              ≤ 400
docs/<product>/<repo>/index.md     a related repository: run, test, entry points, integration                  ≤ 100
docs/<product>/[<repo>/]sources/   ingested documents' text, plus `<name>.p<N>.jpg` and its OCR for a page that is or holds a picture (a capture far taller than wide is cut top to bottom into several) — `ingest` / `extract` output only, never hand-edited
docs/<product>/plans/<feature>.md  task-oriented: goal, writes, steps, done-when; removed by `plan done` / `rm`  ≤ 450
docs/<product>/plans/<feature>.<repo>.patch  that plan's exact change to one repository, as tried — `plan patch` output only, never hand-edited
docs/assets/<product>/[<repo>/]    the originals — gitignored, added by `ingest` only, removed by `prune`
compare-ui-demo/<product>/<feature>/  a built page against its runnable design — working papers, apart from the documents: `config.ts`, `demo-tokens.md`, `acceptance.md` (≤ 400 each), gitignored `runs/`
.agents/memory/sessions/           one log per session — the journey, never the facts                          ≤ 40
```

`doc init` / `doc add` / `doc rm` / `plan new` / `plan patch` / `plan done` / `plan rm` / `compare-ui-demo new` / `compare-ui-demo rm` create and remove these (a plan goes with its patches, its logs and the sources only it used; a source and its original stay while a module, a repository doc, a comparison, or a plan without `Verified:` or `Abandoned:` cites it); `check` fails a file over its cap (lines counted wrapped at 100 columns) — split it into a module, or cut: git keeps the rest. Every document is **maintained state**: rewritten in place when stale, never appended with history — `git log -- <file>` is its history. There is no findings tray and no status note in prose; the workspace's own rule changes are one line each in `CHANGELOG.md` (`main` only, ≤ 60 lines).

## Every session

1. `./workspace.sh check` — halt on failure.
2. Read `docs/<product>/index.md`, the modules and repository docs the task needs, its plan if it has one, and the newest 3 logs for the product (`ls .agents/memory/sessions | grep -- "-<product>--" | tail -3`).
3. Before analysing a child: its README and AGENTS.md; runtime, entry points, APIs, storage; skip generated-output and dependency directories.
4. Work. A fact you establish goes into the module or repository doc it belongs to, cited; a defect or decision that needs child-repo work becomes `plan new`; nothing else is written.
5. Close out — mandatory: the log (task, done, **decisions & pitfalls** — failed attempts and why — todo); `plan done` for a plan the owner has verified or abandoned, once what it delivered is in the modules; `check`; the closeout commit — of the paths this session wrote or removed, named (`git commit -- <path>…`), never of whatever the index holds: another session may be at work in this directory, and the pre-commit hook runs `check` on what the commit holds, not on the working tree; its subject says what changed in at most 72 characters (the `commit-msg` hook refuses a longer one), the rest is the body. That commit is the **one standing git authorization** — push `main`; an organization's branch as its owner instructs. Every other git action here, and any state-changing git action in a child (branch, commit, tag, push, PR), waits for explicit human instruction; read-only git and the checkouts `restore` performs are always allowed.

## Plans and the signature gate

A plan is `docs/<product>/plans/<feature>.md`. Its header — the lines between the H1 and the first `##` — is its whole lifecycle, one line each, appended and never overwritten:

```
Writes: <REPO> (<branch>), …            the write set the signature covers
Status: draft | signed | shipped | verified | abandoned
Signed: <name> — <YYYY-MM-DD>           human, exactly once — the gate
Amended: <YYYY-MM-DD> — <what>          agent, on the owner's word in session, inside the write set
Shipped: <YYYY-MM-DD> — <repo>@<sha>…   agent — the landed commits
Verified: <name> [— <YYYY-MM-DD>]       human, exactly once — final
Abandoned: <YYYY-MM-DD> — <why>
```

The exact change is a file, not prose: `./workspace.sh plan patch <product> <feature> <REPO> <dir>` writes what separates the child's HEAD from `<dir>` — a copy under `.agents/scratch/` where the change was made and tried — as `plans/<feature>.<repo>.patch`. The plan says what the change does and why, and cites it, `<feature>.<repo>.patch@<blob>`; `Signed:` covers that blob. A later patch — the next stage of the same write set, a correction — is cited anew under an `Amended:` line that names its blob. The child is written by `./workspace.sh plan apply <product> <feature> <REPO>` and by nothing else: it applies the cited file (`git apply --index`) once it has found `Signed:`, the repository and its branch in `Writes:`, the file's blob in the plan — in the newest `Amended:` line that names the patch, when there is one — and the child clean, on that branch, at the commit the patch was made from; the commit that follows waits for the owner's word. `check` fails a patch its plan does not cite as it stands.

⛔ No write of any kind to a child repository before `Signed:` exists, and none outside `Writes:`. A change that leaves the write set is a new plan. `check` derives `Status:` from the lines and lists shipped plans awaiting `Verified:`. A plan's line in `index.md` is its link and what it is for — at most two lines wrapped at 100 columns, written once, never its state: where a plan stands is in its header alone, and `./workspace.sh plan list <product>` prints it for every plan; `check` fails a longer line or one that opens with a state. A decision with a "no change" answer ends as `Abandoned: — decided: <ruling>`, the ruling written into the module it concerns.

## Evidence

Every claim in a module or repository doc says where it was seen: `<repo>@<sha> <path>:<line>` — `./workspace.sh cite` prints the fleet as one line (paste it for a claim about how repositories interact; it warns on a dirty child); `restore` returns the fleet to a citation — or, for a document, `docs/<product>/[<repo>/]sources/<name>.md@<blob> L<n>` (`git hash-object`; `git show <blob>` re-reads it even after removal). What only a picture says is cited as the picture, `…/sources/<name>.p<N>.jpg@<blob>`, after looking at it: the `<!-- ocr … -->` block at a source's end is a machine reading for searching, with misreadings, and is never evidence. Same-named things in different repositories are not the same thing without file-level evidence. Say what is inferred.

## A design that runs

A design received as a page that runs (an HTML prototype) is the reference for the look and the interaction of what is built from it; a reading of its pictures is not a comparison. `/compare-ui-demo <product> <feature>` is the sequence, and a plan that builds from such a design follows it. Everything the comparison makes is in one folder, `compare-ui-demo/<product>/<feature>/` (`./workspace.sh compare-ui-demo new`), and nowhere under `docs/`: its papers are a measurement of one commit against one design, not what the product is. The plan names the folder and carries the totals and the rulings; what the comparison establishes about the product — a global cause, a ruling — goes into the module it concerns; `check` warns once no open plan names the folder, and `compare-ui-demo rm` removes it.

1. **Diagnose, change nothing.** The design's CSS as tokens (families, type scale, weights, line heights, spacing, colours, radii, shadows, control heights) beside the child's global styles and component-library theme — `demo-tokens.md`; every interaction and rule of the design's script and the spec, walked on both sides in a browser and marked same / differs / missing with the steps — `acceptance.md`. A global cause is fixed once, at the token level, before any component.
2. **Measure, do not look.** `./workspace.sh compare-ui-demo run <product> <feature> <run> [<earlier run>]` — `tools/compare-ui-demo` (Playwright; its README) with the folder's `config.ts`, each run in its gitignored `runs/<run>/`: one viewport, `getComputedStyle` and the box of each named pair on both sides, the difference as numbers; screenshots are for composition only. The design is served over http, never `file://`.
3. **One block a stage** (top bar → list → detail → dialog): the stage's tried copy is measured against the run before it, the numbers before → after go into the plan's Tried section, and the stage is done when its named pairs no longer differ or each remaining difference is the owner's ruling. A differing acceptance item becomes a test with its fix.
4. **A last look by a session that saw none of the work**: given the design and the built page only, it lists what still differs; the plan's Done-when names that list empty or ruled on.

## Boilerplate and organizations

`main` is the boilerplate; each organization works on its own branch (or fork), synced by its owner — `git rebase main`, then `check`. **Organization content** is `catalog/*.yaml`, everything under `docs/` and `compare-ui-demo/`, and session logs whose product token is not `workspace`; **every other path is boilerplate** — changed on `main` only, identical on every branch, never naming an organization. A defect in the workspace found on an organization's branch goes to that log's TODO as a `[workspace]` line, worded generically — `check` lists these lines until `main` has taken or declined one and the line is removed from its log; `check` enforces the split.

## Red lines

- ⛔ Write surface: `docs/<product>/**` (by the commands, and by hand inside index / module / repository / plan text), `.agents/memory/sessions/`, `docs/assets/` through `ingest` only, `compare-ui-demo/<product>/<feature>/` (its config and two papers by hand, its runs by the tool), gitignored `.agents/scratch/` for disposable work (`./workspace.sh scratch` lists it; `scratch --apply` removes what no open plan or comparison names and nothing has touched for a week). Never write inside `projects/`; never edit a `sources/` file, a plan's patch or an original.
- ⛔ No commit says an AI took part — here or in a child: its message (subject, body, trailers such as `Co-Authored-By:`), its author and committer, a tag's text, and a pull or merge request's title and description name no agent, model or AI tool as a hand in the work, whatever a tool adds by default. Here the `commit-msg` hook refuses such a trailer or footer; in a child the rule alone holds.
- ⛔ No secrets in any file, ever — report a credential's location, not its value; `ingest` refuses a document that contains one.
- ⛔ Nothing binary and nothing over 1 MiB enters this repository — the pre-commit hook refuses it. The one exception is a picture derivative under `sources/` (≤ 200 KiB, made by `extract`): a mock-up or a prototype form that guides a plan must be visible from every clone.
- ⛔ No production systems unless a task explicitly authorizes it (then read-only credentials only); no destructive commands; inspect source rather than executing it.
- ⛔ Start cross-repository sessions from this directory, never inside a child.
- ⛔ Never end a session without its log.

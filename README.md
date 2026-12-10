# Multi-repo agent workspace

One governance repository from which AI agents work across many independently managed child repositories — gitignored clones under `projects/`, a fleet manifest with per-repo access, small command-made documentation, and a signature gate before any child is written. Rules: [AGENTS.md](AGENTS.md). Mechanics: [workspace.sh](workspace.sh).

```
docs/<product>/index.md            the product — what it is, links to modules, repositories, open plans
docs/<product>/<module>.md         one subsystem each; the facts, each cited <repo>@<sha> path:line
docs/<product>/<repo>/index.md     a related repository: run, test, entry points, integration
docs/<product>/[<repo>/]sources/   text of documents you hand it (ingest) and a small picture of each image page; originals in gitignored docs/assets/
docs/<product>/plans/<feature>.md  a piece of child-repo work: you sign it, the agent ships it, you verify it, plan done removes it
compare-ui-demo/<product>/<feature>/  a built page measured against the runnable design it came from: config, tokens, acceptance list, runs — apart from the documents
.agents/memory/sessions/           one short log per agent session
projects/                          the child repositories (gitignored)
```

## Get started

```bash
./workspace.sh setup                   # wires the hooks: check before every commit; no AI attribution in its message, a subject of at most 72 characters
# edit catalog/repos.yaml              # child repos: access level, product; remote: none for a folder you import or a project you start here
./workspace.sh clone                   # fleet appears under projects/
./workspace.sh doc init <product>      # docs/<product>/index.md
./workspace.sh doc add <product> <module>   # a module — or a repository doc when the name is a manifest id lowercased
./workspace.sh ingest <product> <file> # REPO=<id> files it under that repository's sources/
```
Add a **private remote** and push — the memory must survive a dead disk.

## Daily loop

Agent: `check` → read `docs/<product>/` → work → log → commit of the paths it wrote. You: review the diff; sign a plan (`Signed: <name> — <date>` in its header) before the agent writes a child; write `Verified: <name>` when you have checked the result; then `./workspace.sh plan done <product> <feature>` clears the plan, its logs and the documents only it used.

**Starting a project here** (no upstream yet): declare it in `catalog/repos.yaml` with `remote: none`, `access: write` and its `product:`; `./workspace.sh clone` creates it empty (`cite` shows it as `<REPO>@unborn`); `./workspace.sh plan new <product> <feature>` with `Writes: <REPO> (<branch>)` says what it becomes; your `Signed:` line is what lets the agent write the first file and, on your word, make the first commit; `Verified:`, then `plan done`. Until it has a remote, this disk holds the only copy — put the URL in `remote:` the day one exists. A folder you only read comes in the other way: `access: read-only` and `./workspace.sh import <REPO> <folder>`.

| Command | Does |
|---|---|
| `check` | structure, line caps, plan headers, derivatives, the main/organization split — at session start on the working tree, at every commit on what the commit holds |
| `doc init` · `doc add` · `doc rm` | create and remove index / module / repository docs, keeping `index.md`'s links |
| `plan new` · `plan list` · `plan patch` · `plan apply` · `plan done` · `plan rm` | open a draft plan; print where every plan stands, from its header (its line in `index.md` is its link and what it is for, never its state); write its exact change to a repository from a tried copy (`plans/<feature>.<repo>.patch`); write it to the child once you have signed — `plan apply` refuses without `Signed:`, outside `Writes:` and its branch, or when the patch is not the blob the plan cites; remove a verified or abandoned one — or any (`rm`, `--force` for a signed/shipped one) — with its patches and its logs and the sources only it used |
| `compare-ui-demo new` · `compare-ui-demo run` · `compare-ui-demo rm` | a comparison's folder `compare-ui-demo/<product>/<feature>/`; measure the built page against its design with `tools/compare-ui-demo` (Playwright) into the folder's untracked `runs/`; remove it when no plan needs it |
| `ingest` · `extract` · `prune` | documents in (originals gitignored; text, ≤ 200 KiB pictures of pages with figures, and their OCR as a search index tracked); what nothing cites out |
| `scratch` | what `.agents/scratch/` holds — named by an open plan or a comparison, touched in the last week, or neither; `--apply` removes the last kind |
| `clone` · `import` · `cite` · `restore` | rebuild the fleet (a `remote: none` child with `write` access is created empty); copy a folder in as a `read-only` reference, one import commit; the fleet as one citation line; check a citation out |

Line caps (`check` fails above them; lines counted wrapped at 100 columns): index 180 · module 400 · repository doc 100 · plan 450 · a comparison's paper 400 · log 40 · changelog 60.

## A screen built from a demo page — compare-ui-demo

When a front-end screen is built from a design that runs (an HTML prototype, a demo page), the built page is put beside the demo and compared: **its look by measurement, its behaviour by acting it out**. Only the front end is compared — the app runs on mock data from a copy under `.agents/scratch/`, never the child itself; no back end, API or data takes part. `/compare-ui-demo <product> <feature>` walks the agent through it; the rules are [AGENTS.md](AGENTS.md) › A design that runs.

| Phase | What happens | Where it lands |
|---|---|---|
| diagnose | nothing is changed: the demo's CSS read as tokens (fonts, sizes, spacing, colours, control heights) beside the app's global styles; a baseline measurement; every interaction and rule of the demo and the spec acted out on both sides — same / differs / missing | `demo-tokens.md`, `runs/base/`, `acceptance.md`; totals and the rulings wanted in the plan |
| measure | after each block of the signed plan (top bar → list → detail → dialog) the changed copy is measured against the run before it; a global cause is fixed once, before any component | `runs/<stage>/`; before → after in the plan |
| review | a session that saw none of the work is given the demo and the built page and lists what still differs | the plan |

- **The look is measured by a tool**: `tools/compare-ui-demo` (Playwright — [its README](tools/compare-ui-demo/README.md): install, run, how to read a report) opens the demo and the app at one viewport and gives each paired element's computed style and box as numbers, with side-by-side pictures. `./workspace.sh compare-ui-demo run <product> <feature> <run> [<earlier run>]`; the demo page is the `demo:` of the folder's `config.ts` — a path to its `.html` (the tool serves it over http) or a URL — and `--demo <html|url>` on that command measures against another one.
- **The behaviour is walked by the agent in a browser**, item by item, on both sides; the tool measures static views and replays nothing.
- **One folder holds what a comparison makes**, `compare-ui-demo/<product>/<feature>/` — `config.ts` (the views and the element pairs), the two papers, untracked `runs/` — apart from `docs/`: it measures one commit against one demo. The plan that builds the screen names the folder; what turns out to be true of the product goes into its module.
- **You**: read the diagnosis, rule on the differences it lists, sign the plan; `./workspace.sh compare-ui-demo rm <product> <feature>` once no open plan needs the folder (`check` reminds).

## One boilerplate, many organizations

`main` is the boilerplate. Each organization works on its own branch (or fork) and syncs with `git rebase main`, then `./workspace.sh check`. Rules and infrastructure change on `main` only, name no organization, and are recorded one line each in [CHANGELOG.md](CHANGELOG.md); an organization's branch changes only `catalog/`, `docs/`, `compare-ui-demo/` and its own logs. Branch `v1` keeps the previous rules; the migration from them is the v2 entry the changelog carried until its cap cut it (`git show f6c02678:CHANGELOG.md`). Keep `main` in a worktree of its own (`git worktree add ../<name>-main main`): a rule is changed there, and the directory an organization's sessions work in never switches branch. A change to `workspace.sh` or a hook is tried first with `./tools/selftest.sh`: the commands a session runs, on a throwaway copy.

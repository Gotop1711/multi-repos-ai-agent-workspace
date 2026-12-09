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
./workspace.sh setup                   # wires the safety hook
# edit catalog/repos.yaml              # child repos: access level, product; remote: none for a folder you import or a project you start here
./workspace.sh clone                   # fleet appears under projects/
./workspace.sh doc init <product>      # docs/<product>/index.md
./workspace.sh doc add <product> <module>   # a module — or a repository doc when the name is a manifest id lowercased
./workspace.sh ingest <product> <file> # REPO=<id> files it under that repository's sources/
```
Add a **private remote** and push — the memory must survive a dead disk.

## Daily loop

Agent: `check` → read `docs/<product>/` → work → log → commit. You: review the diff; sign a plan (`Signed: <name> — <date>` in its header) before the agent writes a child; write `Verified: <name>` when you have checked the result; then `./workspace.sh plan done <product> <feature>` clears the plan, its logs and the documents only it used.

**Starting a project here** (no upstream yet): declare it in `catalog/repos.yaml` with `remote: none`, `access: write` and its `product:`; `./workspace.sh clone` creates it empty (`cite` shows it as `<REPO>@unborn`); `./workspace.sh plan new <product> <feature>` with `Writes: <REPO> (<branch>)` says what it becomes; your `Signed:` line is what lets the agent write the first file and, on your word, make the first commit; `Verified:`, then `plan done`. Until it has a remote, this disk holds the only copy — put the URL in `remote:` the day one exists. A folder you only read comes in the other way: `access: read-only` and `./workspace.sh import <REPO> <folder>`.

| Command | Does |
|---|---|
| `check` | structure, line caps, plan headers, derivatives, the main/organization split — runs at every commit |
| `doc init` · `doc add` · `doc rm` | create and remove index / module / repository docs, keeping `index.md`'s links |
| `plan new` · `plan patch` · `plan done` · `plan rm` | open a draft plan; write its exact change to a repository from a tried copy (`plans/<feature>.<repo>.patch`, applied with `git apply` once you have signed); remove a verified or abandoned one — or any (`rm`, `--force` for a signed/shipped one) — with its patches and its logs and the sources only it used |
| `compare-ui-demo new` · `compare-ui-demo run` · `compare-ui-demo rm` | a comparison's folder `compare-ui-demo/<product>/<feature>/`; measure the built page against its design with `tools/compare-ui-demo` (Playwright) into the folder's untracked `runs/`; remove it when no plan needs it |
| `ingest` · `extract` · `prune` | documents in (originals gitignored; text, ≤ 200 KiB pictures of pages with figures, and their OCR as a search index tracked); what nothing cites out |
| `clone` · `import` · `cite` · `restore` | rebuild the fleet (a `remote: none` child with `write` access is created empty); copy a folder in as a `read-only` reference, one import commit; the fleet as one citation line; check a citation out |

Line caps (`check` fails above them; lines counted wrapped at 100 columns): index 80 · module 150 · repository doc 100 · plan 80 · log 40.

## One boilerplate, many organizations

`main` is the boilerplate. Each organization works on its own branch (or fork) and syncs with `git rebase main`, then `./workspace.sh check`. Rules and infrastructure change on `main` only, name no organization, and are recorded one line each in [CHANGELOG.md](CHANGELOG.md); an organization's branch changes only `catalog/`, `docs/` and its own logs. Branch `v1` keeps the previous rules; the migration is in `CHANGELOG.md` › v2.

# 2026-12-10 | claude | workspace | plan apply, commit check, scratch

## Task
The third stage the owner approved: what only adds — a gate that is checked, a check on what a commit
holds, two reports — and changes no existing document of an organization.

## Done
- `plan apply <product> <feature> <repo>`: `Signed:`, not closed, the repository and its branch in
  `Writes:`, the child clean on that branch, the patch's blob cited (the newest `Amended:` naming the
  patch), the child's HEAD the commit the patch was made from — then `git apply --index`, no commit.
  `plan patch` writes the command into a patch's second line.
- pre-commit: the commit's index is written out with `git checkout-index --prefix` and `check` runs
  there, with `GIT_DIR` and `GIT_WORK_TREE` set.
- `check`: one `info:` line per `[workspace]` line of the logs; one for what scratch holds.
- `scratch [--apply]`: kept (an open plan or a comparison names its path), recent (touched within
  `SCRATCH_DAYS`, 7), or removable.
- `tools/selftest.sh`: 102 checks. Read-only on an organization's tree: check 7.6 s on the working
  tree, the same result on its exported index; `plan apply` refused a draft and a dirty child.

## Decisions & pitfalls
- A by-path commit sets `GIT_INDEX_FILE` to a temporary index; the hook makes the path absolute before
  `check` changes directory. Originals and runs are not in an index: their warnings are the
  session-start check's alone.
- `plan apply` does not ask that `Signed:` be committed: the owner signs in the working file and the
  agent applies before the closeout. It cannot tell who wrote the line.
- `scratch` matches a path, `.agents/scratch/<name>`, in live documents; a name alone would keep too
  much. `node_modules` is not looked into for recency. `--apply` was not run on any real tree.
- A file shared by two sessions (the index) is still committed whole by path: the next stage's.

## TODO
- An organization's branch gets this by its owner's `git rebase main`.
- Last stage, on the owner's word: the index's Plans section made by a command.

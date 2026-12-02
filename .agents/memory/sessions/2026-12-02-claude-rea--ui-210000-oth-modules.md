# 2026-12-02 | claude | rea | ui-210000-oth-modules

## Task
Owner: a new `REA_UI` requirement — the attached `210000_OTH1-40_前端實作規格.md` — and the kernel's
matching document at a claude.ai artifact link.

## Done
- Spec ingested (`rea-ui/sources/2026-12-02-210000-oth1-40-frontend-spec.md.md@d0d6127fc557`, from
  the same-named file under the owner's `ui_misc/rules-modules/`).
- Its "原本／修改前" lines checked against `REA_UI@e974cf2`: all match. Its back-end half checked
  against `REA_kernel`: nothing of it on any `origin` branch (`ls-remote` = local refs; grep of all).
- The whole change written and run on a scratch copy (`.agents/scratch/ui-210000-oth/`, diff beside
  it as `.patch`): vitest 60 / 1089 → 60 / 1149, lint 0 / 0, format check and build clean.
- Plan ui-210000-oth-modules (draft): steps by spec line, six places where the change departs from
  the spec, three open calls. No write to `projects/`.
- Modules: rule-editor › The leaf envelope (only `Or`, each code once, at `e974cf2`); translator ›
  Same-code leaves (`TryMergeUnits`); rule-schema-api › The envelope (no root flag).

## Decisions & pitfalls
- The kernel link is a Claude Docs doc not shared with this session: the docs read is refused, the
  artifact read says not found, and the public frame URL serves only the editor shell. Not read.
- Trial before signing found what reading did not: Bootstrap's `.text-nowrap` is `!important`, so
  the spec's inline `white-space: normal` cannot win; `min-w-0` / `whitespace-nowrap` are defined
  nowhere; the `inputTypeConfig.js` line would be dead code; one more test file needs a mock key.
- The failures before editing tests were exactly the spec's list plus that one — good evidence the
  spec was written against this tree.
- A `cd` into `projects/` or scratch moves the session's folder: `git -C`, absolute `cd` back.
- `fold -w 100` counts a CJK hook wider than it reads; the index sat at the cap, so this plan's hook
  is one short line and rule-schema-api's index line lost two clauses ("itself", "and its example").
- zsh: an unquoted `--include=*.vue` is globbed away — quote it.

## TODO
- Owner: read the plan; rule on the three Open items (the mock, one commit or two, 群組名稱 uniqueness);
  add `Writes:` with the branch name and `Signed:`. Then: apply, test, commit, `Shipped:`.
- Owner: share the kernel document with this session, or export it — the plan's §5–§9 field ids
  rest on the front-end spec alone until a kernel branch has them.
- Owner: the index is at its 120-line cap again; the next plan needs a cut or a raised cap.
- Owner: push `rea` when ready.

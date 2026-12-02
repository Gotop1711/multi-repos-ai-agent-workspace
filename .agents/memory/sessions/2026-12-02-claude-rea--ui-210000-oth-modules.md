# 2026-12-02 | claude | rea | ui-210000-oth-modules

## Task
Owner: a new `REA_UI` requirement — the attached `210000_OTH1-40_前端實作規格.md` — and the kernel's
matching document at a claude.ai artifact link. Then: the plan is signed.

## Done
- Spec ingested (`rea-ui/sources/2026-12-02-210000-oth1-40-frontend-spec.md.md@d0d6127fc557`); its
  "原本／修改前" lines match `REA_UI@e974cf2`; its back-end half is on no `REA_kernel` branch.
- The change written and run on a scratch copy first (`.agents/scratch/ui-210000-oth/`); plan
  ui-210000-oth-modules drafted with six departures from the spec and three open calls.
- Signed by the owner on `feature-210000-OTH_1-40-into-rule-modules` (cut from `develop@b73cf2f`):
  the trial diff applied unchanged, `REA_UI@81e8b8d`, 22 files. In the child: vitest 60 / 1149
  (was 1089), lint 0 / 0, format check and build clean. `Shipped:` written. Not pushed.
- Modules re-cited at `81e8b8d`: rule-editor (the leaf envelope; inline rows, `subFieldProps`),
  rule-codes (entries ahead of the kernel, 305, 105), field-map's 105 row; translator › Same-code
  leaves and rule-schema-api › The envelope from the draft stand.

## Decisions & pitfalls
- The kernel link is a Claude Docs doc not shared with this session: the docs read is refused, the
  artifact read says not found, the public frame URL serves only the editor shell. Not read.
- Trial before signing found what reading did not (plan › Where the change is not as S has it);
  the tests failing before any test edit were the spec's list plus `RuleShows.raw.test.js`.
- **My mistake:** a `grep` pattern in double quotes held backticks around `npx vitest run`, so the
  shell ran it at the workspace root: npx fetched vitest 5.1.2 into its own cache and 258 suites
  across `projects/` and scratch failed at import — none ran. Every child's `git status` stayed
  clean; the two cache folders it left in a new root `node_modules/` were removed. Backticks go in
  single quotes or a quoted heredoc.
- The owner signed without ruling on the mock or the commit split: done as the plan states —
  mock untouched, one commit. The child commit went through this time.
- `fold -w 100` counts CJK by bytes; the index is at its cap, so rule-schema-api's line lost two clauses.

## TODO
- Owner: look at it in a browser (plan › Done when) — nothing of the layout, the join select or
  the 核減代碼 input has been seen; push the branch, merge; `Verified:`.
- Owner: the kernel document, shared or exported — §5–§9's field ids rest on the front-end spec
  alone until a kernel branch has them; the mock, once they are known.
- Owner: the index is at its 120-line cap; the next plan needs a cut or a raised cap.
- Owner: push `rea` when ready.

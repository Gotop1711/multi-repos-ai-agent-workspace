# 2026-11-25 | claude | rea | ui-addon-kernel-api

## Task
Owner: the 加成 API spec is out — three pages from the system architect (AddOn Config, Backend API,
Frontend). Answers: AddOnConfig on the kernel's `demo`; the owner relays the EF/driver split; branch
`feature-addOn-extra`; `DayTiers` ruled (b) with a dated exit; then `Signed:` and 「開始實作」.

## Done
- Ingested the three pages verbatim into `sources/` (cited O, B, F in the plan and add-on).
- Frontend page checked against `REA_UI@2843adf`: F1, F2, F4, F5, F9 hold. Gaps: the mock's body not
  camelized; F5 must test `errors` is an array; `dayTiers` keys would go out `Weekend`, `scope.day`
  `weekend`. Ten mock sets: every key in the spec's types, round trip lossless.
- Kernel: no AddOn code anywhere; `develop@200cb47` has RuleSet on the MongoDB driver, `demo@623250f` EF.
- Plan ui-addon-kernel-api signed and shipped: `REA_UI@9c880c7` (API wiring, `VERBATIM_KEYS =
  ['dayTiers']` with its exit in the comment, mock rewritten, 8 tests) and `@11ce8e0` (複製… hidden,
  1 test) on `feature-addOn-extra` over `9180866`; vitest 58 / 1046 (was 57 / 1037), lint 0 errors /
  24 warnings (unchanged). Not pushed. Plan ui-addon-daytiers-case (draft, blocked on kernel
  AddOnEvaluate code): the exception's removal, or `Abandoned: — decided: keep`.
- add-on: › API and mock re-cited at `@11ce8e0`; › The kernel contract (new; target `demo`; the
  `dayTiers` ruling); › The document at `@2843adf`. Index hooks.

## Decisions & pitfalls
- Built against a rewritten mock: no kernel to test against. The spec is the reference until kernel
  code exists; differences then become `Amended:` lines.
- `KERNEL_API_PATTERN` became a `new RegExp('…')`: the literal with `AddOnConfig` was 103 columns and
  `max-len` warns at 100; the alternation on its own line fits.
- Option (b) touches only the add-on payload, not every kernel path (first draft wrong); `feeTiers`
  left out, its keys digits.
- A future task lives in a blocked draft plan, listed in the index read every session; a log's TODO is
  read for three sessions, then gone. The fact itself goes in the module.

## TODO
- Owner: plan › Done when on the mock (`npm run dev`: 00105B save and reload, two-tab 409, no 複製…);
  push `feature-addOn-extra` (ahead 3), merge as you see fit; `Verified:` waits for a kernel build.
  Tell the architect `DayTiers` keys arrive lower-case (B L13 already stores as is).
- add-on › The page / › State and domain still cite `@8242685`; `5e23e52` changed the evaluator.
